import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon_badge.dart';
import '../../domain/entities/home_item_entity.dart';

class QuickAccessGrid extends StatelessWidget {
  final int classesTodayCount;
  final String? scheduleSubtitle;
  final int newUpdatesCount;
  final WeatherEntity weather;
  final VoidCallback? onScheduleTap;
  final VoidCallback? onAnnouncementsTap;
  final VoidCallback? onCampusTap;
  final VoidCallback? onProfileTap;

  const QuickAccessGrid({
    super.key,
    required this.classesTodayCount,
    this.scheduleSubtitle,
    required this.newUpdatesCount,
    required this.weather,
    this.onScheduleTap,
    this.onAnnouncementsTap,
    this.onCampusTap,
    this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    final scaledBody = MediaQuery.textScalerOf(context).scale(14);
    final useVerticalLayout = scaledBody > 19;

    final scheduleTile = _QuickAccessTile(
      icon: Icons.calendar_today_outlined,
      iconColor: AppColors.primary,
      iconBg: AppColors.primaryTintLight,
      title: 'Schedule',
      subtitle: scheduleSubtitle ?? '$classesTodayCount classes today',
      vertical: useVerticalLayout,
      onTap: onScheduleTap,
    );

    final announcementsTile = _QuickAccessTile(
      icon: Icons.campaign_outlined,
      iconColor: AppColors.orange,
      iconBg: AppColors.orangeTint,
      title: 'Announcements',
      subtitle: newUpdatesCount == 0
          ? 'All caught up'
          : '$newUpdatesCount new updates',
      vertical: useVerticalLayout,
      onTap: onAnnouncementsTap,
    );

    final campusTile = _QuickAccessTile(
      icon: Icons.account_balance_outlined,
      iconColor: context.isDarkMode ? const Color(0xFF94A3B8) : AppColors.slate,
      iconBg: AppColors.slateTint,
      title: 'Campus info',
      subtitle: '${weather.temperature}° · ${weather.condition}',
      vertical: useVerticalLayout,
      onTap: onCampusTap,
    );

    final profileTile = _QuickAccessTile(
      icon: Icons.person_outline,
      iconColor: context.isDarkMode ? const Color(0xFFA78BFA) : AppColors.indigo,
      iconBg: AppColors.indigoTint,
      title: 'My profile',
      subtitle: 'View student profile',
      vertical: useVerticalLayout,
      onTap: onProfileTap,
    );

    return AppCard(
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: scheduleTile),
                VerticalDivider(width: 1, color: context.dividerColor),
                Expanded(child: announcementsTile),
              ],
            ),
          ),
          Divider(height: 1, color: context.dividerColor),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: campusTile),
                VerticalDivider(width: 1, color: context.dividerColor),
                Expanded(child: profileTile),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAccessTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final bool vertical;
  final VoidCallback? onTap;

  const _QuickAccessTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.vertical,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final badge = AppIconBadge(
      icon: icon,
      iconColor: iconColor,
      backgroundColor: iconBg,
      size: 38,
      iconSize: 20,
      borderRadius: 10,
    );

    final labels = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.5,
            color: context.textMuted,
          ),
        ),
      ],
    );

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: vertical
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  badge,
                  const SizedBox(height: 10),
                  labels,
                ],
              )
            : Row(
                children: [
                  badge,
                  const SizedBox(width: 10),
                  Expanded(child: labels),
                ],
              ),
      ),
    );
  }
}
