import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../schedule/data/models/schedule_models.dart';

class UpNextScheduleCard extends StatelessWidget {
  static const _lectureColor = Color(0xFF0D9488);
  static const _labColor = Color(0xFFF97316);
  static const _deadlineColor = Color(0xFFEF4444);
  static const _periodLabels = [
    '09:00', '10:30', '12:00', '13:30', '15:00', '16:30',
  ];

  final List<ScheduleSession> items;
  final bool hasRegisteredClasses;

  const UpNextScheduleCard({
    super.key,
    required this.items,
    required this.hasRegisteredClasses,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return AppCard(
        padding: const EdgeInsets.all(16),
        child: Text(
          hasRegisteredClasses
              ? 'No lectures or deadlines scheduled for today.'
              : 'Register classes to see your schedule.',
          style: TextStyle(color: context.textMuted),
        ),
      );
    }

    return AppCard(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, _) =>
            Divider(height: 1, color: context.dividerColor),
        itemBuilder: (context, index) {
          final item = items[index];
          final deadline = item.deadline;
          final isDeadline = deadline != null;
          final color = isDeadline
              ? _deadlineColor
              : item.type == 'Lab'
              ? _labColor
              : _lectureColor;
          final startTime = isDeadline
              ? '11:59 PM'
              : _periodLabels[item.period];
          final title = isDeadline
              ? '${item.taskTitle ?? 'Deadline'} · ${item.courseCode}'
              : item.courseName;
          final detail = isDeadline
              ? 'Due ${deadline.year}-${deadline.month.toString().padLeft(2, '0')}-${deadline.day.toString().padLeft(2, '0')}'
              : '${item.day} · ${item.type} · ${item.location}';

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 58,
                  child: Text(
                    startTime,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                ),
                Container(
                  width: 4,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        detail,
                        style: TextStyle(
                          color: context.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
