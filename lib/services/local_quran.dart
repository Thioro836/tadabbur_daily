import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:tadabbur_daily/models/verse.dart';
import 'package:tadabbur_daily/services/quran_service.dart';

/// Lit les versets embarqués dans l'application (sans réseau).
class LocalQuran {
  static Future<dynamic> _load(String name) async =>
      jsonDecode(await rootBundle.loadString('assets/quran/$name.json'));

  static Future<Verse> verse(int globalNumber, String language) async {
    // Numéro global -> sourate et verset.
    var sura = 1;
    var aya = globalNumber;
    while (aya > QuranService.versesPerSurah[sura - 1]) {
      aya -= QuranService.versesPerSurah[sura - 1];
      sura++;
    }

    final names = (await _load('surahs'))[sura - 1];
    final data = (await _load('$sura'))['$aya'];

    return Verse(
      arabicText: data['ar'],
      translation: data[language == 'fr' ? 'fr' : 'en'],
      surahNumber: sura,
      surahNameArabic: names['ar'],
      surahNameEnglish: names['en'],
      verseNumber: aya,
      globalVerseNumber: globalNumber,
      // L'audio reste en ligne.
      audioUrl:
          'https://cdn.islamic.network/quran/audio/128/'
          'ar.alafasy/$globalNumber.mp3',
    );
  }
}
