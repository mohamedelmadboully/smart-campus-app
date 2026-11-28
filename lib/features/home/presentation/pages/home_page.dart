import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/app_icon_badge.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../../core/widgets/app_state_view.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../profile/presentation/cubit/profile_cubit.dart';
import '../../../profile/presentation/cubit/profile_state.dart';
import '../../domain/entities/home_item_entity.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import '../widgets/campus_update_card.dart';
import '../widgets/hero_banner_card.dart';
import '../widgets/quick_access_grid.dart';
import '../widgets/up_next_schedule_card.dart';
import '../widgets/weather_banner_card.dart';

class HomePage extends StatefulWidget {
  final VoidCallback? onOpenProfile;
  final ValueChanged<String>? onNavigateSection;

  const HomePage({
    super.key,
    this.onOpenProfile,
    this.onNavigateSection,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().loadHomeData();
  }

  void _showClassDetails(ClassSessionEntity session) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: context.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Color(session.accentColorHex),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      session.courseCode,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: context.primaryAccent,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: context.primaryTint,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.offline_pin_outlined,
                            size: 14,
                            color: context.primaryAccent,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Available offline',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: context.primaryAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  session.title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                _DetailMetaRow(
                  icon: Icons.calendar_today_outlined,
                  label: '${session.day} · ${session.startTime} – ${session.endTime}',
                ),
                const SizedBox(height: 8),
                _DetailMetaRow(
                  icon: Icons.location_on_outlined,
                  label: session.location,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAnnouncementDetails(CampusUpdateEntity update) {
    if (update.isUnread) {
      context.read<HomeCubit>().markUpdateAsRead(update.id);
    }

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: context.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${update.department} · ${update.timeLabel}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: context.primaryAccent,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  update.title,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  update.body,
                  style: TextStyle(
                    fontSize: 14,
                    color: context.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().isDark;

    return SafeArea(
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading || state is HomeInitial) {
            return const AppLoadingView(message: 'Loading your campus day...');
          }
          if (state is HomeError) {
            return AppErrorView(
              message: state.message,
              onRetry: () => context.read<HomeCubit>().loadHomeData(),
            );
          }

          final data = (state as HomeLoaded).data;

          return BlocBuilder<ProfileCubit, ProfileState>(
            builder: (context, profileState) {
              final initials = profileState is ProfileLoaded
                  ? profileState.profile.initials
                  : data.userInitials;
              final photoUrl = profileState is ProfileLoaded
                  ? profileState.profile.photoUrl
                  : '';

              return RefreshIndicator(
                color: context.primaryAccent,
                onRefresh: () =>
                    context.read<HomeCubit>().loadHomeData(showLoading: false),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTopBar(
                        title: data.greeting,
                        subtitle: data.dateLabel,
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
                      const SizedBox(height: 18),
                      HeroBannerCard(
                        termWeekLabel: data.termWeekLabel,
                        title: data.heroTitle,
                        subtitle: data.heroSubtitle,
                        onViewDayTap: () =>
                            widget.onNavigateSection?.call('Schedule'),
                      ),
                      const SizedBox(height: 24),
                      const AppSectionHeader(title: 'Quick access'),
                      const SizedBox(height: 12),
                      QuickAccessGrid(
                        classesTodayCount: data.classesTodayCount,
                        newUpdatesCount: data.newUpdatesCount,
                        weather: data.weather,
                        onScheduleTap: () =>
                            widget.onNavigateSection?.call('Schedule'),
                        onAnnouncementsTap: () =>
                            widget.onNavigateSection?.call('Announcements'),
                        onCampusTap: () =>
                            widget.onNavigateSection?.call('Campus Info'),
                        onProfileTap: widget.onOpenProfile,
                      ),
                      const SizedBox(height: 24),
                      AppSectionHeader(
                        eyebrow: 'Today · Offline ready',
                        title: 'Up next',
                        actionLabel: 'Full schedule',
                        onActionTap: () =>
                            widget.onNavigateSection?.call('Schedule'),
                      ),
                      const SizedBox(height: 12),
                      UpNextScheduleCard(
                        classes: data.upcomingClasses,
                        onClassTap: _showClassDetails,
                      ),
                      const SizedBox(height: 20),
                      WeatherBannerCard(
                        weather: data.weather,
                        onTap: () =>
                            widget.onNavigateSection?.call('Campus Info'),
                      ),
                      const SizedBox(height: 24),
                      AppSectionHeader(
                        eyebrow: 'Campus feed · Live',
                        title: 'Latest updates',
                        trailing: AppCircleIconButton(
                          icon: Icons.arrow_forward,
                          iconSize: 16,
                          size: 34,
                          tooltip: 'All campus announcements',
                          onTap: () =>
                              widget.onNavigateSection?.call('Announcements'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...data.latestUpdates.map(
                        (update) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: CampusUpdateCard(
                            update: update,
                            onTap: () => _showAnnouncementDetails(update),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _DetailMetaRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _DetailMetaRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: context.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 14, color: context.textSecondary),
          ),
        ),
      ],
    );
  }
}
