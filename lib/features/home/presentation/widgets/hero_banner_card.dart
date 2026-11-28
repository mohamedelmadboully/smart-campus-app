import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';

class HeroBannerCard extends StatelessWidget {
  final String termWeekLabel;
  final String title;
  final String subtitle;
  final VoidCallback? onViewDayTap;

  const HeroBannerCard({
    super.key,
    required this.termWeekLabel,
    required this.title,
    required this.subtitle,
    this.onViewDayTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppGradientCard(
      colors: const [AppColors.navyStart, AppColors.navyEnd],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome,
                size: 13,
                color: AppColors.primaryLight,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  termWeekLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: AppColors.primaryLight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFFCBD5E1),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: onViewDayTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: const Color(0x14FFFFFF),
              side: const BorderSide(color: Color(0x4DFFFFFF)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'View my day',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
