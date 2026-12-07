import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/app_animations.dart';
import '../../../../core/widgets/app_icon_badge.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../../core/widgets/app_state_view.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../announcements/data/models/announcement_model.dart';
import '../../../announcements/data/services/announcements_service.dart';
import '../../../profile/presentation/cubit/profile_cubit.dart';
import '../../../profile/presentation/cubit/profile_state.dart';
import '../../../schedule/data/datasources/schedule_local_datasource.dart';
import '../../../schedule/data/models/schedule_models.dart';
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

  const HomePage({super.key, this.onOpenProfile, this.onNavigateSection});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Timer? _temporaryChangeTimer;
  late final AnnouncementsService _announcementsService;
  late final Stream<List<Announcement>> _announcementsStream;

  @override
  void initState() {
    super.initState();
    _announcementsService = AnnouncementsService();
    _announcementsStream = _announcementsService.watchAnnouncements();
    context.read<HomeCubit>().loadHomeData();
  }

  String _todayName(DateTime date) => switch (date.weekday) {
    DateTime.saturday => 'Saturday',
    DateTime.sunday => 'Sunday',
    DateTime.monday => 'Monday',
    DateTime.tuesday => 'Tuesday',
    DateTime.wednesday => 'Wednesday',
    DateTime.thursday => 'Thursday',
    _ => 'Friday',
  };

  String _greetingForNow(DateTime now) {
    if (now.hour < 12) return 'Good morning';
    if (now.hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _formattedToday(DateTime now) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${_todayName(now)}, ${months[now.month - 1]} ${now.day}';
  }

  bool _isAssignmentOrProject(ScheduleSession item) {
    final title = item.taskTitle?.toLowerCase() ?? '';
    return title.startsWith('assignment:') || title.startsWith('project:');
  }

  List<ScheduleSession> _visibleScheduleItems(
    List<ScheduleSession> sessions,
    DateTime now,
  ) {
    final today = _todayName(now);
    return sessions.where((item) {
      if (item.deadline != null) return _isAssignmentOrProject(item);
      return item.day == today &&
          (item.type == 'Lecture' || item.type == 'Lab');
    }).toList()
      ..sort((a, b) {
        if (a.deadline != null && b.deadline != null) {
          return a.deadline!.compareTo(b.deadline!);
        }
        if (a.deadline != null) return -1;
        if (b.deadline != null) return 1;
        return a.period.compareTo(b.period);
      });
  }

  Widget _withScheduleData(
    Widget Function(List<ScheduleSession> items, bool hasRegisteredClasses)
    builder,
  ) {
    if (!Hive.isBoxOpen('registered_classes') ||
        !Hive.isBoxOpen('schedule_classes')) {
      return builder([], false);
    }

    final scheduleBox = Hive.box<Map>('schedule_classes');
    return ValueListenableBuilder<Box<Map>>(
      valueListenable: scheduleBox.listenable(),
      builder: (context, _, _) {
        final source = ScheduleLocalDataSourceImpl();
        final sessions = source.getRegisteredSessions();
        _scheduleTemporaryChangeRefresh(sessions);
        return builder(
          _visibleScheduleItems(sessions, DateTime.now()),
          Hive.box<Map>('registered_classes').isNotEmpty,
        );
      },
    );
  }

  void _scheduleTemporaryChangeRefresh(List<ScheduleSession> sessions) {
    _temporaryChangeTimer?.cancel();
    final expiries = sessions
        .map((item) => item.temporaryUntil)
        .whereType<DateTime>()
        .where((item) => item.isAfter(DateTime.now()))
        .toList();
    if (expiries.isEmpty) return;
    expiries.sort();
    _temporaryChangeTimer = Timer(
      expiries.first.difference(DateTime.now()) +
          const Duration(milliseconds: 50),
      () {
        if (mounted) setState(() {});
      },
    );
  }

  @override
  void dispose() {
    _temporaryChangeTimer?.cancel();
    super.dispose();
  }

  Widget _todayScheduleCard() => _withScheduleData(
    (items, hasRegisteredClasses) => UpNextScheduleCard(
      items: items,
      hasRegisteredClasses: hasRegisteredClasses,
    ),
  );

  CampusUpdateEntity _toCampusUpdate(Announcement item) {
    final words = item.title
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final badge = words.isEmpty
        ? 'UP'
        : words.length == 1
        ? words.first.substring(0, words.first.length >= 2 ? 2 : 1).toUpperCase()
        : '${words[0][0]}${words[1][0]}'.toUpperCase();

    return CampusUpdateEntity(
      id: item.id,
      badgeText: badge,
      title: item.title.isEmpty ? 'Campus Update' : item.title,
      body: item.body,
      timestamp: item.timestamp > 0
          ? DateTime.fromMillisecondsSinceEpoch(item.timestamp)
          : DateTime.now(),
      timeLabel: item.formattedDate(),
      department: 'Campus Feed',
      isUnread: true,
    );
  }

  void _showAnnouncementDetails(CampusUpdateEntity update) {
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
    final now = DateTime.now();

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

              return StreamBuilder<List<Announcement>>(
                stream: _announcementsStream,
                builder: (context, announcementSnapshot) {
                  final liveAnnouncements = announcementSnapshot.data ?? [];
                  final latestUpdates = liveAnnouncements.isNotEmpty
                      ? liveAnnouncements
                            .take(3)
                            .map(_toCampusUpdate)
                            .toList()
                      : data.latestUpdates;
                  final updatesCount = liveAnnouncements.isNotEmpty
                      ? liveAnnouncements.length
                      : data.newUpdatesCount;

                  return RefreshIndicator(
                    color: context.primaryAccent,
                    onRefresh: () => context.read<HomeCubit>().loadHomeData(
                      showLoading: false,
                    ),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(top: 14, bottom: 24),
                      child: ResponsiveContainer(
                        child: AppFadeSlideIn(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppTopBar(
                            title: _greetingForNow(now),
                            subtitle: _formattedToday(now),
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
                          _withScheduleData((items, hasRegisteredClasses) {
                            final classCount = items
                                .where((item) => item.deadline == null)
                                .length;
                            final deadlineCount = items.length - classCount;
                            return HeroBannerCard(
                              termWeekLabel: data.termWeekLabel,
                              title: data.heroTitle,
                              subtitle: hasRegisteredClasses
                                  ? '$classCount classes today · $deadlineCount assignment/project deadlines'
                                  : 'Register classes to see your schedule.',
                              onViewDayTap: () =>
                                  widget.onNavigateSection?.call('Schedule'),
                            );
                          }),
                          const SizedBox(height: 24),
                          const AppSectionHeader(title: 'Quick access'),
                          const SizedBox(height: 12),
                          _withScheduleData((items, hasRegisteredClasses) {
                            final classCount = items
                                .where((item) => item.deadline == null)
                                .length;
                            return QuickAccessGrid(
                              classesTodayCount: classCount,
                              scheduleSubtitle: hasRegisteredClasses
                                  ? '$classCount classes today'
                                  : 'Register classes to see your schedule',
                              newUpdatesCount: updatesCount,
                              weather: data.weather,
                              onScheduleTap: () =>
                                  widget.onNavigateSection?.call('Schedule'),
                              onAnnouncementsTap: () => widget.onNavigateSection
                                  ?.call('Announcements'),
                              onCampusTap: () =>
                                  widget.onNavigateSection?.call('Campus Info'),
                              onProfileTap: widget.onOpenProfile,
                            );
                          }),
                          const SizedBox(height: 24),
                          AppSectionHeader(
                            eyebrow: 'Today · Offline ready',
                            title: 'Upcoming schedule',
                            actionLabel: 'Full schedule',
                            onActionTap: () =>
                                widget.onNavigateSection?.call('Schedule'),
                          ),
                          const SizedBox(height: 12),
                          _todayScheduleCard(),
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
                              onTap: () => widget.onNavigateSection?.call(
                                'Announcements',
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...latestUpdates.map(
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
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
