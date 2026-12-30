import 'package:flutter/material.dart';

/// Traduction dont les appels de note, comme [1482], sont plus petits.
class TranslationText extends StatelessWidget {
  const TranslationText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final spans = <TextSpan>[];
    final small = TextStyle(
      fontSize: (style?.fontSize ?? 16) * 0.65,
      color: Theme.of(context).colorScheme.primary,
    );

    text.splitMapJoin(
      RegExp(r'\[\d+\]'),
      onMatch: (m) {
        spans.add(TextSpan(text: m[0], style: small));
        return '';
      },
      onNonMatch: (s) {
        spans.add(TextSpan(text: s));
        return '';
      },
    );

    return Text.rich(
      TextSpan(children: spans),
      textAlign: TextAlign.center,
      style: style,
    );
  }
}