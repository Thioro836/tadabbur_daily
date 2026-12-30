import 'package:flutter_test/flutter_test.dart';
import 'package:tadabbur_daily/utils/format.dart';

class FakeLoc {
  FakeLoc(this.edit);
  final String edit;
  String get(String key) => edit;
}

void main() {
  test('isEnglish détecte la langue', () {
    expect(isEnglish(FakeLoc('Edit')), isTrue);
    expect(isEnglish(FakeLoc('Modifier')), isFalse);
    expect(isEnglish(null), isFalse);
  });

  test('formatDate formate en français et en anglais', () {
    expect(formatDate('2026-12-28', false), '28 décembre 2026');
    expect(formatDate('2026-01-05', true), '5 January 2026');
  });

  test('formatDate laisse une date illisible telle quelle', () {
    expect(formatDate('inconnue', false), 'inconnue');
  });
}
