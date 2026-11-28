import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon_badge.dart';

class ProfileActionsCard extends StatelessWidget {
  final String themeModeLabel;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onSignOutTap;

  const ProfileActionsCard({
    super.key,
    this.themeModeLabel = 'Light mode',
    this.onSettingsTap,
    this.onSignOutTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          _ActionTile(
            icon: Icons.settings_outlined,
            iconColor: context.isDarkMode
                ? AppColors.darkTextPrimary
                : AppColors.navyStart,
            iconBg: AppColors.slateTint,
            label: 'Settings',
            labelColor: context.textMuted,
            subtitle: 'App preferences · $themeModeLabel',
            onTap: onSettingsTap,
          ),
          Divider(height: 1, color: context.dividerColor),
          _ActionTile(
            icon: Icons.logout,
            iconColor: AppColors.danger,
            iconBg: AppColors.dangerTint,
            label: 'Sign out',
            labelColor: AppColors.danger,
            subtitle: 'Securely leave your account',
            onTap: onSignOutTap,
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final Color labelColor;
  final String subtitle;
  final VoidCallback? onTap;

  const _ActionTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.labelColor,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            AppIconBadge(
              icon: icon,
              iconColor: iconColor,
              backgroundColor: iconBg,
              size: 40,
              iconSize: 20,
              borderRadius: 12,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 12, color: labelColor),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 18, color: context.textMuted),
          ],
        ),
      ),
    );
  }
}
