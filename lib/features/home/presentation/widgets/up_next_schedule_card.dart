import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/home_item_entity.dart';

class UpNextScheduleCard extends StatelessWidget {
  final List<ClassSessionEntity> classes;
  final ValueChanged<ClassSessionEntity>? onClassTap;

  const UpNextScheduleCard({
    super.key,
    required this.classes,
    this.onClassTap,
  });

  @override
  Widget build(BuildContext context) {
    if (classes.isEmpty) {
      return AppCard(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(Icons.event_available_outlined, color: context.primaryAccent),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'No classes scheduled for today.',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: context.textSecondary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return AppCard(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: classes.length,
        separatorBuilder: (_, _) =>
            Divider(height: 1, color: context.dividerColor),
        itemBuilder: (context, index) {
          final item = classes[index];
          return InkWell(
            onTap: () => onClassTap?.call(item),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 48),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.startTime,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.endTime,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: context.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 3.5,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Color(item.accentColorHex),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${item.courseCode} · ${item.location}',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: context.textMuted,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
