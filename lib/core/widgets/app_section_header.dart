import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Reusable section header with optional eyebrow label and trailing action.
class AppSectionHeader extends StatelessWidget {
  final String? eyebrow;
  final String title;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onActionTap;
  final Widget? trailing;

  const AppSectionHeader({
    super.key,
    this.eyebrow,
    required this.title,
    this.actionLabel,
    this.actionIcon,
    this.onActionTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  eyebrow!.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: context.primaryAccent,
                  ),
                ),
              ),
              if (actionLabel != null && onActionTap != null)
                InkWell(
                  onTap: onActionTap,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          actionLabel!,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: context.primaryAccent,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          actionIcon ?? Icons.arrow_forward,
                          size: 14,
                          color: context.primaryAccent,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ],
    );
  }
}
