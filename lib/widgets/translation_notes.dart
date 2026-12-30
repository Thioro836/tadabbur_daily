import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Notes de la traduction d'un verset. N'affiche rien s'il n'y en a pas.
class TranslationNotes extends StatelessWidget {
  const TranslationNotes({
    super.key,
    required this.sura,
    required this.aya,
    required this.language,
  });

  final int sura;
  final int aya;
  final String language;

  Future<String?> _load() async {
    final raw = await rootBundle.loadString('assets/quran/$sura.json');
    final lang = language == 'fr' ? 'fr' : 'en';
    return jsonDecode(raw)['$aya']['notes_$lang'] as String?;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _load(),
      builder: (context, snapshot) {
        final notes = snapshot.data;
        if (notes == null || notes.trim().isEmpty) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(notes, style: Theme.of(context).textTheme.bodySmall),
        );
      },
    );
  }
}
