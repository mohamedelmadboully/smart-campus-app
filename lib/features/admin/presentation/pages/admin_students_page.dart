import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_state_view.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../../core/widgets/user_avatar.dart';

class _AdminStudentRecord {
  final String uid;
  final String name;
  final String email;
  final String studentId;
  final String photoUrl;
  final double gpa;
  final int creditsCompleted;
  final int totalCredits;
  final bool isDisabled;

  const _AdminStudentRecord({
    required this.uid,
    required this.name,
    required this.email,
    required this.studentId,
    required this.photoUrl,
    required this.gpa,
    required this.creditsCompleted,
    required this.totalCredits,
    required this.isDisabled,
  });

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'ST';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  static double _parseDouble(dynamic raw, {double fallback = 0.0}) {
    if (raw is num) return raw.toDouble();
    if (raw is String) return double.tryParse(raw.trim()) ?? fallback;
    return fallback;
  }

  static int _parseInt(dynamic raw, {int fallback = 0}) {
    if (raw is num) return raw.toInt();
    if (raw is String) return int.tryParse(raw.trim()) ?? fallback;
    return fallback;
  }

  factory _AdminStudentRecord.fromDoc(String uid, Map<String, dynamic> data) {
    final email = (data['email'] ?? '').toString();
    final rawName = (data['name'] ?? data['full_name'] ?? data['fullName'] ?? '')
        .toString()
        .trim();
    final rawStudentId = (data['student_id'] ?? data['studentId'])
        ?.toString()
        .trim();
    return _AdminStudentRecord(
      uid: uid,
      name: rawName.isNotEmpty
          ? rawName
          : (email.contains('@') ? email.split('@').first : 'Student'),
      email: email,
      studentId: (rawStudentId != null && rawStudentId.isNotEmpty)
          ? rawStudentId
          : AppConfig.studentIdForUid(uid),
      photoUrl: (data['photoUrl'] ?? data['photo_url'] ?? '').toString(),
      gpa: _parseDouble(
        data['current_gpa'] ?? data['currentGpa'] ?? data['gpa'],
        fallback: 0.0,
      ),
      creditsCompleted: _parseInt(
        data['credits_completed'] ??
            data['creditsCompleted'] ??
            data['credits'],
        fallback: 0,
      ),
      totalCredits: _parseInt(
        data['total_credits'] ?? data['totalCredits'],
        fallback: 140,
      ),
      isDisabled: data['isDisabled'] == true,
    );
  }
}

class AdminStudentsPage extends StatefulWidget {
  final VoidCallback? onOpenProfile;

  const AdminStudentsPage({super.key, this.onOpenProfile});

  @override
  State<AdminStudentsPage> createState() => _AdminStudentsPageState();
}

