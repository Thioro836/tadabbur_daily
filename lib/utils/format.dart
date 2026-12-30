/// Vrai quand l'interface est en anglais.
bool isEnglish(dynamic loc) => loc?.get('edit') == 'Edit';

/// « 2026-12-28 » devient « 28 décembre 2026 ».
String formatDate(String iso, bool en) {
  final d = DateTime.tryParse(iso);
  if (d == null) return iso;
  const fr = [
    'janvier',
    'février',
    'mars',
    'avril',
    'mai',
    'juin',
    'juillet',
    'août',
    'septembre',
    'octobre',
    'novembre',
    'décembre',
  ];
  const eng = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${d.day} ${(en ? eng : fr)[d.month - 1]} ${d.year}';
}
