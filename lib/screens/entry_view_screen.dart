import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tadabbur_daily/main.dart';
import 'package:tadabbur_daily/models/verse.dart';
import 'package:tadabbur_daily/screens/journal_screen.dart';
import 'package:tadabbur_daily/utils/format.dart';
import 'package:tadabbur_daily/widgets/translation_notes.dart';

/// Lecture seule d'une méditation enregistrée.
class EntryViewScreen extends StatelessWidget {
  const EntryViewScreen({super.key, required this.verse, required this.entry});

  final Verse verse;
  final Map<String, dynamic> entry;

  @override
  Widget build(BuildContext context) {
    final loc = TadabburApp.of(context)?.languageProvider;
    final en = isEnglish(loc);
    final theme = Theme.of(context);
    final date = entry['date'] as String;

    Widget section(IconData icon, String title, String? text) {
      if (text == null || text.trim().isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SelectableText(
              text,
              style: const TextStyle(fontSize: 16, height: 1.6),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(formatDate(date, en)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: en ? 'Edit' : 'Modifier',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => JournalScreen(
                    verse: verse,
                    initialReflection: entry['reflection'],
                    initialIdentification: entry['identification'],
                    initialInvocation: entry['invocation'],
                    existingEntryKey: '${date}_${entry['globalVerseNumber']}',
                    initialDate: date,
                  ),
                ),
              );
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          '${verse.surahNameEnglish} '
                          '(${verse.surahNumber}:${verse.verseNumber})',
                        ),
                        const SizedBox(height: 12),
                        Text(
                          verse.arabicText,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.amiri(fontSize: 26, height: 2),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          verse.translation,
                          style: const TextStyle(fontSize: 16, height: 1.5),
                        ),
                        TranslationNotes(
                          sura: verse.surahNumber,
                          aya: verse.verseNumber,
                          language: en ? 'en' : 'fr',
                        ),
                      ],
                    ),
                  ),
                ),
                section(
                  Icons.lightbulb_outline,
                  loc?.get('whatStruckMe') ?? 'Ce qui m\'a marqué',
                  entry['reflection'],
                ),
                section(
                  Icons.person_outline,
                  loc?.get('howIdentify') ?? 'Comment je m\'y identifie',
                  entry['identification'],
                ),
                section(
                  Icons.favorite_border,
                  loc?.get('myDuaa') ?? 'Mon du\'a',
                  entry['invocation'],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
