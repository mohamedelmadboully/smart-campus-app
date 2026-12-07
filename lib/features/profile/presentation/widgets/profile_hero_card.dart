import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../domain/entities/user_profile_entity.dart';

class ProfileHeroCard extends StatelessWidget {
  final UserProfileEntity profile;
  final VoidCallback? onEditTap;

  const ProfileHeroCard({
    super.key,
    required this.profile,
    this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppGradientCard(
      colors: const [AppColors.navyStart, AppColors.navyEnd],
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          UserAvatar(
            photoUrl: profile.photoUrl,
            initials: profile.initials,
            size: 62,
            fontSize: 18,
            onTap: onEditTap,
            semanticLabel: 'Edit profile photo',
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.fullName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  profile.email,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFFCBD5E1),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTintLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    profile.statusLabel,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (onEditTap != null) ...[
            const SizedBox(width: 8),
            Tooltip(
              message: 'Edit profile',
              child: Material(
                color: const Color(0x1FFFFFFF),
                shape: const CircleBorder(
                  side: BorderSide(color: Color(0x4DFFFFFF)),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onEditTap,
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 38,
                    height: 38,
                    child: Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