class _AdminStudentsPageState extends State<AdminStudentsPage> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Stream<List<_AdminStudentRecord>> _studentsStream() {
    if (Firebase.apps.isEmpty) {
      return Stream.value(const []);
    }
    return FirebaseFirestore.instance.collection('users').snapshots().map((
      snapshot,
    ) {
      final list = <_AdminStudentRecord>[];
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final email = (data['email'] ?? '').toString().trim().toLowerCase();
        if (email == AppConfig.adminEmail || data['role'] == 'admin') continue;
        list.add(_AdminStudentRecord.fromDoc(doc.id, data));
      }
      list.sort((a, b) => a.studentId.compareTo(b.studentId));
      return list;
    });
  }

  Future<void> _toggleDisabled(_AdminStudentRecord student, bool disable) async {
    if (Firebase.apps.isEmpty) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(student.uid)
          .set({
            'isDisabled': disable,
            'status_label': disable ? 'Disabled' : 'Active student',
          }, SetOptions(merge: true));
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              disable
                  ? '${student.name} account disabled.'
                  : '${student.name} account activated.',
            ),
          ),
        );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status: $e')),
      );
    }
  }

  void _openEditStudent(_AdminStudentRecord student) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EditStudentSheet(student: student),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().isDark;

    return Scaffold(
      body: SafeArea(
        child: ResponsiveContainer(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 14, bottom: 12),
                child: AppTopBar(
                  title: 'Manage Students',
                  subtitle: 'Search by Student ID · Edit GPA, credits & photo',
                  userInitials: 'AD',
                  actionIcon: isDark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  actionTooltip:
                      isDark ? 'Switch to light mode' : 'Switch to dark mode',
                  onActionTap: () => context.read<ThemeCubit>().toggleTheme(),
                  onAvatarTap: widget.onOpenProfile,
                ),
              ),
              TextField(
                controller: _searchController,
                onChanged: (value) =>
                    setState(() => _query = value.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Search by Student ID, name, or email...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: StreamBuilder<List<_AdminStudentRecord>>(
                  stream: _studentsStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting &&
                        !snapshot.hasData) {
                      return const AppLoadingView(
                        message: 'Loading student accounts...',
                      );
                    }
                    if (snapshot.hasError) {
                      return AppErrorView(
                        message:
                            'Unable to load student accounts. Check your internet connection.',
                        onRetry: () => setState(() {}),
                      );
                    }

                    final all = snapshot.data ?? [];
                    final filtered = _query.isEmpty
                        ? all
                        : all.where((s) {
                            return s.studentId.toLowerCase().contains(_query) ||
                                s.name.toLowerCase().contains(_query) ||
                                s.email.toLowerCase().contains(_query);
                          }).toList();

                    if (filtered.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.people_outline_rounded,
                                size: 48,
                                color: context.textMuted,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _query.isEmpty
                                    ? 'No student accounts yet'
                                    : 'No student matched "$_query"',
                                style: TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w700,
                                  color: context.textPrimary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final student = filtered[index];
                        final statusColor = student.isDisabled
                            ? AppColors.danger
                            : const Color(0xFF16A34A);

                        return AppCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  UserAvatar(
                                    photoUrl: student.photoUrl,
                                    initials: student.initials,
                                    size: 46,
                                    fontSize: 15,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          student.name,
                                          style: TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w700,
                                            color: context.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${student.studentId} · ${student.email}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: context.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Edit student',
                                    onPressed: () => _openEditStudent(student),
                                    icon: const Icon(Icons.edit_outlined),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  _StatChip(
                                    label:
                                        'GPA ${student.gpa.toStringAsFixed(2)}',
                                  ),
                                  _StatChip(
                                    label:
                                        'Credits ${student.creditsCompleted}/${student.totalCredits}',
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusColor.withValues(
                                        alpha: 0.14,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      student.isDisabled
                                          ? 'Disabled'
                                          : 'Active',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: statusColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () =>
                                          _openEditStudent(student),
                                      icon: const Icon(
                                        Icons.manage_accounts_outlined,
                                        size: 16,
                                      ),
                                      label: const Text('Edit Details'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: FilledButton.icon(
                                      onPressed: () => _toggleDisabled(
                                        student,
                                        !student.isDisabled,
                                      ),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: student.isDisabled
                                            ? const Color(0xFF16A34A)
                                            : AppColors.danger,
                                        foregroundColor: Colors.white,
                                      ),
                                      icon: Icon(
                                        student.isDisabled
                                            ? Icons.check_circle_outline
                                            : Icons.block_rounded,
                                        size: 16,
                                      ),
                                      label: Text(
                                        student.isDisabled
                                            ? 'Activate'
                                            : 'Disable',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;

  const _StatChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: context.primaryTint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: context.primaryAccent,
        ),
      ),
    );
  }
}

class _EditStudentSheet extends StatefulWidget {
  final _AdminStudentRecord student;

  const _EditStudentSheet({required this.student});

  @override
  State<_EditStudentSheet> createState() => _EditStudentSheetState();
}

class _EditStudentSheetState extends State<_EditStudentSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _photoUrlController;
  late final TextEditingController _gpaController;
  late final TextEditingController _creditsController;
  late final TextEditingController _totalCreditsController;
  late bool _isDisabled;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.student.name);
    _photoUrlController = TextEditingController(text: widget.student.photoUrl);
    _gpaController = TextEditingController(
      text: widget.student.gpa.toStringAsFixed(2),
    );
    _creditsController = TextEditingController(
      text: widget.student.creditsCompleted.toString(),
    );
    _totalCreditsController = TextEditingController(
      text: widget.student.totalCredits.toString(),
    );
    _isDisabled = widget.student.isDisabled;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _photoUrlController.dispose();
    _gpaController.dispose();
    _creditsController.dispose();
    _totalCreditsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);

    try {
      final gpa = double.parse(_gpaController.text.trim());
      final credits = int.parse(_creditsController.text.trim());
      final totalCredits = int.parse(_totalCreditsController.text.trim());

      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.student.uid)
          .set({
            'name': _nameController.text.trim(),
            'photoUrl': _photoUrlController.text.trim(),
            'current_gpa': gpa,
            'credits_completed': credits,
            'total_credits': totalCredits,
            'isDisabled': _isDisabled,
            'status_label': _isDisabled ? 'Disabled' : 'Active student',
          }, SetOptions(merge: true));

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Updated ${widget.student.studentId}')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save changes: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 24),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Edit Student · ${widget.student.studentId}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: UserAvatar(
                  photoUrl: _photoUrlController.text,
                  initials: widget.student.initials,
                  size: 68,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _photoUrlController,
                keyboardType: TextInputType.url,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Profile photo URL',
                  hintText: 'https://example.com/photo.jpg',
                  prefixIcon: Icon(Icons.link_rounded),
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) return null;
                  final uri = Uri.tryParse(trimmed);
                  if (uri == null ||
                      !(uri.isScheme('http') || uri.isScheme('https')) ||
                      uri.host.isEmpty) {
                    return 'Enter a valid http(s) URL or leave empty';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _gpaController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'GPA (0.0 - 4.0)',
                      ),
                      validator: (v) {
                        final parsed = double.tryParse(v?.trim() ?? '');
                        if (parsed == null || parsed < 0 || parsed > 4.0) {
                          return '0.0 - 4.0';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _creditsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Completed hrs',
                      ),
                      validator: (v) {
                        final parsed = int.tryParse(v?.trim() ?? '');
                        if (parsed == null || parsed < 0) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _totalCreditsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Total hrs',
                      ),
                      validator: (v) {
                        final parsed = int.tryParse(v?.trim() ?? '');
                        if (parsed == null || parsed <= 0) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: const Color(0xFF16A34A),
                title: Text(
                  _isDisabled ? 'Account Disabled' : 'Account Active',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: context.textPrimary,
                  ),
                ),
                subtitle: Text(
                  _isDisabled
                      ? 'Student is blocked from using the app'
                      : 'Student can sign in and access campus services',
                  style: TextStyle(fontSize: 12, color: context.textMuted),
                ),
                value: !_isDisabled,
                onChanged: (active) => setState(() => _isDisabled = !active),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Save Student Changes',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
