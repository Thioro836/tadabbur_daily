import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:tadabbur_daily/models/verse.dart';
import 'package:tadabbur_daily/services/storage_service.dart';
import 'package:tadabbur_daily/screens/journal_screen.dart';
import 'package:tadabbur_daily/main.dart';
import 'package:tadabbur_daily/screens/entry_view_screen.dart';
import 'package:tadabbur_daily/utils/format.dart';
import 'package:tadabbur_daily/widgets/translation_notes.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final StorageService _storageService = StorageService();
  late Future<List<Map<String, dynamic>>> _entries;

  @override
  void initState() {
    super.initState();
    _entries = _storageService.getAllEntries();
  }

  // Graphique des 7 derniers jours
  Widget _buildWeeklyChart(
    List<Map<String, dynamic>> historique,
    var localizations,
  ) {
    final now = DateTime.now();
    final days = isEnglish(localizations)
        ? ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
        : ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];

    // Compter les méditations par jour sur les 7 derniers jours
    final List<double> values = List.generate(7, (i) {
      final date = now.subtract(Duration(days: 6 - i));
      final dateStr = date.toIso8601String().split('T')[0];
      return historique.where((e) => e['date'] == dateStr).length.toDouble();
    });

    final List<String> labels = List.generate(7, (i) {
      final date = now.subtract(Duration(days: 6 - i));
      return days[date.weekday - 1];
    });

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              localizations?.get('last7Days') ?? '📈 7 derniers jours',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            SizedBox(
              height: 150,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: values
                      .reduce((a, b) => a > b ? a : b)
                      .clamp(1, 10)
                      .toDouble(),
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            labels[value.toInt()],
                            style: TextStyle(fontSize: 11),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(show: false),
                  barGroups: List.generate(7, (i) {
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: values[i],
                          color: values[i] > 0
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey[300],
                          width: 20,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Noms des mois en français/anglais pour l'affichage groupé par mois
  String _monthName(String monthKey, bool en) {
  final parts = monthKey.split('-');
  const fr = ['Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'];
  const eng = ['January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'];
  return '${(en ? eng : fr)[int.parse(parts[1]) - 1]} ${parts[0]}';
}

  @override
  Widget build(BuildContext context) {
    final appState = TadabburApp.of(context);
    final localizations = appState?.languageProvider;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations?.get('dashboardTitle') ?? 'Mon Parcours'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _entries,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return CircularProgressIndicator();
                  }
                  if (snapshot.hasError) {
                    return Text(localizations?.get('error') ?? 'Erreur !');
                  }
                  final historique = snapshot.data!;
                  if (historique.isEmpty) {
                    return Center(
                      child: Text(
                        localizations?.get('noMeditationYet') ??
                            'Aucune méditation pour le moment.\nCommencez par méditer un verset ! 🌙',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16),
                      ),
                    );
                  }

                  // Grouper par mois
                  final grouped = _storageService.groupEntriesByMonth(
                    historique,
                  );

                  return Column(
                    children: [
                      // Stats
                      Text(
                        isEnglish(localizations)
                            ? '🔥 Streak: ${_storageService.calculateStreak(historique)} day(s)'
                            : '🔥 Série : ${_storageService.calculateStreak(historique)} jour(s)',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        isEnglish(localizations)
                            ? '📖 Total meditations : ${historique.length}'
                            : '📖 Total méditations : ${historique.length}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 20),

                      // Graphique des 7 derniers jours
                      _buildWeeklyChart(historique, localizations),
                      SizedBox(height: 20),

                      // Historique groupé par mois
                      Text(
                        isEnglish(localizations)
                            ? '📅 History'
                            : '📅 Historique',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 10),
                      ...grouped.entries.map((monthGroup) {
                       final monthLabel = _monthName(monthGroup.key, isEnglish(localizations));
                        final monthEntries = monthGroup.value;
                        return Card(
                          margin: EdgeInsets.only(bottom: 8),
                          child: ExpansionTile(
                            title: Text(
                              '$monthLabel (${monthEntries.length})',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            initiallyExpanded:
                                monthGroup.key == grouped.keys.first,
                            children: monthEntries.map((entry) {
                              return ListTile(
                                title: Text(
                                  formatDate(
                                    entry['date'],
                                    isEnglish(localizations),
                                  ),
                                ),
                                subtitle: Text(
                                  entry['reflection'],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: Wrap(
                                  spacing: 8,
                                  children: [
                                    IconButton(
                                      icon: Icon(Icons.visibility),
                                      tooltip:
                                          localizations?.get('view') ??
                                          'Visualiser',
                                      onPressed: () async {
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => EntryViewScreen(
                                              entry: entry,
                                              verse: Verse(
                                                arabicText:
                                                    entry['arabicText'] ?? '',
                                                translation:
                                                    entry['translation'] ?? '',
                                                surahNumber:
                                                    entry['surahNumber'] ?? 0,
                                                surahNameArabic:
                                                    entry['surahNameArabic'] ??
                                                    '',
                                                surahNameEnglish:
                                                    entry['surahNameEnglish'] ??
                                                    '',
                                                verseNumber:
                                                    entry['verseNumber'] ?? 0,
                                                globalVerseNumber:
                                                    entry['globalVerseNumber'],
                                              ),
                                            ),
                                          ),
                                        );
                                        if (mounted) {
                                          setState(
                                            () => _entries = _storageService
                                                .getAllEntries(),
                                          );
                                        }
                                      },
                                    ),
                                    IconButton(
                                      icon: Icon(Icons.edit),
                                      tooltip:
                                          localizations?.get('edit') ??
                                          'Modifier',
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => JournalScreen(
                                              verse: Verse(
                                                arabicText:
                                                    entry['arabicText'] ?? '',
                                                translation:
                                                    entry['translation'] ?? '',
                                                surahNumber:
                                                    entry['surahNumber'] ?? 0,
                                                surahNameArabic:
                                                    entry['surahNameArabic'] ??
                                                    '',
                                                surahNameEnglish:
                                                    entry['surahNameEnglish'] ??
                                                    '',
                                                verseNumber:
                                                    entry['verseNumber'] ?? 0,
                                                globalVerseNumber:
                                                    entry['globalVerseNumber'],
                                              ),
                                              initialReflection:
                                                  entry['reflection'],
                                              initialIdentification:
                                                  entry['identification'],
                                              initialInvocation:
                                                  entry['invocation'],
                                              existingEntryKey:
                                                  '${entry['date']}_${entry['globalVerseNumber']}',
                                              initialDate: entry['date'],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        );
                      }),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
