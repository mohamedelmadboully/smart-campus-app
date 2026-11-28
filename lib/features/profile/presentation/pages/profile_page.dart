import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/app_state_view.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../widgets/academic_stats_card.dart';
import '../widgets/edit_profile_sheet.dart';
import '../widgets/personal_info_card.dart';
import '../widgets/profile_actions_card.dart';
import '../widgets/profile_hero_card.dart';
import '../widgets/settings_sheet.dart';

class ProfilePage extends StatefulWidget {
  final VoidCallback? onOpenHome;

  const ProfilePage({super.key, this.onOpenHome});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<ProfileCubit>();
    if (cubit.state is ProfileInitial) {
      cubit.loadProfile();
    }
  }

  void _openEditProfile(UserProfileEntity profile) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => EditProfileSheet(
        profile: profile,
        onSave: (fullName, photoUrl) async {
          await context.read<ProfileCubit>().updateProfile(
                fullName: fullName,
                photoUrl: photoUrl,
              );
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated')),
          );
        },
      ),
    );
  }

  void _openSettings() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: context.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const SettingsSheet(),
    );
  }

  void _confirmSignOut() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'You will be returned to the login screen when Firebase Authentication is connected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Signed out (demo mode)'),
                ),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().isDark;

    return SafeArea(
      child: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          if (state is ProfileLoading || state is ProfileInitial) {
            return const AppLoadingView(message: 'Loading student profile...');
          }
          if (state is ProfileError) {
            return AppErrorView(
              message: state.message,
              onRetry: () => context.read<ProfileCubit>().loadProfile(),
            );
          }

          final profile = (state as ProfileLoaded).profile;

          return RefreshIndicator(
            color: context.primaryAccent,
            onRefresh: () =>
                context.read<ProfileCubit>().loadProfile(showLoading: false),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              child: Column(
                children: [
                  AppTopBar(
                    title: 'My profile',
                    subtitle: 'Student account',
                    userInitials: profile.initials,
                    photoUrl: profile.photoUrl,
                    actionIcon: Icons.settings_outlined,
                    actionTooltip: 'App preferences',
                    onActionTap: _openSettings,
                    onAvatarTap: () => _openEditProfile(profile),
                  ),
                  const SizedBox(height: 18),
                  ProfileHeroCard(
                    profile: profile,
                    onEditTap: () => _openEditProfile(profile),
                  ),
                  const SizedBox(height: 16),
                  PersonalInfoCard(
                    profile: profile,
                    onEditTap: () => _openEditProfile(profile),
                  ),
                  const SizedBox(height: 16),
                  AcademicStatsCard(
                    gpa: profile.currentGpa,
                    creditsCompleted: profile.creditsCompleted,
                    totalCredits: profile.totalCredits,
                  ),
                  const SizedBox(height: 16),
                  ProfileActionsCard(
                    themeModeLabel: isDark ? 'Dark mode' : 'Light mode',
                    onSettingsTap: _openSettings,
                    onSignOutTap: _confirmSignOut,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
