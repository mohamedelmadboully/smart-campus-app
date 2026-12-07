import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_state_view.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../../schedule/data/services/schedule_approval_sync_service.dart';

class AdminScheduleApprovalsPage extends StatefulWidget {
  final VoidCallback? onOpenProfile;

  const AdminScheduleApprovalsPage({super.key, this.onOpenProfile});

  @override
  State<AdminScheduleApprovalsPage> createState() =>
      _AdminScheduleApprovalsPageState();
}

class _AdminScheduleApprovalsPageState
    extends State<AdminScheduleApprovalsPage> {
  late final ScheduleApprovalSyncService _syncService;
  late final Stream<List<StudentScheduleRequest>> _requestsStream;

  @override
  void initState() {
    super.initState();
    _syncService = ScheduleApprovalSyncService();
    _requestsStream = _syncService.watchAllStudentRequests();
  }

  String _initials(String name, String email) {
    final source = name.trim().isNotEmpty ? name.trim() : email.trim();
    final parts = source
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

  Future<void> _updateStatus({
    required StudentScheduleRequest student,
    required StudentCourseApprovalItem course,
    required String status,
  }) async {
    try {
      await _syncService.setStudentCourseStatus(
        studentUid: student.uid,
        courseCode: course.code,
        status: status,
      );
      if (!mounted) return;
      final msg = switch (status) {
        'accepted' =>
          'Accepted & locked ${course.code} for ${student.studentName}.',
        'rejected' =>
          'Rejected ${course.code} for ${student.studentName}. Student can edit or drop it.',
        _ => 'Unlocked ${course.code} for ${student.studentName}.',
      };
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status: $e')),
      );
    }
  }

  Future<void> _removeCourse({
    required StudentScheduleRequest student,
    required StudentCourseApprovalItem course,
  }) async {
    try {
      await _syncService.removeCourseForStudent(
        studentUid: student.uid,
        courseCode: course.code,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Removed ${course.code} from ${student.studentName}.',
            ),
          ),
        );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to remove course: $e')),
      );
    }
  }

  Future<void> _acceptAll(StudentScheduleRequest student) async {
    try {
      await _syncService.acceptAllCoursesForStudent(
        studentUid: student.uid,
        courseCodes: student.courses.map((c) => c.code).toList(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Accepted & locked all courses for ${student.studentName}.',
            ),
          ),
        );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to accept courses: $e')),
      );
    }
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
                  title: 'Schedule Approvals',
                  subtitle: 'Live student submissions across devices',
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
              AppCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.sync_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Every student account that registers or changes courses appears here live. Accepting a course locks it instantly on the student\'s phone.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: context.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: StreamBuilder<List<StudentScheduleRequest>>(
                  stream: _requestsStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting &&
                        !snapshot.hasData) {
                      return const AppLoadingView(
                        message: 'Loading student schedule submissions...',
                      );
                    }

                    if (snapshot.hasError) {
                      return AppErrorView(
                        message:
                            'Unable to load student submissions. Check your internet connection and Firestore rules.',
                        onRetry: () => setState(() {}),
                      );
                    }

                    final requests = snapshot.data ?? [];
                    if (requests.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.fact_check_outlined,
                                size: 48,
                                color: context.textMuted,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No student submissions yet',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: context.textPrimary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'When a student registers courses on their phone, their account and courses will appear here automatically.',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: context.textSecondary,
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
                      itemCount: requests.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final req = requests[index];
                        final hasUnaccepted = req.courses.any(
                          (c) => c.status != 'accepted',
                        );

                        return AppCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  UserAvatar(
                                    initials: _initials(
                                      req.studentName,
                                      req.studentEmail,
                                    ),
                                    size: 40,
                                    fontSize: 13,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          req.studentName,
                                          style: TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w700,
                                            color: context.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          req.studentEmail,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: context.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (hasUnaccepted)
                                    FilledButton(
                                      onPressed: () => _acceptAll(req),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFF16A34A,
                                        ),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                      ),
                                      child: const Text(
                                        'Accept All',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                    ),
                                ],
                              ),
                              Divider(height: 22, color: context.dividerColor),
                              ...req.courses.map((course) {
                                final isAccepted = course.status == 'accepted';
                                final isRejected = course.status == 'rejected';
                                final badgeColor = isAccepted
                                    ? const Color(0xFF16A34A)
                                    : isRejected
                                    ? AppColors.danger
                                    : AppColors.orange;
                                final badgeLabel = isAccepted
                                    ? 'Accepted · Locked'
                                    : isRejected
                                    ? 'Rejected'
                                    : 'Pending approval';

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${course.code} · ${course.name}',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: context.textPrimary,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: badgeColor.withValues(
                                                alpha: 0.14,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              badgeLabel,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: badgeColor,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${course.creditHours} credit hours',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: context.textMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        children: [
                                          if (!isAccepted)
                                            FilledButton.icon(
                                              onPressed: () => _updateStatus(
                                                student: req,
                                                course: course,
                                                status: 'accepted',
                                              ),
                                              style: FilledButton.styleFrom(
                                                backgroundColor: const Color(
                                                  0xFF16A34A,
                                                ),
                                                foregroundColor: Colors.white,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 6,
                                                    ),
                                              ),
                                              icon: const Icon(
                                                Icons.check_circle_outline,
                                                size: 16,
                                              ),
                                              label: const Text(
                                                'Accept & Lock',
                                              ),
                                            ),
                                          OutlinedButton.icon(
                                            onPressed: () => _removeCourse(
                                              student: req,
                                              course: course,
                                            ),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: AppColors.danger,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 6,
                                                  ),
                                            ),
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              size: 16,
                                            ),
                                            label: const Text('Remove'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              }),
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
