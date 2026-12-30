import 'package:flutter_test/flutter_test.dart';
import 'package:tadabbur_daily/services/local_quran.dart';
import 'package:tadabbur_daily/services/tafsir_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalQuran', () {
    test('convertit les numéros globaux en sourate et verset', () async {
      const cases = {1: (1, 1), 7: (1, 7), 8: (2, 1), 262: (2, 255),
        6236: (114, 6)};
      for (final c in cases.entries) {
        final v = await LocalQuran.verse(c.key, 'fr');
        expect((v.surahNumber, v.verseNumber), c.value);
        expect(v.globalVerseNumber, c.key);
      }
    });

    test('change la traduction selon la langue', () async {
      final fr = await LocalQuran.verse(262, 'fr');
      final en = await LocalQuran.verse(262, 'en');
      expect(fr.translation, isNotEmpty);
      expect(en.translation, isNotEmpty);
      expect(fr.translation, isNot(en.translation));
      expect(fr.arabicText, en.arabicText);
    });

    test('construit l\'adresse audio', () async {
      final v = await LocalQuran.verse(262, 'fr');
      expect(v.audioUrl, endsWith('/262.mp3'));
    });
  });

  group('TafsirService', () {
    test('renvoie le tafsir d\'un verset existant', () async {
      final tafsir = await TafsirService().french(2, 255);
      expect(tafsir?.text, isNotEmpty);
    });

    test('renvoie null pour un verset inconnu', () async {
      expect(await TafsirService().french(1, 999), isNull);
    });
  });
}
