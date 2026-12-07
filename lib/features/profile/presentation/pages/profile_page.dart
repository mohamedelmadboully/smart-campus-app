import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_state_view.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../widgets/academic_stats_card.dart';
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
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ProfileCubit>();
    if (cubit.state is ProfileInitial) {
      cubit.loadProfile();
    }
    _listenToLiveProfileUpdates();
  }

  void _listenToLiveProfileUpdates() {
    if (Firebase.apps.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _profileSub = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen((snapshot) async {
          if (!mounted) return;
          final data = snapshot.data();
          if (data != null && data['isDisabled'] == true) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Your account was disabled by Admin. Signing out...',
                ),
              ),
            );
            await context.read<AuthCubit>().signOut();
            return;
          }
          await context.read<ProfileCubit>().loadProfile(showLoading: false);
        });
  }

  @override
  void dispose() {
    _profileSub?.cancel();
    super.dispose();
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
          'You will be signed out and returned to the login screen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await context.read<AuthCubit>().signOut();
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
              padding: const EdgeInsets.only(top: 14, bottom: 24),
              child: ResponsiveContainer(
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
                    ),
                    const SizedBox(height: 18),
                    ProfileHeroCard(profile: profile),
                    const SizedBox(height: 12),
                    AppCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            size: 18,
                            color: context.primaryAccent,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Full name, profile photo, GPA, and credits are managed by Admin.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: context.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    PersonalInfoCard(profile: profile),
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
            ),
          );
        },
      ),
    );
  }
}
