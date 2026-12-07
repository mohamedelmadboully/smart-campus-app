import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../announcements/presentation/pages/announcements_page.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import 'admin_schedule_approvals_page.dart';
import 'admin_students_page.dart';

/// Dedicated shell for the Admin account (`admin@alexu.eg`).
/// Restricted strictly to Admin responsibilities:
/// 1. Post/Edit/Delete Announcements & Lock/Unlock Updates
/// 2. Review & Accept/Lock Student Course Schedules
/// 3. Admin Account & Sign Out
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _navIndex,
        children: [
          AnnouncementsPage(
            onOpenProfile: () => setState(() => _navIndex = 3),
          ),
          AdminScheduleApprovalsPage(
            onOpenProfile: () => setState(() => _navIndex = 3),
          ),
          AdminStudentsPage(
            onOpenProfile: () => setState(() => _navIndex = 3),
          ),
          const _AdminAccountPage(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: context.surfaceColor,
          border: Border(top: BorderSide(color: context.borderColor)),
        ),
        child: BottomNavigationBar(
          currentIndex: _navIndex,
          onTap: (index) => setState(() => _navIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: context.surfaceColor,
          elevation: 0,
          selectedItemColor: context.primaryAccent,
          unselectedItemColor: context.textMuted,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.campaign_outlined),
              activeIcon: Icon(Icons.campaign_rounded),
              label: 'Announcements',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.fact_check_outlined),
              activeIcon: Icon(Icons.fact_check_rounded),
              label: 'Schedules',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_outline_rounded),
              activeIcon: Icon(Icons.people_rounded),
              label: 'Students',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.admin_panel_settings_outlined),
              activeIcon: Icon(Icons.admin_panel_settings_rounded),
              label: 'Admin',
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminAccountPage extends StatelessWidget {
  const _AdminAccountPage();

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().isDark;
    final authState = context.watch<AuthCubit>().state;
    final email = authState is AuthAuthenticated
        ? authState.user.email
        : AppConfig.adminEmail;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 14, bottom: 24),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTopBar(
                title: 'Admin Console',
                subtitle: 'Center ID · ${AppConfig.centerId}',
                userInitials: 'AD',
                actionIcon: isDark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                actionTooltip:
                    isDark ? 'Switch to light mode' : 'Switch to dark mode',
                onActionTap: () => context.read<ThemeCubit>().toggleTheme(),
              ),
              const SizedBox(height: 18),
              AppGradientCard(
                colors: const [AppColors.navyStart, AppColors.navyEnd],
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/alexu_fcds_logo.png',
                      height: 68,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Campus Administrator',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Center ID: ${AppConfig.centerId}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ADMIN PERMISSIONS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: context.primaryAccent,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const _PermissionRow(
                      icon: Icons.campaign_outlined,
                      title: 'Post, edit & delete announcements',
                    ),
                    const SizedBox(height: 10),
                    const _PermissionRow(
                      icon: Icons.lock_clock_outlined,
                      title: 'Close or reopen campus updates',
                    ),
                    const SizedBox(height: 10),
                    const _PermissionRow(
                      icon: Icons.fact_check_outlined,
                      title: 'Accept & lock student course schedules',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.primary,
                  title: Text(
                    'Dark mode',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    'Saved locally with SharedPreferences',
                    style: TextStyle(fontSize: 12, color: context.textMuted),
                  ),
                  value: isDark,
                  onChanged: (_) => context.read<ThemeCubit>().toggleTheme(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => context.read<AuthCubit>().signOut(),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.danger,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: const Text(
                  'Sign out',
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

class _PermissionRow extends StatelessWidget {
  final IconData icon;
  final String title;

  const _PermissionRow({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: context.primaryAccent),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: context.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
