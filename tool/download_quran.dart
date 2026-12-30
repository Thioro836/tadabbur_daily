import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

Future<dynamic> getJson(String url) async {
  final res = await http.get(Uri.parse(url));
  if (res.statusCode != 200) throw Exception('$url : ${res.statusCode}');
  return jsonDecode(utf8.decode(res.bodyBytes));
}

Future<void> main() async {
  final dir = Directory('assets/quran')..createSync(recursive: true);

  // Noms des sourates.
 final list = jsonDecode(
    File('tool/surahs_api.json').readAsStringSync())['data'];
  File('${dir.path}/surahs.json').writeAsStringSync(
    jsonEncode([
      for (final s in list) {'ar': s['name'], 'en': s['englishName']},
    ]),
  );

  const editions = {'fr': 'french_hameedullah', 'en': 'english_saheeh'};
  var total = 0;

  for (var s = 1; s <= 114; s++) {
    final verses = <String, Map<String, dynamic>>{};
    for (final lang in editions.entries) {
      final data = await getJson(
        'https://quranenc.com/api/v1/translation/'
        'sura/${lang.value}/$s',
      );
      for (final a in data['result']) {
        final v = verses.putIfAbsent('${a['aya']}', () => {});
        v['ar'] = a['arabic_text'] as String;
        v[lang.key] = a['translation'] as String;
        v['notes_${lang.key}'] = a['footnotes'];
      }
    }
    total += verses.length;
    File('${dir.path}/$s.json').writeAsStringSync(jsonEncode(verses));
    stdout.writeln('Sourate $s / 114');
  }
  stdout.writeln('$total versets (attendu : 6236)');
}
