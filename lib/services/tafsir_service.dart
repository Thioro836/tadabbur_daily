import 'dart:convert';
import 'package:flutter/services.dart';

class TafsirService {
  Future<({String text, String? notes})?> french(int sura, int aya) async {
    final raw = await rootBundle.loadString('assets/tafsir/fr/$sura.json');
    final entry = jsonDecode(raw)['$aya'];
    if (entry == null) return null;
    return (text: entry['text'] as String, notes: entry['notes'] as String?);
  }
}
