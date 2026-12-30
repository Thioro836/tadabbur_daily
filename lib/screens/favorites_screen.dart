// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tadabbur_daily/main.dart';
import 'package:tadabbur_daily/services/storage_service.dart';
import 'package:tadabbur_daily/utils/format.dart';
import 'package:tadabbur_daily/widgets/translation_notes.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  _FavoriteScreenState createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  final StorageService _storage = StorageService();
  List<Map<String, dynamic>>? _favorites;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = List<Map<String, dynamic>>.of(
      await _storage.getAllFavorites(),
    );
    list.sort(
      (a, b) => (a['globalVerseNumber'] as int).compareTo(
        b['globalVerseNumber'] as int,
      ),
    );
    if (mounted) setState(() => _favorites = list);
  }

  Future<void> _remove(Map<String, dynamic> entry, bool en) async {
    final messenger = ScaffoldMessenger.of(context);
    // Retrait immédiat : Dismissible l'exige.
    setState(() => _favorites!.remove(entry));
    await _storage.deleteFavorite(entry['globalVerseNumber']);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(en ? 'Favorite removed' : 'Favori retiré'),
        action: SnackBarAction(
          label: en ? 'Undo' : 'Annuler',
          onPressed: () async {
            await _storage.saveFavorite(entry);
            await _load();
          },
        ),
      ),
    );
  }

  void _open(Map<String, dynamic> e) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${e['surahNameEnglish']} '
              '(${e['surahNumber']}:${e['verseNumber']})',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              '${e['arabicText']}',
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: GoogleFonts.amiri(fontSize: 26, height: 2),
            ),
            const SizedBox(height: 16),
            Text(
              '${e['translation']}',
          
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            TranslationNotes(
              sura: e['surahNumber'],
              aya: e['verseNumber'],
              language: isEnglish(TadabburApp.of(context)?.languageProvider)
                  ? 'en'
                  : 'fr',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = TadabburApp.of(context)?.languageProvider;
    final en = isEnglish(loc);
    final favorites = _favorites;

    // Regroupement par sourate (la liste est déjà triée).
    final groups = <int, List<Map<String, dynamic>>>{};
    for (final f in favorites ?? <Map<String, dynamic>>[]) {
      groups.putIfAbsent(f['surahNumber'] as int, () => []).add(f);
    }

    return Scaffold(
      appBar: AppBar(title: Text(loc?.get('favoritesTitle') ?? 'Mes Favoris')),
      body: favorites == null
          ? const Center(child: CircularProgressIndicator())
          : favorites.isEmpty
          ? Center(
              child: Text(
                loc?.get('noFavorites') ?? 'Aucun favori pour le moment ⭐',
              ),
            )
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                for (final group in groups.entries)
                  Card(
                    key: ValueKey(group.key),
                    clipBehavior: Clip.antiAlias,
                    child: ExpansionTile(
                      shape: const Border(),
                      title: Text(
                        '${group.value.first['surahNameEnglish']}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${group.value.length} '
                        '${loc?.get('verses') ?? 'versets'}',
                      ),
                      children: [
                        for (final e in group.value)
                          Dismissible(
                            key: ValueKey(e['globalVerseNumber']),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                              ),
                            ),
                            onDismissed: (_) => _remove(e, en),
                            child: ListTile(
                              leading: Text('${e['verseNumber']}'),
                              title: Text(
                                '${e['translation']}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap: () => _open(e),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
