import 'package:flutter/material.dart';
import '../editor/editor_model.dart';
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/common.dart';
import '../widgets/poster_canvas.dart';

Future<void> showLayersSheet(BuildContext context, EditorModel m) =>
    showAppSheet(context, full: true, builder: (_) => _LayersSheet(model: m));

class _LayersSheet extends StatelessWidget {
  final EditorModel model;
  const _LayersSheet({required this.model});

  Widget _row(BuildContext context, int i, Layer l) {
    final sel = model.selectedId == l.id;
    final r = BorderRadius.circular(20);
    return Padding(
      key: ValueKey(l.id),
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          color: sel ? C.tint : Colors.white,
          border: sel ? Border.all(color: C.blue, width: 2) : null,
          borderRadius: r,
          boxShadow: sel ? null : softShadow,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: r,
            onTap: () => model.select(l.id),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 10, 6, 10),
              child: Opacity(
                opacity: l.visible ? 1 : .5,
                child: Row(children: [
                  ReorderableDragStartListener(
                    index: i,
                    child: const Padding(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8), child: Icon(Icons.drag_indicator, color: C.gray, size: 22)),
                  ),
                  ThumbTile(l.thumb, size: 56),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(l.name, style: fig(18, w: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(l.sub, style: fig(15, w: FontWeight.w500, c: C.gray)),
                    ]),
                  ),
                  IconButton(
                    tooltip: l.visible ? 'Hide' : 'Show',
                    onPressed: () => model.toggleVisible(l),
                    icon: Icon(l.visible ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: C.blue),
                  ),
                  IconButton(
                    tooltip: l.locked ? 'Unlock' : 'Lock',
                    onPressed: () => model.toggleLock(l),
                    icon: Icon(Icons.lock_outline, color: l.locked ? C.red : C.gray),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: ListenableBuilder(
        listenable: model,
        builder: (context, _) {
          final sel = model.selected;
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Row(children: [
                CircleBtn(Icons.chevron_left_rounded, onTap: () => Navigator.pop(context)),
                Expanded(child: Center(child: Text('Layers', style: fig(20, w: FontWeight.w700)))),
                PillButton('+ Add', height: 46, size: 16, onTap: model.addText),
              ]),
            ),
            Container(
              width: double.infinity,
              color: C.canvasBg,
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Center(child: SizedBox(height: 190, child: PosterCanvas(model: model, interactive: false))),
            ),
            Expanded(
              child: ReorderableListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                buildDefaultDragHandles: false,
                itemCount: model.layers.length,
                onReorder: model.reorder,
                proxyDecorator: (child, _, __) => Material(color: Colors.transparent, child: child),
                itemBuilder: (c, i) => _row(c, i, model.layers[i]),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 12 + MediaQuery.paddingOf(context).bottom),
              child: Row(children: [
                Expanded(child: PillButton('Duplicate', height: 50, size: 15, hPad: 4, onTap: sel == null ? null : () => model.duplicate(sel.id))),
                const SizedBox(width: 8),
                Expanded(
                  child: PillButton('Delete', height: 50, size: 15, hPad: 4, filled: false, danger: true, onTap: sel == null
                      ? null
                      : () {
                          if (!model.delete(sel.id)) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unlock the layer to delete it')));
                          }
                        }),
                ),
                const SizedBox(width: 8),
                Expanded(child: PillButton('Forward', height: 50, size: 15, hPad: 4, onTap: sel == null ? null : () => model.forward(sel.id))),
                const SizedBox(width: 8),
                Expanded(child: PillButton('Back', height: 50, size: 15, hPad: 4, filled: false, onTap: sel == null ? null : () => model.backward(sel.id))),
              ]),
            ),
          ]);
        },
      ),
    );
  }
}
