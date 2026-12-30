import 'package:flutter/material.dart';
import '../editor/editor_model.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/poster_canvas.dart';
import 'export_sheet.dart';
import 'layers_sheet.dart';
import 'text_sheet.dart';
import 'tool_sheets.dart';

class EditorScreen extends StatefulWidget {
  final String title;
  const EditorScreen({super.key, required this.title});
  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late final EditorModel model = EditorModel(widget.title);
  String _active = 'Text';

  static const _tools = <(String, IconData)>[
    ('Text', Icons.title_rounded),
    ('Shapes', Icons.category_outlined),
    ('Icons', Icons.star_border_rounded),
    ('Photos', Icons.image_outlined),
    ('Backdrop', Icons.splitscreen_outlined),
    ('Draw', Icons.edit_outlined),
    ('Layers', Icons.layers_outlined),
  ];

  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  void _onTool(String t) {
    setState(() => _active = t);
    switch (t) {
      case 'Text':
        final s = model.selected;
        if (s != null && s.kind == LayerKind.text) {
          // keep selection
        } else {
          final f = model.firstText();
          if (f == null) {
            model.addText();
          } else {
            model.select(f.id);
          }
        }
        showTextSheet(context, model);
      case 'Shapes':
        showShapesSheet(context, model);
      case 'Icons':
        showIconsSheet(context, model);
      case 'Photos':
        showPhotosSheet(context, model);
      case 'Backdrop':
        showBackdropSheet(context, model);
      case 'Draw':
        model.setDraw(true);
      case 'Layers':
        showLayersSheet(context, model);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      body: Column(children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Row(children: [
              CircleBtn(Icons.chevron_left_rounded, onTap: () => Navigator.pop(context)),
              Expanded(
                child: Center(
                  child: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: fig(20, w: FontWeight.w700)),
                ),
              ),
              PillButton('Export', height: 46, size: 17, onTap: () => showExportSheet(context, model)),
            ]),
          ),
        ),
        Expanded(
          child: Container(
            color: C.canvasBg,
            child: Stack(children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(52, 64, 52, 28),
                  child: PosterCanvas(model: model),
                ),
              ),
              Positioned(
                left: 16,
                top: 16,
                child: ListenableBuilder(
                  listenable: model,
                  builder: (_, __) => Row(children: [
                    CircleBtn(Icons.undo_rounded, size: 48, onTap: model.canUndo ? model.undo : null),
                    const SizedBox(width: 10),
                    CircleBtn(Icons.redo_rounded, size: 48, onTap: model.canRedo ? model.redo : null),
                  ]),
                ),
              ),
            ]),
          ),
        ),
        ListenableBuilder(
          listenable: model,
          builder: (context, _) => Container(
            width: double.infinity,
            padding: EdgeInsets.only(top: 16, bottom: 14 + MediaQuery.paddingOf(context).bottom),
            decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: model.drawMode ? _DrawPanel(model: model, key: const ValueKey('draw')) : _toolbar(),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _toolbar() {
    return SizedBox(
      key: const ValueKey('tools'),
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _tools.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, i) {
          final (name, icon) = _tools[i];
          final on = name == _active;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _onTool(name),
            child: SizedBox(
              width: 66,
              child: Column(children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(color: on ? C.tint : C.chip, borderRadius: BorderRadius.circular(18)),
                  child: Icon(icon, size: 28, color: on ? C.blue : C.ink),
                ),
                const SizedBox(height: 8),
                Text(name, style: fig(14, w: FontWeight.w600, c: on ? C.blue : C.ink)),
              ]),
            ),
          );
        },
      ),
    );
  }
}

class _DrawPanel extends StatelessWidget {
  final EditorModel model;
  const _DrawPanel({super.key, required this.model});

  static const _pens = [C.ink, C.blue, Color(0xFFFF6B3D), Color(0xFFFFC233), Colors.white, Color(0xFFE5484D)];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          for (final c in _pens)
            GestureDetector(
              onTap: () => model.edit(() => model.penColor = c),
              child: Container(
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: model.penColor == c ? C.blue : Colors.transparent, width: 2.5)),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: C.track)),
                ),
              ),
            ),
          const Spacer(),
          IconButton(onPressed: model.strokes.isEmpty ? null : model.undoStrokeOnly, icon: const Icon(Icons.undo_rounded), color: C.ink),
        ]),
        Row(children: [
          Text('Brush', style: fig(16, w: FontWeight.w700)),
          Expanded(child: Slider(value: model.penWidth, onChanged: (v) => model.edit(() => model.penWidth = v))),
          PillButton('Done', height: 42, size: 16, onTap: () => model.setDraw(false)),
        ]),
      ]),
    );
  }
}
