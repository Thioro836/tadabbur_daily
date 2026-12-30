import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class StorageService {
  static const String _boxName = 'journal_entries';

  // Mettre en cache la boîte pour éviter de l'ouvrir plusieurs fois
  static Box? _box;

  // Ouvrir la boîte (avec cache)
  Future<Box> _getBox() async {
    if (_box != null && _box!.isOpen) {
      return _box!;
    }
    _box = await Hive.openBox(_boxName);
    return _box!;
  }

  // Sauvegarder une entrée
  // Clé = date + numéro du verset (ex: "2026-03-24_1234")
  // Permet plusieurs méditations par jour
  Future<void> saveEntry({
    required String date,
    required String reflection,
    required String identification,
    required String invocation,
    required int globalVerseNumber,
    String? key,
    String? arabicText,
    String? translation,
    String? surahNameArabic,
    String? surahNameEnglish,
    int? surahNumber,
    int? verseNumber,
  }) async {
    final box = await _getBox();
    final entryKey = key ?? '${date}_$globalVerseNumber';
    await box.put(entryKey, {
      'date': date,
      'reflection': reflection,
      'identification': identification,
      'invocation': invocation,
      'globalVerseNumber': globalVerseNumber,
      'arabicText': arabicText ?? '',
      'translation': translation ?? '',
      'surahNameArabic': surahNameArabic ?? '',
      'surahNameEnglish': surahNameEnglish ?? '',
      'surahNumber': surahNumber ?? 0,
      'verseNumber': verseNumber ?? 0,
    });
  }

  // Récupérer une entrée par date
  Future<Map<String, dynamic>?> getEntry(String date) async {
    final box = await _getBox();
    return box.get(date);
  }

  // Récupérer toutes les entrées (exclure favoris et langue)
  Future<List<Map<String, dynamic>>> getAllEntries() async {
    final box = await _getBox();
    return box.keys
        .where(
          (key) =>
              !key.toString().startsWith('fav_') &&
              key != 'selected_language' &&
              key != 'notifications_enabled' &&
              key != 'dark_mode_enabled' &&
              key != 'daily_verse',
        )
        .map((key) => Map<String, dynamic>.from(box.get(key)))
        .toList();
  }

  int calculateStreak(List<Map<String, dynamic>> entries) {
    int streak = 0;
    DateTime currentDate = DateTime.now();

    var mySet = entries.map((e) => e['date']).toSet();
    while (mySet.contains(currentDate.toIso8601String().split('T')[0])) {
      streak++;
      currentDate = currentDate.subtract(Duration(days: 1));
    }

    return streak;
  }

  // Sauvegarder la langue choisie
  Future<void> saveLanguage(String language) async {
    final box = await _getBox();
    await box.put('selected_language', language);
  }

  // Récupérer la langue choisie
  Future<String> getLanguage() async {
    final box = await _getBox();
    return box.get('selected_language', defaultValue: 'fr');
  }

  // Sauvegarder un favori
  Future<void> saveFavorite(Map<String, dynamic> verse) async {
    // 1. Ouvrir la boîte
    final box = await _getBox();
    // 2. Générer une clé unique pour ce verset (ex: "fav_1234" où 1234 est le globalVerseNumber)
    final key = 'fav_${verse['globalVerseNumber']}';
    // 3. box.put(clé, verse)
    await box.put(key, verse);
  }

  // Récupérer tous les favoris
  Future<List<Map<String, dynamic>>> getAllFavorites() async {
    // 1. Ouvrir la boîte
    final box = await _getBox();
    // 2. Filtrer les valeurs dont la clé commence par 'fav_'
    return box.keys
        .where((key) => key.toString().startsWith('fav_'))
        .map((key) => Map<String, dynamic>.from(box.get(key)))
        .toList();
  }

  //sauvegarder les notifications
  Future<void> saveNotification(bool enabled) async {
    final box = await _getBox();
    await box.put('notifications_enabled', enabled);
  }

  Future<bool> getNotificationStatus() async {
    final box = await _getBox();
    return box.get('notifications_enabled', defaultValue: true);
  }

  Future<void> saveDarkMode(bool enabled) async {
    final box = await _getBox();
    await box.put('dark_mode_enabled', enabled);
  }

  Future<bool> getDarkMode() async {
    final box = await _getBox();
    return box.get('dark_mode_enabled', defaultValue: false);
  }

  // Sauvegarder le verset du jour
  Future<void> saveDailyVerse(Map<String, dynamic> verseData) async {
    final box = await _getBox();
    final today = DateTime.now().toIso8601String().split('T')[0];
    await box.put('daily_verse', {'date': today, ...verseData});
  }

  // Récupérer le verset du jour (null si pas de verset aujourd'hui)
  Future<Map<String, dynamic>?> getDailyVerse() async {
    final box = await _getBox();
    final data = box.get('daily_verse');
    if (data == null) return null;
    final saved = Map<String, dynamic>.from(data);
    final today = DateTime.now().toIso8601String().split('T')[0];
    if (saved['date'] == today) {
      return saved;
    }
    return null; // Verset périmé, il faut en charger un nouveau
  }

  // Récupérer le verset du jour sans tenir compte de la langue (pour préserver lors du changement de langue)
  Future<Map<String, dynamic>?> getDailyVerseAnyLanguage() async {
    final box = await _getBox();
    final data = box.get('daily_verse');
    if (data == null) return null;
    return Map<String, dynamic>.from(data);
  }

  // Exporter les données en JSON (backup)
  Future<String> exportData() async {
    final box = await _getBox();
    final entries = <dynamic>[];
    final favorites = <dynamic>[];

    // Récupérer toutes les entrées
    for (var key in box.keys) {
      if (key.toString().startsWith('fav_')) {
        favorites.add(box.get(key));
      } else if (!key.toString().startsWith('selected_') &&
          key != 'notifications_enabled' &&
          key != 'daily_verse' &&
          key != 'dark_mode_enabled') {
        entries.add(box.get(key));
      }
    }

    final data = {
      'entries': entries,
      'favorites': favorites,
      'exported_at': DateTime.now().toIso8601String(),
    };

    return jsonEncode(data);
  }

  // Nettoyer les données plus anciennes que X jours (par défaut 90 jours)
  // Supprime les méditations plus anciennes que X jours
  Future<int> deleteEntriesOlderThan({int days = 90}) async {
    final box = await _getBox();
    final cutoffDate = DateTime.now().subtract(Duration(days: days));

    final keysToDelete = box.keys.where((key) {
      // Ni les favoris, ni le verset du jour
      if (key.toString().startsWith('fav_') || key == 'daily_verse') {
        return false;
      }
      final value = box.get(key);
      if (value is! Map) return false; // réglages

      final date = DateTime.tryParse('${value['date']}');
      return date != null && date.isBefore(cutoffDate);
    }).toList();

    await box.deleteAll(keysToDelete);
    return keysToDelete.length;
  }

  // Supprimer toutes les données
 Future<void> deleteAllData() async {
  final box = await _getBox();
  const settings = {
    'selected_language',
    'notifications_enabled',
    'dark_mode_enabled',
  };
  await box.deleteAll(
      box.keys.where((key) => !settings.contains(key)).toList());
}

  // Obtenir des statistiques sur les données stockées
  Future<Map<String, dynamic>> getStorageStats() async {
    final box = await _getBox();
    int entriesCount = 0;
    int favoritesCount = 0;
    DateTime? oldestEntry;
    DateTime? newestEntry;

    for (var key in box.keys) {
      if (key.toString().startsWith('fav_')) {
        favoritesCount++;
      } else if (!key.toString().startsWith('selected_') &&
          key != 'notifications_enabled' &&
          key != 'daily_verse' &&
          key != 'dark_mode_enabled') {
        entriesCount++;
        try {
          final entryDate = DateTime.parse(key.toString().split('_').first);
          oldestEntry ??= entryDate;
          if (entryDate.isBefore(oldestEntry)) {
            oldestEntry = entryDate;
          }
          newestEntry ??= entryDate;
          if (entryDate.isAfter(newestEntry)) {
            newestEntry = entryDate;
          }
        } catch (e) {
          // Ignorer
        }
      }
    }

    return {
      'total_entries': entriesCount,
      'total_favorites': favoritesCount,
      'oldest_entry': oldestEntry?.toIso8601String(),
      'newest_entry': newestEntry?.toIso8601String(),
    };
  }

  // Regrouper les entrées par mois (ex: "2026-04" => [...])
  Map<String, List<Map<String, dynamic>>> groupEntriesByMonth(
    List<Map<String, dynamic>> entries,
  ) {
    final Map<String, List<Map<String, dynamic>>> grouped = {};

    for (var entry in entries) {
      final date = entry['date'] as String?;
      if (date != null && date.length >= 7) {
        final monthKey = date.substring(0, 7); // "2026-04"
        grouped.putIfAbsent(monthKey, () => []);
        grouped[monthKey]!.add(entry);
      }
    }

    // Trier les mois du plus récent au plus ancien
    final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return Map.fromEntries(
      sortedKeys.map((key) => MapEntry(key, grouped[key]!)),
    );
  }

  // Supprimer un favori
  Future<void> deleteFavorite(int globalVerseNumber) async {
    final box = await _getBox();
    await box.delete('fav_$globalVerseNumber');
  }

  static const String _settingsBoxName = 'settings';
  static Box? _settingsBox;

  Future<Box> _getSettingsBox() async {
    if (_settingsBox != null && _settingsBox!.isOpen) {
      return _settingsBox!;
    }
    _settingsBox = await Hive.openBox(_settingsBoxName);
    return _settingsBox!;
  }

  // Sauvegarder l'heure de notification
  Future<void> saveNotificationTime(TimeOfDay time) async {
    final box = await _getSettingsBox();
    await box.put('notification_hour', time.hour);
    await box.put('notification_minute', time.minute);
  }

  // Récupérer l'heure de notification (8h00 par défaut)
  Future<TimeOfDay> getNotificationTime() async {
    final box = await _getSettingsBox();
    final hour = box.get('notification_hour', defaultValue: 8);
    final minute = box.get('notification_minute', defaultValue: 0);
    return TimeOfDay(hour: hour, minute: minute);
  }
}
