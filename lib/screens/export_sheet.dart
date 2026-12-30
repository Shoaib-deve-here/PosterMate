import 'package:flutter/material.dart';
import '../editor/editor_model.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/poster_canvas.dart';

Future<void> showExportSheet(BuildContext context, EditorModel m) =>
    showAppSheet(context, full: true, color: C.bg, builder: (_) => _ExportSheet(model: m));

class _ExportSheet extends StatefulWidget {
  final EditorModel model;
  const _ExportSheet({required this.model});
  @override
  State<_ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends State<_ExportSheet> {
  int _fmt = 0, _size = 1;
  bool _transparent = true, _saving = false;

  String get _info {
    final px = const [512, 1024, 3840][_size];
    if (_fmt == 2) return 'SVG · vector · about ${(px / 30).round()} KB';
    final kb = px * px * (_fmt == 0 ? .0004 : .00015);
    final size = kb >= 1024 ? '${(kb / 1024).toStringAsFixed(1)} MB' : '${(kb / 10).round() * 10} KB';
    return '${_fmt == 0 ? 'PNG' : 'JPG'} · $px × $px px · about $size';
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved to phone')));
  }

  @override
  Widget build(BuildContext context) {
    final canAlpha = _fmt != 1;
    return Scaffold(
      backgroundColor: C.bg,
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Row(children: [
            CircleBtn(Icons.close_rounded, onTap: () => Navigator.pop(context)),
            Expanded(child: Center(child: Text('Export', style: fig(20, w: FontWeight.w700)))),
            const SizedBox(width: 52),
          ]),
        ),
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 16), children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(color: C.canvasBg, borderRadius: BorderRadius.circular(26)),
              child: Center(
                child: SizedBox(height: 220, child: PosterCanvas(model: widget.model, interactive: false, transparent: _transparent && canAlpha)),
              ),
            ),
            const SizedBox(height: 12),
            Center(child: Text(_info, style: fig(16, w: FontWeight.w500, c: C.gray))),
            const SizedBox(height: 22),
            Text('Format', style: fig(18, w: FontWeight.w700)),
            const SizedBox(height: 10),
            PillSegments(
              blue: true,
              items: const ['PNG', 'JPG', 'SVG Pro'],
              index: _fmt,
              onChanged: (i) => setState(() {
                _fmt = i;
                if (i == 1) _transparent = false;
              }),
            ),
            const SizedBox(height: 18),
            Text('Size', style: fig(18, w: FontWeight.w700)),
            const SizedBox(height: 10),
            PillSegments(blue: true, items: const ['512 px', '1024 px', '4K Pro'], index: _size, onChanged: (i) => setState(() => _size = i)),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.fromLTRB(22, 10, 14, 10),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), boxShadow: softShadow),
              child: Row(children: [
                Text('Transparent background', style: fig(18, w: FontWeight.w700, c: canAlpha ? C.ink : C.gray)),
                const Spacer(),
                Switch(value: _transparent && canAlpha, onChanged: canAlpha ? (v) => setState(() => _transparent = v) : null),
              ]),
            ),
          ]),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + MediaQuery.paddingOf(context).bottom),
          child: Column(children: [
            PillButton(_saving ? 'Saving…' : 'Save to phone', height: 62, size: 19, icon: Icons.download_rounded, onTap: _saving ? null : _save),
            const SizedBox(height: 12),
            PillButton('Share', height: 58, size: 19, filled: false,
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Share sheet would open here')))),
          ]),
        ),
      ]),
    );
  }
}
