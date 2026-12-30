import 'package:flutter/material.dart';
import '../theme.dart';

enum LayerKind { text, shape, image, icon }

const photoGradients = <List<Color>>[
  [Color(0xFFFF9A62), Color(0xFFFF5E7E)],
  [Color(0xFF43CEA2), Color(0xFF185A9D)],
  [Color(0xFFF7971E), Color(0xFFFFD200)],
  [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
  [Color(0xFF11998E), Color(0xFF38EF7D)],
  [Color(0xFF232526), Color(0xFF6B7280)],
];

class Layer {
  final String id;
  String name;
  final LayerKind kind;
  bool visible, locked;
  String text, font;
  double size, spacing, opacity;
  Color color;
  bool bold, shadow, upper;
  Offset pos; // fraction of canvas
  int variant; // shape: 0 circle 1 square 2 rounded 3 triangle 4 pill; image: 0 blob, n photo
  int thumb; // 0 blob 1 B 2 Lace 3 Rt
  IconData? icon;

  Layer({
    required this.id,
    required this.name,
    required this.kind,
    this.visible = true,
    this.locked = false,
    this.text = '',
    this.font = 'Figtree',
    this.size = .5,
    this.spacing = .2,
    this.opacity = 1,
    this.color = C.ink,
    this.bold = true,
    this.shadow = false,
    this.upper = false,
    this.pos = const Offset(.1, .1),
    this.variant = 0,
    this.thumb = 1,
    this.icon,
  });

  Layer copy({String? id, String? name}) => Layer(
        id: id ?? this.id,
        name: name ?? this.name,
        kind: kind,
        visible: visible,
        locked: locked,
        text: text,
        font: font,
        size: size,
        spacing: spacing,
        opacity: opacity,
        color: color,
        bold: bold,
        shadow: shadow,
        upper: upper,
        pos: pos,
        variant: variant,
        thumb: thumb,
        icon: icon,
      );

  String get typeLabel => switch (kind) {
        LayerKind.text => 'Text',
        LayerKind.shape => 'Shape',
        LayerKind.image => 'Image',
        LayerKind.icon => 'Icon',
      };

  String get sub => '$typeLabel${!visible ? ' · hidden' : locked ? ' · locked' : ''}';
}

class Stroke {
  final List<Offset> pts;
  final Color color;
  final double width;
  Stroke(this.pts, this.color, this.width);
  Stroke copy() => Stroke(List.of(pts), color, width);
}

class _Snap {
  final List<Layer> layers;
  final List<Stroke> strokes;
  _Snap(this.layers, this.strokes);
}

class EditorModel extends ChangeNotifier {
  EditorModel(this.title) {
    layers = [
      Layer(
          id: 'headline',
          name: 'Headline',
          kind: LayerKind.text,
          text: 'SUMMER\nFEST',
          size: .62,
          spacing: .2,
          opacity: .85,
          pos: const Offset(.066, .58),
          thumb: 1),
      Layer(
          id: 'subtitle',
          name: 'Subtitle',
          kind: LayerKind.text,
          text: 'Live music · 12 July',
          size: .11,
          bold: false,
          color: const Color(0xFF3F4457),
          pos: const Offset(.066, .88),
          thumb: 2),
      Layer(
          id: 'sticker',
          name: 'Sticker',
          kind: LayerKind.shape,
          visible: false,
          size: .3,
          color: const Color(0xFFFF6B3D),
          pos: const Offset(.62, .6),
          thumb: 3),
      Layer(id: 'logo', name: 'Logo', kind: LayerKind.image, locked: true, pos: const Offset(.39, 0), thumb: 0),
      Layer(id: 'bg', name: 'Background', kind: LayerKind.shape, variant: 1, locked: true, color: C.cream, thumb: 1),
    ];
    selectedId = 'headline';
  }

  final String title;
  late List<Layer> layers; // index 0 = top
  List<Stroke> strokes = [];
  String? selectedId;
  bool drawMode = false;
  Color penColor = C.ink;
  double penWidth = .3;

  final List<_Snap> _undo = [], _redo = [];
  int _n = 0;
  String _uid() => 'l${_n++}';

  Layer? get selected {
    for (final l in layers) {
      if (l.id == selectedId) return l;
    }
    return null;
  }

  Layer? firstText() {
    for (final l in layers) {
      if (l.kind == LayerKind.text && l.visible) return l;
    }
    return null;
  }

  // ---- history ----
  Object snapshot() => _Snap(layers.map((l) => l.copy()).toList(), strokes.map((s) => s.copy()).toList());

  void restore(Object s) {
    final x = s as _Snap;
    layers = x.layers.map((l) => l.copy()).toList();
    strokes = x.strokes.map((e) => e.copy()).toList();
    notifyListeners();
  }

  void pushUndo(Object s) {
    _undo.add(s as _Snap);
    if (_undo.length > 60) _undo.removeAt(0);
    _redo.clear();
    notifyListeners();
  }

  void checkpoint() => pushUndo(snapshot());

  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;

  void _apply(_Snap s) {
    layers = s.layers;
    strokes = s.strokes;
    if (selectedId != null && !layers.any((l) => l.id == selectedId)) selectedId = null;
    notifyListeners();
  }

  void undo() {
    if (_undo.isEmpty) return;
    _redo.add(snapshot() as _Snap);
    _apply(_undo.removeLast());
  }

  void redo() {
    if (_redo.isEmpty) return;
    _undo.add(snapshot() as _Snap);
    _apply(_redo.removeLast());
  }

  // ---- edits ----
  void edit(VoidCallback f) {
    f();
    notifyListeners();
  }

  void select(String? id) {
    selectedId = id;
    notifyListeners();
  }

  void toggleVisible(Layer l) {
    checkpoint();
    edit(() => l.visible = !l.visible);
  }

  void toggleLock(Layer l) {
    checkpoint();
    edit(() => l.locked = !l.locked);
  }

  bool delete(String id) {
    final l = layers.where((e) => e.id == id).firstOrNull;
    if (l == null || l.locked) return false;
    checkpoint();
    layers.remove(l);
    if (selectedId == id) selectedId = null;
    notifyListeners();
    return true;
  }

  void duplicate(String id) {
    final i = layers.indexWhere((e) => e.id == id);
    if (i < 0) return;
    checkpoint();
    final c = layers[i].copy(id: _uid(), name: '${layers[i].name} copy')
      ..locked = false
      ..pos = layers[i].pos + const Offset(.04, .03);
    layers.insert(i, c);
    selectedId = c.id;
    notifyListeners();
  }

  void reorder(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    checkpoint();
    layers.insert(newIndex, layers.removeAt(oldIndex));
    notifyListeners();
  }

  void _move(String id, int Function(int i) target) {
    final i = layers.indexWhere((e) => e.id == id);
    if (i < 0) return;
    final int j = target(i).clamp(0, layers.length - 1).toInt();
    if (j == i) return;
    checkpoint();
    layers.insert(j, layers.removeAt(i));
    notifyListeners();
  }

  void forward(String id) => _move(id, (i) => i - 1);
  void backward(String id) => _move(id, (i) => i + 1);
  void toFront(String id) => _move(id, (i) => 0);
  void toBack(String id) => _move(id, (i) => layers.length - 1);

  void _add(Layer l) {
    checkpoint();
    layers.insert(0, l);
    selectedId = l.id;
    notifyListeners();
  }

  void addText() => _add(Layer(
      id: _uid(), name: 'Text', kind: LayerKind.text, text: 'New text', size: .3, pos: const Offset(.15, .3), thumb: 1));

  void addShape(int variant) => _add(Layer(
      id: _uid(),
      name: 'Shape',
      kind: LayerKind.shape,
      variant: variant,
      size: .3,
      color: C.blue,
      pos: const Offset(.3, .3),
      thumb: 0));

  void addIcon(IconData icon) => _add(Layer(
      id: _uid(), name: 'Icon', kind: LayerKind.icon, icon: icon, size: .3, color: C.ink, pos: const Offset(.35, .3), thumb: 3));

  void addPhoto(int variant) => _add(Layer(
      id: _uid(), name: 'Photo', kind: LayerKind.image, variant: variant, size: .5, pos: const Offset(.2, .2), thumb: 0));

  void setBackdrop(Color c) {
    checkpoint();
    for (final l in layers) {
      if (l.id == 'bg') l.color = c;
    }
    notifyListeners();
  }

  Color get backdrop => layers.firstWhere((l) => l.id == 'bg', orElse: () => layers.last).color;

  // ---- drawing ----
  void setDraw(bool on) {
    drawMode = on;
    if (on) selectedId = null;
    notifyListeners();
  }

  void startStroke(Offset p, double w, double h) {
    checkpoint();
    strokes.add(Stroke([Offset(p.dx / w, p.dy / h)], penColor, penWidth));
    notifyListeners();
  }

  void extendStroke(Offset p, double w, double h) {
    if (strokes.isEmpty) return;
    strokes.last.pts.add(Offset(p.dx / w, p.dy / h));
    notifyListeners();
  }

  void undoStrokeOnly() {
    if (strokes.isEmpty) return;
    checkpoint();
    strokes.removeLast();
    notifyListeners();
  }
}
