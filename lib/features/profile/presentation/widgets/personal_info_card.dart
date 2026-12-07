import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/user_profile_entity.dart';

class PersonalInfoCard extends StatelessWidget {
  final UserProfileEntity profile;
  final VoidCallback? onEditTap;

  const PersonalInfoCard({
    super.key,
    required this.profile,
    this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasPhoto = profile.photoUrl.trim().isNotEmpty;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PERSONAL INFORMATION',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: context.primaryAccent,
            ),
          ),
          const SizedBox(height: 12),
          _InfoRow(
            label: 'Full name',
            value: profile.fullName,
            onTap: onEditTap,
          ),
          Divider(height: 20, color: context.dividerColor),
          _InfoRow(
            label: 'University email',
            value: profile.email,
          ),
          Divider(height: 20, color: context.dividerColor),
          _InfoRow(
            label: 'Profile photo URL',
            value: hasPhoto ? profile.photoUrl : 'Not set (showing initials)',
            valueMaxLines: 1,
            onTap: onEditTap,
          ),
          Divider(height: 20, color: context.dividerColor),
          _InfoRow(
            label: 'Student ID',
            value: profile.studentId,
          ),
          Divider(height: 20, color: context.dividerColor),
          _InfoRow(
            label: 'Faculty',
            value: profile.faculty,
          ),
          Divider(height: 20, color: context.dividerColor),
          _InfoRow(
            label: 'Account status',
            value: profile.statusLabel,
          ),
          Divider(height: 20, color: context.dividerColor),
          _InfoRow(
            label: 'Joined',
            value:
                '${profile.createdAt.year}-${profile.createdAt.month.toString().padLeft(2, '0')}-${profile.createdAt.day.toString().padLeft(2, '0')}',
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final int? valueMaxLines;
  final VoidCallback? onTap;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueMaxLines,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final row = Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  color: context.textMuted,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                maxLines: valueMaxLines,
                overflow:
                    valueMaxLines != null ? TextOverflow.ellipsis : null,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (onTap != null)
          Icon(Icons.chevron_right, size: 18, color: context.textMuted),
      ],
    );

    if (onTap == null) return row;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: row,
      ),
    );
  }
}
