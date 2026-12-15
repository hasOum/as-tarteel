import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';

/// Tajweed colours (the usual colour-coded mushaf palette).
const Map<String, Color> kTajweedColors = {
  'ghunnah': Color(0xFFFF7E1E),
  'idghaam_ghunnah': Color(0xFF169777),
  'idghaam_no_ghunnah': Color(0xFF169200),
  'idghaam_mutajanisayn': Color(0xFFA1A1A1),
  'idghaam_mutaqaribayn': Color(0xFFA1A1A1),
  'idghaam_shafawi': Color(0xFF58B800),
  'ikhfa': Color(0xFF9400A8),
  'ikhfa_shafawi': Color(0xFFD500B7),
  'iqlab': Color(0xFF26BFFD),
  'madd_2': Color(0xFF537FFF),
  'madd_246': Color(0xFF4050FF),
  'madd_muttasil': Color(0xFF2144C1),
  'madd_munfasil': Color(0xFF2144C1),
  'madd_6': Color(0xFF000EBC),
  'qalqalah': Color(0xFFDD0008),
  'hamzat_wasl': Color(0xFFAAAAAA),
  'lam_shamsiyyah': Color(0xFFAAAAAA),
  'silent': Color(0xFFAAAAAA),
};

/// The colour of a rule, lightened a little on a dark background so dark blues stay readable.
Color tajweedColor(String rule, Brightness b) {
  final c = kTajweedColors[rule];
  if (c == null) return Colors.grey;
  return b == Brightness.dark ? Color.lerp(c, Colors.white, .3)! : c;
}

List<(String, String)> tajweedLegend(AppLocalizations t) => [
      ('ghunnah', t.tjGhunnah),
      ('ikhfa', t.tjIkhfa),
      ('ikhfa_shafawi', t.tjIkhfaShafawi),
      ('idghaam_ghunnah', t.tjIdghamGhunnah),
      ('idghaam_no_ghunnah', t.tjIdghamNoGhunnah),
      ('idghaam_shafawi', t.tjIdghamShafawi),
      ('idghaam_mutajanisayn', t.tjIdghamOther),
      ('iqlab', t.tjIqlab),
      ('qalqalah', t.tjQalqalah),
      ('madd_2', t.tjMadd2),
      ('madd_246', t.tjMadd246),
      ('madd_muttasil', t.tjMadd45),
      ('madd_6', t.tjMadd6),
      ('hamzat_wasl', t.tjSilent),
    ];

Future<void> showTajweedLegend(BuildContext context) {
  final t = AppLocalizations.of(context);
  final b = Theme.of(context).brightness;
  return showModalBottomSheet(
    context: context,
    showDragHandle: true,
    builder: (_) => ListView(padding: const EdgeInsets.fromLTRB(18, 0, 18, 24), children: [
      Text(t.tajweedLegend, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      for (final (rule, name) in tajweedLegend(t))
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            Container(width: 22, height: 22, decoration: BoxDecoration(color: tajweedColor(rule, b), borderRadius: BorderRadius.circular(6))),
            const SizedBox(width: 12),
            Expanded(child: Text(name)),
          ]),
        ),
      const SizedBox(height: 8),
      Text(t.tajweedSource, style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor)),
    ]),
  );
}
