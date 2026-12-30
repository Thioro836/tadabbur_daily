import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:tadabbur_daily/services/storage_service.dart';

String day(int daysAgo) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - daysAgo)
      .toIso8601String()
      .split('T')[0];
}

void main() {
  late Directory dir;
  final storage = StorageService();

  // Une base vide et temporaire pour chaque test.
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('hive_test');
    Hive.init(dir.path);
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Future<void> addEntry(int daysAgo, {int verse = 1}) => storage.saveEntry(
        date: day(daysAgo),
        reflection: 'r',
        identification: 'i',
        invocation: 'd',
        globalVerseNumber: verse,
      );

  Map<String, dynamic> favorite(int verse) =>
      {'globalVerseNumber': verse, 'translation': 't'};

  test('une méditation enregistrée se relit', () async {
    await addEntry(0, verse: 262);
    final entries = await storage.getAllEntries();
    expect(entries, hasLength(1));
    expect(entries.single['globalVerseNumber'], 262);
    expect(entries.single['reflection'], 'r');
  });

  test('ajouter puis retirer un favori', () async {
    await storage.saveFavorite(favorite(1));
    await storage.saveFavorite(favorite(262));
    await storage.deleteFavorite(1);

    final favorites = await storage.getAllFavorites();
    expect(favorites.map((f) => f['globalVerseNumber']), [262]);
  });

  test('le nettoyage garde les récentes et les favoris', () async {
    await addEntry(0);
    await addEntry(120, verse: 2);
    await storage.saveFavorite(favorite(2));

    expect(await storage.deleteEntriesOlderThan(days: 90), 1);
    expect(await storage.getAllEntries(), hasLength(1));
    expect(await storage.getAllFavorites(), hasLength(1));
  });

  test('tout supprimer vide les méditations et les favoris', () async {
    await addEntry(0);
    await storage.saveFavorite(favorite(1));
    await storage.deleteAllData();

    expect(await storage.getAllEntries(), isEmpty);
    expect(await storage.getAllFavorites(), isEmpty);
  });

  test('le mode sombre est mémorisé', () async {
    await storage.saveDarkMode(true);
    expect(await storage.getDarkMode(), isTrue);
  });

  test('la série compte les jours consécutifs', () async {
    for (final d in [0, 1, 2, 5]) {
      await addEntry(d, verse: d + 1);
    }
    expect(storage.calculateStreak(await storage.getAllEntries()), 3);
  });

  test('la série vaut 0 sans méditation', () {
    expect(storage.calculateStreak([]), 0);
  });

  test('groupe par mois, le plus récent en premier', () {
    final result = storage.groupEntriesByMonth([
      {'date': '2026-01-01'},
      {'date': '2026-04-10'},
      {'date': '2026-04-12'},
    ]);
    expect(result.keys.toList(), ['2026-04', '2026-01']);
    expect(result['2026-04'], hasLength(2));
  });
}
