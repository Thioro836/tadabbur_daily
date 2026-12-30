import 'package:flutter_test/flutter_test.dart';
import 'package:tadabbur_daily/services/quran_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final service = QuranService();

  test('il y a 114 sourates et 6236 versets', () {
    expect(QuranService.versesPerSurah, hasLength(114));
    expect(QuranService.surahNamesArabic, hasLength(114));
    expect(QuranService.versesPerSurah.reduce((a, b) => a + b), 6236);
  });

  test('fetchVerseFromSurah reste dans la sourate demandée', () async {
    for (final sura in [1, 2, 114]) {
      final v = await service.fetchVerseFromSurah(surahNumber: sura);
      expect(v.surahNumber, sura);
      expect(v.verseNumber,
          inInclusiveRange(1, QuranService.versesPerSurah[sura - 1]));
    }
  });

  test('fetchRandomVerse renvoie un verset complet', () async {
    final v = await service.fetchRandomVerse(language: 'en');
    expect(v.globalVerseNumber, inInclusiveRange(1, 6236));
    expect(v.arabicText, isNotEmpty);
    expect(v.translation, isNotEmpty);
  });

  test('changer de langue garde le même verset', () async {
    final fr = await service.fetchSpecificVerse(262);
    final en = await service.fetchSpecificVerse(262, language: 'en');
    expect(en.verseNumber, fr.verseNumber);
    expect(en.translation, isNot(fr.translation));
  });
}
