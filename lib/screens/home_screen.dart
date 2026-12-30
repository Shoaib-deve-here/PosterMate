import 'package:flutter/material.dart';
import '../data/mock.dart';
import '../editor/editor_model.dart';
import '../nav.dart';
import '../theme.dart';
import 'export_sheet.dart';
import 'home_shell.dart';
import 'tool_sheets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // A button picture can be an icon...
  Widget ic(IconData icon) => Icon(icon, color: C.blue, size: 32);

  // ...or your own image from assets/images/
  Widget img(String file) => Image.asset('assets/images/$file', height: 32, width: 32, fit: BoxFit.contain);

  @override
  Widget build(BuildContext context) {
    final items = <(Widget, String, VoidCallback)>[
      (ic(Icons.add), 'Create\nNew', () => openEditor(context, 'Untitled design')),
      (ic(Icons.schedule), 'Recent\nProjects', () => tabIndex.value = 1),
      (ic(Icons.grid_view_outlined), 'Saved\nTemplates', () => tabIndex.value = 2),
      (ic(Icons.auto_awesome_outlined), 'AI\nGenerator', () => showAiSheet(context)),
      (ic(Icons.work_outline), 'Brand\nKit', () => showBrandSheet(context)),
      (ic(Icons.inventory_2_outlined), 'Export\nSettings', () => showExportSheet(context, EditorModel('Summer Fest'))),

      // Your own image button:

    ];

    // One row of 3 buttons. Empty slots keep the columns lined up.
    Widget row(List<(Widget, String, VoidCallback)> r) => Row(children: [
      for (final it in r)
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: it.$3,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(children: [
                SizedBox(height: 32, child: it.$1),
                const SizedBox(height: 12),
                Text(it.$2, textAlign: TextAlign.center, style: fig(16, w: FontWeight.w700, h: 1.2)),
              ]),
            ),
          ),
        ),
      for (var k = r.length; k < 3; k++) const Expanded(child: SizedBox()),
    ]);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 2),
            child: ValueListenableBuilder<String>(
              valueListenable: Session.name,
              builder: (_, n, __) => Text('Hi, $n!', style: fig(36, w: FontWeight.w800)),
            ),
          ),
          const SizedBox(height: 22),
          GestureDetector(
            onTap: () => openPaywall(context),
            child: Container(
              height: 140,
              padding: const EdgeInsets.fromLTRB(26, 24, 26, 20),
              decoration: BoxDecoration(
                gradient: blueGradient,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [BoxShadow(color: C.blue.withOpacity(.25), blurRadius: 24, offset: const Offset(0, 10))],
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Designer Pro', style: fig(32, w: FontWeight.w800, c: Colors.white)),
                const SizedBox(height: 6),
                Text('Unlimited exports & AI tools', style: fig(17, w: FontWeight.w500, c: Colors.white.withOpacity(.92))),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28), boxShadow: softShadow),
            child: Column(children: [
              // Builds as many rows as needed, 3 buttons per row.
              for (var i = 0; i < items.length; i += 3) ...[
                if (i > 0) const Divider(height: 8, indent: 14, endIndent: 14, color: Color(0xFFEDEFF5)),
                row(items.sublist(i, i + 3 > items.length ? items.length : i + 3)),
              ],
            ]),
          ),
        ],
      ),
    );
  }
}