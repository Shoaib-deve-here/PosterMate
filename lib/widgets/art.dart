import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme.dart';

class BlobShape extends StatelessWidget {
  final double width, height;
  const BlobShape({super.key, required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: blueGradient,
        borderRadius: BorderRadius.only(
          topLeft: Radius.elliptical(width * .45, height * .45),
          bottomLeft: Radius.elliptical(width * .55, height * .55),
          bottomRight: Radius.elliptical(width * .45, height * .35),
        ),
      ),
    );
  }
}

/// Fills its parent. kind: 0 blob, 1 "B", 2 "Lace", 3 "Rt". card = large template image.
class ThumbArt extends StatelessWidget {
  final int kind;
  final double radius;
  final bool card;
  const ThumbArt(this.kind, {super.key, this.radius = 0, this.card = false});

  static const _names = ['blob', 'b', 'lace', 'rt'];

  @override
  Widget build(BuildContext context) {
    final path = card ? 'assets/images/template_${_names[kind]}_card.png' : 'assets/images/thumb_${_names[kind]}.png';
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(path, fit: BoxFit.cover, alignment: Alignment.topCenter, width: double.infinity, height: double.infinity),
    );
  }
}

class ThumbTile extends StatelessWidget {
  final int kind;
  final double size;
  final double radius;
  const ThumbTile(this.kind, {super.key, this.size = 56, this.radius = 14});
  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size, child: ThumbArt(kind, radius: radius));
}

class TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..moveTo(s.width / 2, 0)
    ..lineTo(s.width, s.height)
    ..lineTo(0, s.height)
    ..close();
  @override
  bool shouldReclip(covariant CustomClipper<Path> old) => false;
}

class CheckerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const s = 12.0;
    final a = Paint()..color = const Color(0xFFFFFFFF);
    final b = Paint()..color = const Color(0xFFE3E6EE);
    for (var y = 0; y * s < size.height; y++) {
      for (var x = 0; x * s < size.width; x++) {
        canvas.drawRect(Rect.fromLTWH(x * s, y * s, s, s), (x + y).isEven ? a : b);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
