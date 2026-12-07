import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Displays a circular profile photo from [photoUrl] using [Image.network],
/// gracefully falling back to [initials] when [photoUrl] is empty or fails to load.
class UserAvatar extends StatelessWidget {
  final String? photoUrl;
  final String initials;
  final double size;
  final double fontSize;
  final VoidCallback? onTap;
  final String? semanticLabel;

  const UserAvatar({
    super.key,
    this.photoUrl,
    required this.initials,
    this.size = 38,
    this.fontSize = 13,
    this.onTap,
    this.semanticLabel,
  });

  bool get _hasValidUrl {
    final trimmed = photoUrl?.trim() ?? '';
    return trimmed.isNotEmpty &&
        (trimmed.startsWith('http://') || trimmed.startsWith('https://'));
  }

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.primaryTint,
        shape: BoxShape.circle,
      ),
      clipBehavior: Clip.antiAlias,
      child: _hasValidUrl
          ? Image.network(
              photoUrl!.trim(),
              fit: BoxFit.cover,
              width: size,
              height: size,
              cacheWidth: (size * 2).round(),
              cacheHeight: (size * 2).round(),
              filterQuality: FilterQuality.medium,
              errorBuilder: (_, _, _) => _InitialsFallback(
                initials: initials,
                fontSize: fontSize,
              ),
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return _InitialsFallback(
                  initials: initials,
                  fontSize: fontSize,
                );
              },
            )
          : _InitialsFallback(initials: initials, fontSize: fontSize),
    );

    final wrapped = onTap != null
        ? InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: avatar,
          )
        : avatar;

    return Semantics(
      label: semanticLabel ?? 'User avatar $initials',
      button: onTap != null,
      child: wrapped,
    );
  }
}

class _InitialsFallback extends StatelessWidget {
  final String initials;
  final double fontSize;

  const _InitialsFallback({
    required this.initials,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        initials.isEmpty ? '?' : initials.toUpperCase(),
        maxLines: 1,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          color: context.primaryAccent,
        ),
      ),
    );
  }
}
