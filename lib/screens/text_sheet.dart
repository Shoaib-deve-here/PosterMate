import 'package:flutter/material.dart';
import '../editor/editor_model.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/poster_canvas.dart';

Future<void> showTextSheet(BuildContext context, EditorModel m) {
  final before = m.snapshot();
  return showAppSheet(context, full: true, builder: (_) => _TextSheet(model: m, before: before));
}

class _TextSheet extends StatefulWidget {
  final EditorModel model;
  final Object before;
  const _TextSheet({required this.model, required this.before});
  @override
  State<_TextSheet> createState() => _TextSheetState();
}

class _TextSheetState extends State<_TextSheet> {
  int _tab = 0;
  late final TextEditingController _ctl = TextEditingController(text: widget.model.selected?.text ?? '');

  static const _fills = [C.ink, C.blue, Color(0xFFFF6B3D), Color(0xFFFFC233), Colors.white];
  static const _palette = [
    C.ink, Color(0xFF3F4457), C.gray, Colors.white, C.blue, Color(0xFF4F93F2), Color(0xFF0EA5A5), Color(0xFF22A06B),
    Color(0xFFFFC233), Color(0xFFFF6B3D), Color(0xFFE5484D), Color(0xFFC0627A), Color(0xFF8E5CF7), Color(0xFF6C70C4), C.cream,
  ];

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  Widget _slider(String label, double v, ValueChanged<double> on) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(label, style: fig(18, w: FontWeight.w700)),
            const Spacer(),
            Text('${(v * 100).round()}%', style: fig(18, w: FontWeight.w700, c: C.blue)),
          ]),
          Slider(value: v, onChanged: on),
        ]),
      );

  Widget _swatches(Layer l, List<Color> colors) => Wrap(spacing: 12, runSpacing: 12, children: [
        for (final c in colors)
          GestureDetector(
            onTap: () => widget.model.edit(() => l.color = c),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: l.color == c ? C.blue : Colors.transparent, width: 3)),
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: C.track)),
              ),
            ),
          ),
      ]);

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 10),
        child: Text(t, style: fig(18, w: FontWeight.w700)),
      );

  Widget _toggle(String label, bool v, ValueChanged<bool> on) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: softShadow),
        child: Row(children: [
          Text(label, style: fig(17, w: FontWeight.w700)),
          const Spacer(),
          Switch(value: v, onChanged: on),
        ]),
      );

  Widget _content(Layer l) {
    final m = widget.model;
    switch (_tab) {
      case 0:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _label('Typeface'),
          Wrap(spacing: 10, children: [
            for (final f in const ['Figtree', 'Georgia', 'Mono'])
              GestureDetector(
                onTap: () => m.edit(() => l.font = f),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                  decoration: BoxDecoration(color: l.font == f ? C.blue : C.field, borderRadius: BorderRadius.circular(22)),
                  child: Text(f, style: faceStyle(f, size: 17, weight: FontWeight.w700, color: l.font == f ? Colors.white : C.ink)),
                ),
              ),
          ]),
          const SizedBox(height: 14),
          _slider('Size', l.size, (v) => m.edit(() => l.size = v)),
          _slider('Letter spacing', l.spacing, (v) => m.edit(() => l.spacing = v)),
          _slider('Opacity', l.opacity, (v) => m.edit(() => l.opacity = v)),
          _label('Fill'),
          _swatches(l, _fills),
        ]);
      case 1:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _label('Fill'),
          _swatches(l, _palette),
          const SizedBox(height: 16),
          _slider('Opacity', l.opacity, (v) => m.edit(() => l.opacity = v)),
        ]);
      case 2:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _label('Content'),
          TextField(
            controller: _ctl,
            minLines: 1,
            maxLines: 3,
            onChanged: (v) => m.edit(() => l.text = v),
            style: fig(17, w: FontWeight.w500),
            decoration: InputDecoration(
              filled: true,
              fillColor: C.field,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 16),
          _toggle('Bold', l.bold, (v) => m.edit(() => l.bold = v)),
          _toggle('Uppercase', l.upper, (v) => m.edit(() => l.upper = v)),
          _toggle('Drop shadow', l.shadow, (v) => m.edit(() => l.shadow = v)),
        ]);
      default:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _label('Arrange'),
          Row(children: [
            Expanded(child: PillButton('Bring to front', height: 48, size: 15, hPad: 6, onTap: () => m.toFront(l.id))),
            const SizedBox(width: 10),
            Expanded(child: PillButton('Send to back', height: 48, size: 15, hPad: 6, filled: false, onTap: () => m.toBack(l.id))),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: PillButton('Forward', height: 48, size: 15, hPad: 6, onTap: () => m.forward(l.id))),
            const SizedBox(width: 10),
            Expanded(child: PillButton('Backward', height: 48, size: 15, hPad: 6, filled: false, onTap: () => m.backward(l.id))),
          ]),
        ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.model;
    return ListenableBuilder(
      listenable: m,
      builder: (context, _) {
        final l = m.selected;
        if (l == null || l.kind != LayerKind.text) return const SizedBox.shrink();
        return Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(children: [
              CircleBtn(Icons.close_rounded, onTap: () {
                m.restore(widget.before);
                Navigator.pop(context);
              }),
              Expanded(child: Center(child: Text('Text · ${l.name}', style: fig(20, w: FontWeight.w700)))),
              CircleBtn(Icons.check_rounded, filled: true, onTap: () {
                m.pushUndo(widget.before);
                Navigator.pop(context);
              }),
            ]),
          ),
          Container(
            width: double.infinity,
            color: C.canvasBg,
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(child: SizedBox(height: 230, child: PosterCanvas(model: m))),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 24), children: [
              PillSegments(items: const ['Font', 'Color', 'Effects', 'Order'], index: _tab, onChanged: (i) => setState(() => _tab = i)),
              const SizedBox(height: 14),
              _content(l),
            ]),
          ),
        ]);
      },
    );
  }
}
