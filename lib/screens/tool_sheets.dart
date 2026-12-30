import 'package:flutter/material.dart';
import '../editor/editor_model.dart';
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/common.dart';
import 'editor_screen.dart';

Widget _sheetBody(BuildContext context, String title, Widget child) => Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: fig(22, w: FontWeight.w800)),
        const SizedBox(height: 16),
        child,
      ]),
    );

Widget _grid(int n, Widget Function(int) item, {int cols = 4}) => GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: cols,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      children: List.generate(n, item),
    );

Widget _tile(Widget child, VoidCallback onTap, {Color color = C.chip}) => Material(
      color: color,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Center(child: child)),
    );

Future<void> showShapesSheet(BuildContext context, EditorModel m) => showAppSheet(context, builder: (ctx) {
      Widget shape(int v) {
        const s = 38.0;
        switch (v) {
          case 0:
            return Container(width: s, height: s, decoration: const BoxDecoration(color: C.blue, shape: BoxShape.circle));
          case 1:
            return Container(width: s, height: s, color: C.blue);
          case 2:
            return Container(width: s, height: s, decoration: BoxDecoration(color: C.blue, borderRadius: BorderRadius.circular(9)));
          case 3:
            return ClipPath(clipper: TriangleClipper(), child: Container(width: s, height: s, color: C.blue));
          default:
            return Container(width: s * 1.5, height: s * .55, decoration: BoxDecoration(color: C.blue, borderRadius: BorderRadius.circular(s)));
        }
      }

      return _sheetBody(ctx, 'Shapes', _grid(5, (i) => _tile(shape(i), () {
            m.addShape(i);
            Navigator.pop(ctx);
          })));
    });

const _iconSet = [
  Icons.star_rounded, Icons.favorite_rounded, Icons.music_note_rounded, Icons.wb_sunny_rounded,
  Icons.local_fire_department_rounded, Icons.bolt_rounded, Icons.celebration_rounded, Icons.emoji_events_rounded,
  Icons.camera_alt_rounded, Icons.location_on_rounded, Icons.headphones_rounded, Icons.palette_rounded,
];

Future<void> showIconsSheet(BuildContext context, EditorModel m) => showAppSheet(context, builder: (ctx) {
      return _sheetBody(ctx, 'Icons', _grid(_iconSet.length, (i) => _tile(Icon(_iconSet[i], size: 34, color: C.ink), () {
            m.addIcon(_iconSet[i]);
            Navigator.pop(ctx);
          })));
    });

Future<void> showPhotosSheet(BuildContext context, EditorModel m) => showAppSheet(context, builder: (ctx) {
      return _sheetBody(ctx, 'Photos', _grid(photoGradients.length, (i) {
        final g = photoGradients[i];
        return GestureDetector(
          onTap: () {
            m.addPhoto(i + 1);
            Navigator.pop(ctx);
          },
          child: Container(
            decoration: BoxDecoration(
                gradient: LinearGradient(colors: g, begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(18)),
            child: const Icon(Icons.image_outlined, color: Colors.white70, size: 30),
          ),
        );
      }, cols: 3));
    });

const _backdrops = [
  C.cream, Colors.white, Color(0xFFE8EFFF), Color(0xFFDFF5E8), Color(0xFFFFE1D6),
  Color(0xFFE9E1FF), Color(0xFFFFF1C2), Color(0xFFFFD6E7), C.blue, C.ink,
];

Future<void> showBackdropSheet(BuildContext context, EditorModel m) => showAppSheet(context, builder: (ctx) {
      return _sheetBody(
        ctx,
        'Backdrop',
        Wrap(spacing: 14, runSpacing: 14, children: [
          for (final c in _backdrops)
            GestureDetector(
              onTap: () {
                m.setBackdrop(c);
                Navigator.pop(ctx);
              },
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: c,
                  shape: BoxShape.circle,
                  border: Border.all(color: m.backdrop == c ? C.blue : C.track, width: m.backdrop == c ? 3 : 1),
                ),
              ),
            ),
        ]),
      );
    });

Future<void> showAiSheet(BuildContext context) {
  final ctl = TextEditingController(text: 'Summer music festival poster, warm cream and bright blue');
  return showAppSheet(context, builder: (ctx) {
    var loading = false;
    return StatefulBuilder(
      builder: (ctx, setState) => _sheetBody(
        ctx,
        'AI Generator',
        Column(children: [
          TextField(
            controller: ctl,
            minLines: 3,
            maxLines: 4,
            style: fig(17, w: FontWeight.w500),
            decoration: InputDecoration(
              hintText: 'Describe your poster…',
              filled: true,
              fillColor: C.field,
              contentPadding: const EdgeInsets.all(20),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 16),
          PillButton(loading ? 'Generating…' : 'Generate', icon: Icons.auto_awesome_outlined, onTap: loading
              ? null
              : () async {
                  setState(() => loading = true);
                  await Future.delayed(const Duration(milliseconds: 1200));
                  if (!ctx.mounted) return;
                  final nav = Navigator.of(ctx);
                  nav.pop();
                  nav.push(MaterialPageRoute(builder: (_) => const EditorScreen(title: 'AI Poster')));
                }),
        ]),
      ),
    );
  });
}

Future<void> showBrandSheet(BuildContext context) => showAppSheet(context, builder: (ctx) {
      Widget label(String t) => Padding(padding: const EdgeInsets.only(top: 14, bottom: 10), child: Text(t, style: fig(16, w: FontWeight.w700, c: C.gray)));
      return _sheetBody(
        ctx,
        'Brand Kit',
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          label('Colors'),
          Row(children: [
            for (final c in const [C.blue, C.ink, C.cream, Color(0xFFFF6B3D), Color(0xFFFFC233)])
              Container(
                width: 44,
                height: 44,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: C.track)),
              ),
          ]),
          label('Fonts'),
          Wrap(spacing: 10, children: [
            for (final f in const ['Figtree', 'Georgia', 'Mono'])
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(color: C.field, borderRadius: BorderRadius.circular(22)),
                child: Text(f, style: faceStyle(f, size: 16, weight: FontWeight.w700, color: C.ink)),
              ),
          ]),
          label('Logo'),
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: C.chip, borderRadius: BorderRadius.circular(20)),
            child: Image.asset('assets/images/logo_p.png', height: 44),
          ),
        ]),
      );
    });
