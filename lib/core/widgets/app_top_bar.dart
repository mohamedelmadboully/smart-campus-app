import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_icon_badge.dart';
import 'user_avatar.dart';

/// Shared screen top bar used across Home and Profile screens.
class AppTopBar extends StatelessWidget {
  final String title;
  final String subtitle;
  final String userInitials;
  final String? photoUrl;
  final IconData actionIcon;
  final String actionTooltip;
  final VoidCallback? onActionTap;
  final VoidCallback? onAvatarTap;

  const AppTopBar({
    super.key,
    required this.title,
    required this.subtitle,
    required this.userInitials,
    this.photoUrl,
    this.actionIcon = Icons.settings_outlined,
    this.actionTooltip = 'Settings',
    this.onActionTap,
    this.onAvatarTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(fontSize: 13, color: context.textMuted),
              ),
            ],
          ),
        ),
        if (onActionTap != null) ...[
          const SizedBox(width: 12),
          AppCircleIconButton(
            icon: actionIcon,
            tooltip: actionTooltip,
            onTap: onActionTap,
          ),
          const SizedBox(width: 10),
        ] else
          const SizedBox(width: 12),
        UserAvatar(
          photoUrl: photoUrl,
          initials: userInitials,
          size: 38,
          fontSize: 13,
          onTap: onAvatarTap,
          semanticLabel: 'Open student profile',
        ),
      ],
    );
  }
}
