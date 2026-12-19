import 'package:cached_network_image/cached_network_image.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    required this.name,
    this.imageUrl,
    this.size,
    super.key,
  });

  final String name;
  final String? imageUrl;
  final double? size;

  static final RegExp _arabicScriptRegex = RegExp(r'[\u0600-\u06FF]');

  static String extractInitials(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return '';

    final parts = trimmed
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';

    final isArabicScript = _arabicScriptRegex.hasMatch(trimmed);
    if (parts.length == 1) {
      final firstChar = parts.first.characters.first;
      return isArabicScript ? firstChar : firstChar.toUpperCase();
    }

    final first = parts[0].characters.first;
    final second = parts[1].characters.first;
    if (isArabicScript) {
      return '$first $second';
    }
    return '${first.toUpperCase()}${second.toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final diameter = size ?? sizes.avatarMd;
    final initials = extractInitials(name);
    final trimmedUrl = imageUrl?.trim();
    final hasImage = trimmedUrl != null && trimmedUrl.isNotEmpty;

    Widget buildFallback() {
      if (initials.isEmpty) {
        return Icon(
          Icons.person_outline_rounded,
          size: diameter * 0.5,
          color: colors.onPrimaryContainer,
        );
      }
      return Text(
        initials,
        maxLines: 1,
        textAlign: TextAlign.center,
        style: textStyles.titleSmall?.copyWith(
          fontSize: diameter * 0.34,
          color: colors.onPrimaryContainer,
          height: 1.1,
        ),
      );
    }

    return Semantics(
      label: name,
      image: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.primaryContainer,
          shape: BoxShape.circle,
          border: Border.all(
            color: colors.border,
            width: sizes.borderWidth,
          ),
        ),
        child: SizedBox(
          width: diameter,
          height: diameter,
          child: ClipOval(
            child: hasImage
                ? CachedNetworkImage(
                    imageUrl: trimmedUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Align(
                      alignment: AlignmentDirectional.center,
                      child: buildFallback(),
                    ),
                    errorWidget: (context, url, error) => Align(
                      alignment: AlignmentDirectional.center,
                      child: buildFallback(),
                    ),
                  )
                : Align(
                    alignment: AlignmentDirectional.center,
                    child: buildFallback(),
                  ),
          ),
        ),
      ),
    );
  }
}
