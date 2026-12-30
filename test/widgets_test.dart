import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tadabbur_daily/widgets/french_tafsir_section.dart';
import 'package:tadabbur_daily/widgets/translation_text.dart';

Widget host(Widget child) =>
    MaterialApp(home: Scaffold(body: SingleChildScrollView(child: child)));

void main() {
  testWidgets('TranslationText réduit les appels de note sans rien retirer',
      (tester) async {
    const text = 'enable me[1482] to [period] be';
    await tester.pumpWidget(
        host(const TranslationText(text, style: TextStyle(fontSize: 20))));

    final span = tester.widget<Text>(find.byType(Text)).textSpan! as TextSpan;
    expect(span.toPlainText(), text);

    final small =
        span.children!.cast<TextSpan>().where((s) => s.style != null).toList();
    expect(small.map((s) => s.text), ['[1482]']);
    expect(small.single.style!.fontSize, 13);
  });

  testWidgets('Le tafsir français se déplie et se replie', (tester) async {
    await tester.runAsync(() async {
      await tester
          .pumpWidget(host(const FrenchTafsirSection(sura: 1, aya: 1)));
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    await tester.pumpAndSettle();

    expect(find.text('Tafsir Al-Mukhtasar'), findsOneWidget);
    await tester.ensureVisible(find.text('Plus'));
    await tester.tap(find.text('Plus'));
    await tester.pumpAndSettle();
    expect(find.text('Moins'), findsOneWidget);
  });
}
