import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

Future<void> main() async {
  final dir = Directory('assets/tafsir/fr')..createSync(recursive: true);
  var total = 0;

  for (var s = 1; s <= 114; s++) {
    final res = await http.get(
      Uri.parse(
        'https://quranenc.com/api/v1/translation/sura/french_mokhtasar/$s',
      ),
    );
    if (res.statusCode != 200)
      throw Exception('Sourate $s : ${res.statusCode}');

    final list = jsonDecode(utf8.decode(res.bodyBytes))['result'] as List;
    final ayas = {
      for (final a in list)
        '${a['aya']}': {'text': a['translation'], 'notes': a['footnotes']},
    };
    total += ayas.length;
    File('${dir.path}/$s.json').writeAsStringSync(jsonEncode(ayas));
  }
  print('$total versets (attendu : 6236)');
}
