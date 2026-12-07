import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/app_animations.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_state_view.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../profile/presentation/cubit/profile_cubit.dart';
import '../../../profile/presentation/cubit/profile_state.dart';
import '../../domain/entities/campus_entity.dart';
import '../cubit/campus_cubit.dart';
import '../cubit/campus_state.dart';

class CampusPage extends StatefulWidget {
  final VoidCallback? onOpenProfile;
  final VoidCallback? onOpenHome;

  const CampusPage({super.key, this.onOpenProfile, this.onOpenHome});

  @override
  State<CampusPage> createState() => _CampusPageState();
}

class _CampusPageState extends State<CampusPage> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<CampusCubit>();
    if (cubit.state is CampusInitial) {
      cubit.loadCampuses();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().isDark;

    return SafeArea(
      child: BlocBuilder<CampusCubit, CampusState>(
        builder: (context, state) {
          if (state is CampusLoading || state is CampusInitial) {
            return const AppLoadingView(
              message: 'Loading campus information...',
            );
          }
          if (state is CampusError) {
            return AppErrorView(
              message: state.message,
              onRetry: () => context.read<CampusCubit>().loadCampuses(),
            );
          }

          final campuses = (state as CampusLoaded).campuses;

          return BlocBuilder<ProfileCubit, ProfileState>(
            builder: (context, profileState) {
              final initials = profileState is ProfileLoaded
                  ? profileState.profile.initials
                  : 'SC';
              final photoUrl = profileState is ProfileLoaded
                  ? profileState.profile.photoUrl
                  : '';

              return RefreshIndicator(
                color: context.primaryAccent,
                onRefresh: () => context.read<CampusCubit>().loadCampuses(
                  showLoading: false,
                ),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 14, bottom: 18),
                        child: ResponsiveContainer(
                          child: AppFadeSlideIn(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppTopBar(
                                  title: 'Campus information',
                                  subtitle: 'Universities in Egypt',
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
                                AppGradientCard(
                                  colors: const [
                                    AppColors.navyStart,
                                    AppColors.navyEnd,
                                  ],
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 46,
                                        height: 46,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.12,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.account_balance_outlined,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Egypt higher education',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 17,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              campuses.isEmpty
                                                  ? 'No campus records found'
                                                  : '${campuses.length} institutions available',
                                              style: TextStyle(
                                                color: Colors.white.withValues(
                                                  alpha: 0.72,
                                                ),
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (campuses.isEmpty)
                      SliverToBoxAdapter(
                        child: ResponsiveContainer(
                          child: AppCard(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.search_off_rounded,
                                  size: 42,
                                  color: context.textMuted,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'No campus information available',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: context.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.only(bottom: 24),
                        sliver: SliverList.separated(
                          itemCount: campuses.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) => ResponsiveContainer(
                            child: RepaintBoundary(
                              child: _CampusCard(campus: campuses[index]),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _CampusCard extends StatelessWidget {
  final CampusEntity campus;

  const _CampusCard({required this.campus});

  @override
  Widget build(BuildContext context) {
    final website = campus.webPages.isNotEmpty ? campus.webPages.first : '';
    final domain = campus.domains.isNotEmpty ? campus.domains.first : '';

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            campus.name,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          _CampusDetail(
            icon: Icons.location_on_outlined,
            text: campus.stateProvince == 'Not specified'
                ? campus.country
                : '${campus.stateProvince}, ${campus.country}',
          ),
          if (domain.isNotEmpty) ...[
            const SizedBox(height: 6),
            _CampusDetail(icon: Icons.language_outlined, text: domain),
          ],
          if (website.isNotEmpty) ...[
            const SizedBox(height: 6),
            _CampusDetail(icon: Icons.public_outlined, text: website),
          ],
        ],
      ),
    );
  }
}

class _CampusDetail extends StatelessWidget {
  final IconData icon;
  final String text;

  const _CampusDetail({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: context.primaryAccent),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 13, color: context.textSecondary),
          ),
        ),
      ],
    );
  }
}
