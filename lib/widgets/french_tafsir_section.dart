import 'package:flutter/material.dart';
import 'package:tadabbur_daily/services/tafsir_service.dart';

class FrenchTafsirSection extends StatefulWidget {
  const FrenchTafsirSection({super.key, required this.sura, required this.aya});
  final int sura;
  final int aya;

  @override
  State<FrenchTafsirSection> createState() => _FrenchTafsirSectionState();
}

class _FrenchTafsirSectionState extends State<FrenchTafsirSection> {
  late final _future = TafsirService().french(widget.sura, widget.aya);
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder(
      future: _future,
      builder: (context, snapshot) {
       if (snapshot.hasError) return const Text('Tafsir indisponible');
        final tafsir = snapshot.data;
        if (tafsir == null) return const SizedBox.shrink();
        final notes = tafsir.notes;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Divider(),
            Text('Tafsir Al-Mukhtasar', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              tafsir.text,
              maxLines: _expanded ? null : 4,
              overflow: _expanded ? null : TextOverflow.ellipsis,
            ),
            if (_expanded && notes != null && notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(notes, style: theme.textTheme.bodySmall),
            ],
            TextButton(
              onPressed: () => setState(() => _expanded = !_expanded),
              child: Text(_expanded ? 'Moins' : 'Plus'),
            ),
            Text(
              'Texte tiré de QuranEnc.com : traduction française '
              'd\'Al-Mukhtasar, Centre d\'études coraniques (Tafsir), '
              'version 1.0.0',
              style: theme.textTheme.bodySmall,
            ),
          ],
        );
      },
    );
  }
}
