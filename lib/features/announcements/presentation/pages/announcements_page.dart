import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_state_view.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../profile/presentation/cubit/profile_cubit.dart';
import '../../../profile/presentation/cubit/profile_state.dart';
import '../../data/models/announcement_model.dart';
import '../../data/services/announcements_service.dart';
import '../widgets/announcement_sheet.dart';

class AnnouncementsPage extends StatefulWidget {
  final VoidCallback? onOpenProfile;
  final AnnouncementsService? service;

  const AnnouncementsPage({
    super.key,
    this.onOpenProfile,
    this.service,
  });

  @override
  State<AnnouncementsPage> createState() => _AnnouncementsPageState();
}

class _AnnouncementsPageState extends State<AnnouncementsPage> {
  late final AnnouncementsService _service;
  late final Stream<List<Announcement>> _announcementsStream;
  late final Stream<bool> _updatesLockedStream;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AnnouncementsService();
    _announcementsStream = _service.watchAnnouncements();
    _updatesLockedStream = _service.watchUpdatesLocked();
  }

  bool _isAdminUser(BuildContext context) {
    final state = context.read<AuthCubit>().state;
    return state is AuthAuthenticated && state.user.isAdmin;
  }

  Future<void> _openForm({Announcement? announcement}) async {
    if (!_isAdminUser(context)) return;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => AnnouncementSheet(
        existing: announcement,
        onSubmit: (title, body) {
          if (announcement == null) {
            return _service.addAnnouncement(title: title, body: body);
          }
          return _service.updateAnnouncement(
            id: announcement.id,
            title: title,
            body: body,
          );
        },
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            announcement == null
                ? 'Announcement posted'
                : 'Announcement updated',
          ),
        ),
      );
    }
  }

  Future<void> _toggleUpdatesLock(bool locked) async {
    if (!_isAdminUser(context)) return;
    try {
      await _service.setUpdatesLocked(locked);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            locked
                ? 'Updates closed by Admin.'
                : 'Updates reopened by Admin.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update lock state: $e')),
      );
    }
  }

  Future<void> _confirmDelete(Announcement item) async {
    if (!_isAdminUser(context)) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete announcement?'),
        content: Text('Remove "${item.title}" for all students?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _service.deleteAnnouncement(item.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Announcement deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().isDark;
    final authState = context.watch<AuthCubit>().state;
    final isAdmin = authState is AuthAuthenticated && authState.user.isAdmin;

    return StreamBuilder<bool>(
      stream: _updatesLockedStream,
      initialData: _service.currentUpdatesLocked,
      builder: (context, lockSnapshot) {
        final updatesLocked = lockSnapshot.data ?? false;

        return Scaffold(
          // Only Admin can post announcements, and only while updates are open.
          floatingActionButton: isAdmin && !updatesLocked
              ? FloatingActionButton.extended(
                  heroTag: 'announcements_fab',
                  onPressed: () => _openForm(),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add),
                  label: const Text('New Update'),
                )
              : null,
          body: SafeArea(
            child: BlocBuilder<ProfileCubit, ProfileState>(
              builder: (context, profileState) {
                final initials = profileState is ProfileLoaded
                    ? profileState.profile.initials
                    : (isAdmin ? 'AD' : 'SC');
                final photoUrl = profileState is ProfileLoaded
                    ? profileState.profile.photoUrl
                    : '';

                return ResponsiveContainer(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 14, bottom: 12),
                        child: AppTopBar(
                          title: isAdmin
                              ? 'Manage Announcements'
                              : 'Campus Updates',
                          subtitle: isAdmin
                              ? 'Admin broadcast & updates control'
                              : 'Official announcements (read-only)',
                          userInitials: initials,
                          photoUrl: photoUrl,
                          actionIcon: isDark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          actionTooltip: isDark
                              ? 'Switch to light mode'
                              : 'Switch to dark mode',
                          onActionTap: () =>
                              context.read<ThemeCubit>().toggleTheme(),
                          onAvatarTap: widget.onOpenProfile,
                        ),
                      ),
                      if (isAdmin) ...[
                        AppCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          child: SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            activeThumbColor: AppColors.danger,
                            secondary: Icon(
                              updatesLocked
                                  ? Icons.lock_rounded
                                  : Icons.campaign_outlined,
                              color: updatesLocked
                                  ? AppColors.danger
                                  : context.primaryAccent,
                            ),
                            title: Text(
                              updatesLocked
                                  ? 'Updates Closed (Locked)'
                                  : 'Updates Open',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: context.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              updatesLocked
                                  ? 'Posting and editing updates are locked.'
                                  : 'Toggle on to close updates across the campus.',
                              style: TextStyle(
                                fontSize: 12,
                                color: context.textMuted,
                              ),
                            ),
                            value: updatesLocked,
                            onChanged: _toggleUpdatesLock,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ] else if (updatesLocked) ...[
                        AppCard(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.lock_outline_rounded,
                                color: AppColors.orange,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Campus updates are currently closed by Admin.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: context.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      Expanded(
                        child: StreamBuilder<List<Announcement>>(
                          stream: _announcementsStream,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                    ConnectionState.waiting &&
                                !snapshot.hasData) {
                              return const AppLoadingView(
                                message: 'Listening for live campus updates...',
                              );
                            }

                            if (snapshot.hasError) {
                              return AppErrorView(
                                message:
                                    'Unable to load announcements. Check your internet connection or Firebase Realtime Database rules.',
                                onRetry: () => setState(() {}),
                              );
                            }

                            final announcements = snapshot.data ?? [];
                            if (announcements.isEmpty) {
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.campaign_outlined,
                                        size: 48,
                                        color: context.textMuted,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'No announcements yet',
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                          color: context.textPrimary,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        isAdmin
                                            ? 'Tap "New Update" to broadcast an announcement to all students.'
                                            : 'Official campus updates posted by Admin will appear here live.',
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
                              padding: const EdgeInsets.only(
                                top: 4,
                                bottom: 96,
                              ),
                              itemCount: announcements.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final item = announcements[index];
                                return _AnnouncementCard(
                                  announcement: item,
                                  canManage: isAdmin && !updatesLocked,
                                  onEdit: () => _openForm(announcement: item),
                                  onDelete: () => _confirmDelete(item),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({
    required this.announcement,
    required this.canManage,
    required this.onEdit,
    required this.onDelete,
  });

  final Announcement announcement;
  final bool canManage;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.fromLTRB(16, 14, canManage ? 8 : 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  announcement.title.isEmpty
                      ? 'Untitled Update'
                      : announcement.title,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
              if (canManage)
                PopupMenuButton<String>(
                  tooltip: 'Announcement actions',
                  onSelected: (value) {
                    if (value == 'edit') onEdit();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: 10),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, size: 18),
                          SizedBox(width: 10),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
          if (announcement.body.isNotEmpty) ...[
            const SizedBox(height: 6),
            Padding(
              padding: EdgeInsets.only(right: canManage ? 8 : 0),
              child: Text(
                announcement.body,
                style: TextStyle(
                  fontSize: 13.5,
                  color: context.textSecondary,
                  height: 1.45,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.schedule_outlined,
                size: 14,
                color: context.textMuted,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  announcement.formattedDate(),
                  style: TextStyle(
                    fontSize: 12,
                    color: context.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
