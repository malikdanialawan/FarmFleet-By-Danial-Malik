import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Renders a headline with one marked word/phrase highlighted in Harvest Ochre.
///
/// Supports either explicit [highlightedText] or inline `*marked*` delimiters in [text].
/// If neither is present, falls back to highlighting the last word when there are 2+ words.
class HighlightedHeadline extends StatelessWidget {
  const HighlightedHeadline({
    required this.text,
    this.highlightedText,
    this.style,
    this.highlightColor,
    this.textAlign = TextAlign.start,
    this.maxLines,
    super.key,
  });

  final String text;
  final String? highlightedText;
  final TextStyle? style;
  final Color? highlightColor;
  final TextAlign textAlign;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final baseStyle = style ??
        context.textStyles.displayMedium?.copyWith(
          color: colors.heroText,
          fontWeight: FontWeight.w800,
        ) ??
        TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.w800,
          color: colors.heroText,
        );
    final accentColor = highlightColor ?? colors.accent;
    final accentStyle = baseStyle.copyWith(color: accentColor);

    final spans = _buildSpans(baseStyle, accentStyle);
    return Text.rich(
      TextSpan(children: spans),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : TextOverflow.clip,
    );
  }

  List<InlineSpan> _buildSpans(TextStyle baseStyle, TextStyle accentStyle) {
    final markerMatch = RegExp(r'\*([^*]+)\*').firstMatch(text);
    if (markerMatch != null) {
      final before = text.substring(0, markerMatch.start);
      final marked = markerMatch.group(1)!;
      final after = text.substring(markerMatch.end);
      return <InlineSpan>[
        if (before.isNotEmpty) TextSpan(text: before, style: baseStyle),
        TextSpan(text: marked, style: accentStyle),
        if (after.isNotEmpty) TextSpan(text: after, style: baseStyle),
      ];
    }

    final target = highlightedText?.trim();
    if (target != null && target.isNotEmpty) {
      final idx = text.toLowerCase().indexOf(target.toLowerCase());
      if (idx >= 0) {
        final before = text.substring(0, idx);
        final match = text.substring(idx, idx + target.length);
        final after = text.substring(idx + target.length);
        return <InlineSpan>[
          if (before.isNotEmpty) TextSpan(text: before, style: baseStyle),
          TextSpan(text: match, style: accentStyle),
          if (after.isNotEmpty) TextSpan(text: after, style: baseStyle),
        ];
      }
    }

    final trimmed = text.trim();
    final lastSpace = trimmed.lastIndexOf(' ');
    if (lastSpace <= 0) {
      return <InlineSpan>[TextSpan(text: text, style: baseStyle)];
    }
    return <InlineSpan>[
      TextSpan(text: '${trimmed.substring(0, lastSpace)} ', style: baseStyle),
      TextSpan(text: trimmed.substring(lastSpace + 1), style: accentStyle),
    ];
  }
}
