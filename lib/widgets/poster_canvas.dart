import 'package:flutter/material.dart';
import '../editor/editor_model.dart';
import '../theme.dart';
import 'art.dart';

class PosterCanvas extends StatelessWidget {
  final EditorModel model;
  final bool interactive;
  final bool transparent;
  const PosterCanvas({super.key, required this.model, this.interactive = true, this.transparent = false});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: .83,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [BoxShadow(color: Color(0x2A141926), blurRadius: 24, offset: Offset(0, 10))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LayoutBuilder(builder: (context, box) {
            final w = box.maxWidth, h = box.maxHeight;
            return ListenableBuilder(
              listenable: model,
              builder: (context, _) {
                final drawing = interactive && model.drawMode;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: interactive ? () => model.select(null) : null,
                  onPanStart: drawing ? (d) => model.startStroke(d.localPosition, w, h) : null,
                  onPanUpdate: drawing ? (d) => model.extendStroke(d.localPosition, w, h) : null,
                  child: Stack(children: [
                    if (transparent) Positioned.fill(child: CustomPaint(painter: CheckerPainter())),
                    for (final l in model.layers.reversed)
                      if (l.visible && !(transparent && l.id == 'bg')) _layer(l, w, h),
                    Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _StrokePainter(model.strokes)))),
                  ]),
                );
              },
            );
          }),
        ),
      ),
    );
  }

  Widget _layer(Layer l, double w, double h) {
    if (l.id == 'bg') return Positioned.fill(child: ColoredBox(color: l.color));
    final sel = interactive && model.selectedId == l.id;
    Widget body;
    switch (l.kind) {
      case LayerKind.text:
        body = _text(l, w);
        break;
      case LayerKind.shape:
        body = _shape(l, w);
        break;
      case LayerKind.icon:
        body = Icon(l.icon, size: w * (.1 + l.size * .4), color: l.color);
        break;
      case LayerKind.image:
        body = _image(l, w, h);
        break;
    }
    if (l.kind != LayerKind.text) body = Opacity(opacity: l.opacity, child: body);
    final framed = Stack(clipBehavior: Clip.none, children: [
      body,
      if (sel) const Positioned.fill(child: IgnorePointer(child: _Selection())),
    ]);
    return Positioned(
      left: l.pos.dx * w,
      top: l.pos.dy * h,
      child: IgnorePointer(
        ignoring: !interactive || model.drawMode,
        child: GestureDetector(
          onTap: () => model.select(l.id),
          onPanStart: l.locked
              ? null
              : (_) {
                  model.select(l.id);
                  model.checkpoint();
                },
          onPanUpdate: l.locked
              ? null
              : (d) => model.edit(() {
                    l.pos = Offset(
                      (l.pos.dx + d.delta.dx / w).clamp(-.3, 1.0).toDouble(),
                      (l.pos.dy + d.delta.dy / h).clamp(-.3, 1.0).toDouble(),
                    );
                  }),
          child: framed,
        ),
      ),
    );
  }

  Widget _text(Layer l, double w) {
    final fs = w * (.02 + l.size * .16);
    final style = faceStyle(
      l.font,
      size: fs,
      weight: l.bold ? FontWeight.w800 : FontWeight.w500,
      color: l.color.withOpacity(l.opacity),
      spacing: (l.spacing - .2) * .25 * fs,
      height: 1.05,
      shadows: l.shadow ? [Shadow(color: Colors.black.withOpacity(.3), blurRadius: fs * .15, offset: Offset(0, fs * .06))] : null,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: w * .88),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: w * .03, vertical: w * .012),
        child: Text(l.upper ? l.text.toUpperCase() : l.text, style: style),
      ),
    );
  }

  Widget _shape(Layer l, double w) {
    final s = w * (.1 + l.size * .4);
    switch (l.variant) {
      case 0:
        return Container(width: s, height: s, decoration: BoxDecoration(color: l.color, shape: BoxShape.circle));
      case 1:
        return Container(width: s, height: s, color: l.color);
      case 2:
        return Container(width: s, height: s, decoration: BoxDecoration(color: l.color, borderRadius: BorderRadius.circular(s * .22)));
      case 3:
        return ClipPath(clipper: TriangleClipper(), child: Container(width: s, height: s, color: l.color));
      default:
        return Container(width: s * 1.6, height: s * .6, decoration: BoxDecoration(color: l.color, borderRadius: BorderRadius.circular(s)));
    }
  }

  Widget _image(Layer l, double w, double h) {
    if (l.variant == 0) return BlobShape(width: w * .61, height: h * .5);
    final g = photoGradients[(l.variant - 1) % photoGradients.length];
    final s = w * (.2 + l.size * .5);
    return Container(
      width: s,
      height: s * .75,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: g, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(s * .06),
      ),
      child: Icon(Icons.image_outlined, color: Colors.white70, size: s * .3),
    );
  }
}

class _Selection extends StatelessWidget {
  const _Selection();

  Widget _handle() => Container(
        width: 11,
        height: 11,
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: C.blue, width: 1.5), borderRadius: BorderRadius.circular(2.5)),
      );

  @override
  Widget build(BuildContext context) {
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(border: Border.all(color: C.blue, width: 1.5)))),
      for (final a in const [Alignment.topLeft, Alignment.topRight, Alignment.bottomLeft, Alignment.bottomRight])
        Align(alignment: a, child: FractionalTranslation(translation: Offset(a.x * .5, a.y * .5), child: _handle())),
      Align(
        alignment: Alignment.topCenter,
        child: Transform.translate(
          offset: const Offset(0, -26),
          child: Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: C.blue, width: 1.5)),
          ),
        ),
      ),
    ]);
  }
}

class _StrokePainter extends CustomPainter {
  final List<Stroke> strokes;
  _StrokePainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in strokes) {
      final paint = Paint()
        ..color = s.color
        ..strokeWidth = size.width * (.008 + s.width * .03)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      if (s.pts.length == 1) {
        canvas.drawCircle(Offset(s.pts.first.dx * size.width, s.pts.first.dy * size.height), paint.strokeWidth / 2,
            paint..style = PaintingStyle.fill);
        continue;
      }
      final path = Path()..moveTo(s.pts.first.dx * size.width, s.pts.first.dy * size.height);
      for (final p in s.pts.skip(1)) {
        path.lineTo(p.dx * size.width, p.dy * size.height);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StrokePainter old) => true;
}
