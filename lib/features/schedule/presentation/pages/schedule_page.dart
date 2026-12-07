import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../data/datasources/schedule_local_datasource.dart';
import '../../data/models/schedule_models.dart';
import '../../data/repositories/schedule_repository_impl.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  static const lectureColor = Color(0xFF0D9488);
  static const labColor = Color(0xFFF97316);
  static const days = [
    'Saturday',
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
  ];
  static const periodLabels = [
    '09:00',
    '10:30',
    '12:00',
    '13:30',
    '15:00',
    '16:30',
  ];

  late final ScheduleRepositoryImpl _repository;
  List<ScheduleSession> _sessions = [];
  List<ScheduleCourse> _catalog = [];
  String _semester = 'Fall';
  final Set<String> _selectedCodes = {};
  bool _loaded = false;
  Timer? _temporaryChangeTimer;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    // Boxes are opened in main.dart. Tests that pump MyApp directly may not
    // run main(), so leave the feature in a safe empty-state in that case.
    if (!Hive.isBoxOpen('registered_classes') ||
        !Hive.isBoxOpen('schedule_classes')) {
      _repository = ScheduleRepositoryImpl(ScheduleLocalDataSourceImpl());
      await _load();
      return;
    }
    _repository = ScheduleRepositoryImpl(ScheduleLocalDataSourceImpl());
    await _load();
  }

  Future<void> _load() async {
    final sessions = _repository.getSessions();
    if (!mounted) return;
    setState(() {
      _sessions = sessions;
      _catalog = _repository.getCatalog();
      _loaded = true;
    });
    _temporaryChangeTimer?.cancel();
    final expiries = sessions
        .map((item) => item.temporaryUntil)
        .whereType<DateTime>()
        .where((item) => item.isAfter(DateTime.now()))
        .toList();
    if (expiries.isNotEmpty) {
      expiries.sort();
      _temporaryChangeTimer = Timer(
        expiries.first.difference(DateTime.now()) +
            const Duration(milliseconds: 50),
        _load,
      );
    }
  }

  @override
  void dispose() {
    _temporaryChangeTimer?.cancel();
    super.dispose();
  }

  String _periodStart(int period) => periodLabels[period];
  String _periodEnd(int period) {
    final minutes = 9 * 60 + period * 90 + 90;
    final h = (minutes ~/ 60) % 24;
    final m = minutes % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  Future<void> _registerSelected() async {
    final completed = _repository.getCompletedCourseCodes();
    final selected = _catalog
        .where((course) => _selectedCodes.contains(course.code))
        .toList();

    if (selected.isEmpty) {
      _showMessage('Select at least one class.', isError: true);
      return;
    }

    final existing = _sessions.where((item) => item.deadline == null).toList();
    for (final course in selected) {
      final missing = course.prerequisites
          .where((code) => !completed.contains(code))
          .toList();
      if (missing.isNotEmpty) {
        _showMessage(
          '${course.code} requires prerequisite(s): ${missing.join(', ')}.',
          isError: true,
        );
        return;
      }
      if (completed.contains(course.code)) {
        _showMessage('${course.code} is already registered.', isError: true);
        return;
      }
    }

    final generated = selected.expand(_repository.getCourseSessions).toList();
    for (final session in generated) {
      final conflict = [...existing, ...generated]
          .where((item) => item.deadline == null && item.id != session.id)
          .any(
            (item) => item.day == session.day && item.period == session.period,
          );
      if (conflict) {
        _showMessage(
          'Time conflict: ${session.courseCode} ${session.type.toLowerCase()} '
          'at ${session.day}, ${periodLabels[session.period]}.',
          isError: true,
        );
        return;
      }
    }

    for (final course in selected) {
      await _repository.registerCourse(course);
    }
    _selectedCodes.clear();
    await _load();
    _showMessage('Classes successfully registered.');
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: isError
              ? const Color(0xFFDC2626)
              : const Color(0xFF16A34A),
          content: Text(message),
        ),
      );
  }

  Future<void> _editSession(ScheduleSession session) async {
    final action = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text('Edit ${session.courseCode}'),
        children: [
          for (final option in [
            'Assignment',
            'Project',
            'Schedule change',
            'Delete assignment/project',
          ])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, option),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(option),
              ),
            ),
        ],
      ),
    );
    if (action == 'Assignment' || action == 'Project') {
      await _addDeadline(kind: action!, fixedCourseCode: session.courseCode);
    } else if (action == 'Schedule change') {
      await _chooseScheduleChange(session);
    } else if (action == 'Delete assignment/project') {
      await _deleteTaskDeadline(session.courseCode);
    }
  }

  Future<void> _chooseScheduleChange(ScheduleSession session) async {
    final changeType = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Choose schedule change'),
        children: [
          for (final option in ['Lecture', 'Lab', 'Deadline'])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, option),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(option),
              ),
            ),
        ],
      ),
    );
    if (changeType == 'Deadline') {
      await _changeExistingDeadline(session.courseCode);
    } else if (changeType == 'Lecture' || changeType == 'Lab') {
      await _rescheduleSession(changeType!, session.courseCode);
    }
  }

  Future<void> _deleteTaskDeadline(String courseCode) async {
    final tasks = _sessions.where((item) {
      final title = item.taskTitle?.toLowerCase() ?? '';
      return item.courseCode == courseCode &&
          item.deadline != null &&
          (title.startsWith('assignment:') || title.startsWith('project:'));
    }).toList();
    if (tasks.isEmpty) {
      _showMessage('No assignments or projects to delete.');
      return;
    }

    final selectedId = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Choose assignment or project to delete'),
        children: [
          for (final task in tasks)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, task.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  '${task.taskTitle} · ${task.deadline!.year}-${task.deadline!.month.toString().padLeft(2, '0')}-${task.deadline!.day.toString().padLeft(2, '0')}',
                ),
              ),
            ),
        ],
      ),
    );
    if (selectedId == null) return;
    await _repository.deleteSession(selectedId);
    await _load();
  }

  Future<void> _changeExistingDeadline(String courseCode) async {
    final deadlines = _sessions.where((item) {
      final title = item.taskTitle?.toLowerCase() ?? '';
      return item.courseCode == courseCode &&
          item.deadline != null &&
          (title.startsWith('assignment:') || title.startsWith('project:'));
    }).toList();
    if (deadlines.isEmpty) {
      _showMessage('No deadlines to change.');
      return;
    }

    var selectedId = deadlines.first.id;
    var deadline = deadlines.first.deadline!;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Change deadline'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedId,
                decoration: const InputDecoration(labelText: 'Deadline'),
                items: deadlines
                    .map(
                      (item) => DropdownMenuItem(
                        value: item.id,
                        child: Text(item.taskTitle ?? 'Deadline'),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setDialogState(() {
                    selectedId = value;
                    deadline = deadlines
                        .firstWhere((item) => item.id == value)
                        .deadline!;
                  });
                },
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: deadline,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setDialogState(() => deadline = DateTime(
                      picked.year, picked.month, picked.day, 23, 59,
                    ));
                  }
                },
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  'New date: ${deadline.year}-${deadline.month.toString().padLeft(2, '0')}-${deadline.day.toString().padLeft(2, '0')}',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (saved != true) return;
    final selected = deadlines.firstWhere((item) => item.id == selectedId);
    await _repository.updateSession(selected.copyWith(deadline: deadline));
    await _load();
  }

  Future<void> _addDeadline({
    required String kind,
    String? fixedCourseCode,
    String? existingId,
  }) async {
    final courseCodes = _sessions
        .where((item) => item.deadline == null && item.type != 'Deadline')
        .map((item) => item.courseCode)
        .toSet()
        .toList();
    if (courseCodes.isEmpty) {
      _showMessage('Register a class before adding a deadline.', isError: true);
      return;
    }
    final existing = existingId == null
        ? null
        : _sessions.where((item) => item.id == existingId).firstOrNull;
    var selectedCode = fixedCourseCode ?? courseCodes.first;
    var deadline = existing?.deadline ?? DateTime.now();
    final taskController = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            kind == 'Schedule deadline' ? 'Change deadline' : '$kind deadline',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (fixedCourseCode == null)
                DropdownButtonFormField<String>(
                  initialValue: selectedCode,
                  decoration: const InputDecoration(
                    labelText: 'Registered class',
                  ),
                  items: courseCodes
                      .map(
                        (code) => DropdownMenuItem(
                          value: code,
                          child: Text(
                            '$code · ${_catalog.where((item) => item.code == code).firstOrNull?.name ?? code}',
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => selectedCode = value);
                    }
                  },
                ),
              if (kind == 'Assignment' || kind == 'Project') ...[
                const SizedBox(height: 12),
                TextField(
                  controller: taskController,
                  decoration: InputDecoration(labelText: '$kind name'),
                ),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final selectedDate = await showDatePicker(
                    context: context,
                    initialDate: deadline,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (selectedDate != null) {
                    setDialogState(
                      () => deadline = DateTime(
                        selectedDate.year,
                        selectedDate.month,
                        selectedDate.day,
                        23,
                        59,
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  'Deadline: ${deadline.year}-${deadline.month.toString().padLeft(2, '0')}-${deadline.day.toString().padLeft(2, '0')}',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    final taskTitle = taskController.text.trim();
    taskController.dispose();
    if (saved != true) return;
    final course = _catalog
        .where((item) => item.code == selectedCode)
        .firstOrNull;
    final courseName =
        course?.name ??
        _sessions
            .firstWhere((item) => item.courseCode == selectedCode)
            .courseName;
    final session = ScheduleSession(
      id:
          existingId ??
          'task-${DateTime.now().microsecondsSinceEpoch}-$selectedCode',
      courseCode: selectedCode,
      courseName: courseName,
      type: 'Deadline',
      day: _dayForDate(deadline),
      period: 0,
      location: '',
      changedDate: existing?.changedDate,
      deadline: deadline,
      taskTitle: kind == 'Assignment' || kind == 'Project'
          ? '$kind: ${taskTitle.isEmpty ? kind : taskTitle}'
          : kind,
    );
    if (existing == null) {
      await _repository.addSession(session);
    } else {
      await _repository.updateSession(session);
    }
    await _load();
  }

  Future<void> _rescheduleSession(String type, String courseCode) async {
    final matchingSessions = _sessions
        .where(
          (item) =>
              item.courseCode == courseCode &&
              item.type == type &&
              item.deadline == null,
        )
        .toList();
    if (matchingSessions.isEmpty) {
      _showMessage(
        'No registered $type is available for $courseCode.',
        isError: true,
      );
      return;
    }
    final original = matchingSessions.first;
    var day = original.day;
    var period = original.period;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Change $type schedule'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: day,
                decoration: const InputDecoration(labelText: 'New day'),
                items: days
                    .map(
                      (item) =>
                          DropdownMenuItem(value: item, child: Text(item)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setDialogState(() => day = value);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: period,
                decoration: const InputDecoration(labelText: 'New period'),
                items: List.generate(
                  periodLabels.length,
                  (index) => DropdownMenuItem(
                    value: index,
                    child: Text(
                      '${periodLabels[index]} - ${_periodEnd(index)}',
                    ),
                  ),
                ),
                onChanged: (value) {
                  if (value != null) setDialogState(() => period = value);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (saved != true) return;

    final conflict = _sessions.any(
      (item) =>
          item.deadline == null &&
          item.id != original.id &&
          item.day == day &&
          item.period == period,
    );
    if (conflict) {
      _showMessage(
        'That period is already occupied. Choose another time.',
        isError: true,
      );
      return;
    }
    final changedUntil = _nextOccurrenceEnd(day, period);
    await _repository.updateSession(
      original.copyWith(
        day: day,
        period: period,
        changedDate: DateTime.now(),
        originalDay: original.originalDay ?? original.day,
        originalPeriod: original.originalPeriod ?? original.period,
        temporaryUntil: changedUntil,
      ),
    );
    await _load();
  }

  DateTime _nextOccurrenceEnd(String day, int period) {
    final weekday = switch (day) {
      'Monday' => DateTime.monday,
      'Tuesday' => DateTime.tuesday,
      'Wednesday' => DateTime.wednesday,
      'Thursday' => DateTime.thursday,
      'Friday' => DateTime.friday,
      'Saturday' => DateTime.saturday,
      _ => DateTime.sunday,
    };
    final now = DateTime.now();
    var date = DateTime(now.year, now.month, now.day).add(
      Duration(days: (weekday - now.weekday + 7) % 7),
    );
    final endMinutes = 9 * 60 + period * 90 + 90;
    var end = DateTime(
      date.year,
      date.month,
      date.day,
      endMinutes ~/ 60,
      endMinutes % 60,
    );
    if (!end.isAfter(now)) {
      date = date.add(const Duration(days: 7));
      end = DateTime(
        date.year,
        date.month,
        date.day,
        endMinutes ~/ 60,
        endMinutes % 60,
      );
    }
    return end;
  }

  String _dayForDate(DateTime date) => switch (date.weekday) {
    DateTime.saturday => 'Saturday',
    DateTime.sunday => 'Sunday',
    DateTime.monday => 'Monday',
    DateTime.tuesday => 'Tuesday',
    DateTime.wednesday => 'Wednesday',
    DateTime.thursday => 'Thursday',
    _ => 'Friday',
  };

  Future<void> _unregister(String courseCode) async {
    await _repository.unregisterCourse(courseCode);
    await _load();
  }

  List<ScheduleSession> get _upcoming {
    final now = DateTime.now();
    final today = _dayForDate(now);
    final items = _sessions.where((item) {
      final date = item.deadline;
      if (date != null) return _isAssignmentOrProject(item);
      return item.day == today &&
          (item.type == 'Lecture' || item.type == 'Lab');
    }).toList();
    items.sort((a, b) {
      if (a.deadline != null && b.deadline != null) {
        return a.deadline!.compareTo(b.deadline!);
      }
      if (a.deadline != null) return -1;
      if (b.deadline != null) return 1;
      final dayCompare = days.indexOf(a.day).compareTo(days.indexOf(b.day));
      if (dayCompare != 0) return dayCompare;
      return a.period.compareTo(b.period);
    });
    return items;
  }

  bool _isAssignmentOrProject(ScheduleSession item) {
    final title = item.taskTitle?.toLowerCase() ?? '';
    return title.startsWith('assignment:') || title.startsWith('project:');
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final isDark = context.watch<ThemeCubit>().isDark;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTopBar(
                title: 'Schedule',
                subtitle: 'Offline class planner',
                userInitials: 'MY',
                actionIcon: isDark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                actionTooltip: isDark
                    ? 'Switch to light mode'
                    : 'Switch to dark mode',
                onActionTap: () => context.read<ThemeCubit>().toggleTheme(),
              ),
              const SizedBox(height: 18),
              const AppSectionHeader(
                eyebrow: 'Weekly timetable',
                title: 'Lecture schedule',
              ),
              const SizedBox(height: 12),
              _buildTable(context),
              const SizedBox(height: 24),
              const AppSectionHeader(
                eyebrow: 'Next events',
                title: 'Upcoming schedule',
              ),
              const SizedBox(height: 12),
              _buildUpcoming(context),
              const SizedBox(height: 24),
              const AppSectionHeader(
                eyebrow: 'My enrollment',
                title: 'Registered classes',
              ),
              const SizedBox(height: 12),
              _buildRegistered(context),
              const SizedBox(height: 20),
              AppCard(
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  leading: Icon(
                    Icons.add_circle_outline,
                    color: context.primaryAccent,
                  ),
                  title: const Text(
                    'Register classes',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                      child: _buildRegistration(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTable(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: AppCard(
            padding: EdgeInsets.zero,
            child: SizedBox(
              width: 850,
              child: Column(
                children: [
                  Row(
                    children: [
                      _tableHeader(context, 'Day', 118),
                      for (final period in periodLabels)
                        _tableHeader(context, period, 122),
                    ],
                  ),
                  for (final day in days)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _dayCell(context, day),
                        for (var period = 0;
                            period < periodLabels.length;
                            period++)
                          _scheduleCell(context, day, period),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  Widget _tableHeader(BuildContext context, String text, double width) =>
      Container(
        width: width,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: context.dividerColor),
            right: BorderSide(color: context.dividerColor),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
      );

  Widget _dayCell(BuildContext context, String day) => Container(
    width: 118,
    height: 86,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(color: context.dividerColor),
        right: BorderSide(color: context.dividerColor),
      ),
    ),
    child: Text(
      day,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: context.textPrimary,
      ),
    ),
  );

  Widget _scheduleCell(BuildContext context, String day, int period) {
    final items = _sessions
        .where(
          (session) =>
              session.deadline == null &&
              session.day == day &&
              session.period == period,
        )
        .toList();
    return Container(
      width: 122,
      height: 86,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: context.dividerColor),
          right: BorderSide(color: context.dividerColor),
        ),
      ),
      child: Column(
        children: items
            .map(
              (session) => Expanded(
                child: InkWell(
                  onTap: () => _editSession(session),
                  borderRadius: BorderRadius.circular(7),
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: session.type == 'Lab' ? labColor : lectureColor,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      '${session.courseName}\n${session.courseCode}\n${session.location}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        height: 1.12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildUpcoming(BuildContext context) {
    final items = _upcoming;
    if (items.isEmpty) {
      return AppCard(
        padding: const EdgeInsets.all(16),
        child: Text(
          'No upcoming schedule items.',
          style: TextStyle(color: context.textMuted),
        ),
      );
    }
    return AppCard(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, _) =>
            Divider(height: 1, color: context.dividerColor),
        itemBuilder: (context, index) {
          final item = items[index];
          final deadline = item.deadline;
          final isDeadline = deadline != null;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 58,
                  child: Text(
                    isDeadline ? '11:59 PM' : _periodStart(item.period),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                ),
                Container(
                  width: 4,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isDeadline
                        ? const Color(0xFFEF4444)
                        : item.type == 'Lab'
                        ? labColor
                        : lectureColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isDeadline
                            ? '${item.taskTitle ?? 'Deadline'} · ${item.courseCode}'
                            : item.courseName,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isDeadline
                            ? 'Due ${deadline.year}-${deadline.month.toString().padLeft(2, '0')}-${deadline.day.toString().padLeft(2, '0')}'
                            : '${item.day} · ${item.type} · ${item.location}',
                        style: TextStyle(
                          color: context.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRegistration(BuildContext context) {
    final available = _catalog
        .where((course) => course.semester == _semester)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
            initialValue: _semester,
            decoration: const InputDecoration(labelText: 'Semester'),
            items: const [
              DropdownMenuItem(value: 'Spring', child: Text('Spring')),
              DropdownMenuItem(value: 'Fall', child: Text('Fall')),
            ],
            onChanged: (value) => setState(() {
              _semester = value!;
              _selectedCodes.clear();
            }),
          ),
        const SizedBox(height: 10),
        ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 260),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: available.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final course = available[index];
                final completed = _repository
                    .getCompletedCourseCodes()
                    .contains(course.code);
                return CheckboxListTile(
                  value: _selectedCodes.contains(course.code),
                  enabled: !completed,
                  title: Text(
                    '${course.code} · ${course.name}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  subtitle: Text(
                    '${course.creditHours} credit hours · ${course.year}'
                    '${course.prerequisites.isEmpty ? '' : ' · Prerequisites: ${course.prerequisites.join(', ')}'}',
                    style: TextStyle(
                      fontSize: 11,
                      color: completed
                          ? const Color(0xFF16A34A)
                          : context.textMuted,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        _selectedCodes.add(course.code);
                      } else {
                        _selectedCodes.remove(course.code);
                      }
                    });
                  },
                );
              },
            ),
          ),
        const SizedBox(height: 12),
        SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _registerSelected,
              child: const Text('Register selected classes'),
            ),
          ),
      ],
    );
  }

  Widget _buildRegistered(BuildContext context) {
    final courseCodes = _sessions
        .map((session) => session.courseCode)
        .toSet()
        .toList();
    if (courseCodes.isEmpty) {
      return AppCard(
        padding: const EdgeInsets.all(16),
        child: Text(
          'No registered classes.',
          style: TextStyle(color: context.textMuted),
        ),
      );
    }
    return AppCard(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: courseCodes.length,
        separatorBuilder: (_, _) =>
            Divider(height: 1, color: context.dividerColor),
        itemBuilder: (context, index) {
          final code = courseCodes[index];
          final courseSession = _sessions.firstWhere(
            (session) => session.courseCode == code,
          );
          final course = _catalog.firstWhere(
            (item) => item.code == code,
            orElse: () => ScheduleCourse(
              code: code,
              name: courseSession.courseName,
              creditHours: 3,
              year: 'Custom',
              semester: _semester,
              prerequisites: const [],
            ),
          );
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${course.code} · ${course.name}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${course.creditHours} credit hours',
                        style: TextStyle(
                          fontSize: 12,
                          color: context.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit class',
                  onPressed: () => _editSession(courseSession),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Unregister class',
                  onPressed: () => _unregister(code),
                  icon: const Icon(Icons.delete_outline),
                  color: const Color(0xFFDC2626),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}



