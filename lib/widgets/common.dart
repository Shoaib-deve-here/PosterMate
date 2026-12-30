import 'package:flutter/material.dart';
import '../theme.dart';

class PillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool filled;
  final bool danger;
  final double height;
  final double size;
  final double hPad;
  final IconData? icon;
  const PillButton(this.label,
      {super.key, this.onTap, this.filled = true, this.danger = false, this.height = 56, this.size = 18, this.hPad = 22, this.icon});

  @override
  Widget build(BuildContext context) {
    final color = danger ? C.red : C.blue;
    final fg = filled ? Colors.white : color;
    final r = BorderRadius.circular(height / 2);
    return Opacity(
      opacity: onTap == null ? .55 : 1,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: filled ? buttonGradient : null,
          color: filled ? null : Colors.white,
          border: filled ? null : Border.all(color: color, width: 1.5),
          borderRadius: r,
          boxShadow: filled ? [BoxShadow(color: C.blue.withOpacity(.28), blurRadius: 18, offset: const Offset(0, 8))] : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: r,
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              child: Center(
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (icon != null) ...[Icon(icon, color: fg, size: size + 4), const SizedBox(width: 8)],
                  Text(label, maxLines: 1, style: fig(size, w: FontWeight.w700, c: fg)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;
  final double size;
  const CircleBtn(this.icon, {super.key, this.onTap, this.filled = false, this.size = 52});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? .4 : 1,
      child: Container(
        decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: filled ? null : softShadow),
        child: Material(
          color: filled ? C.blue : Colors.white,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(width: size, height: size, child: Icon(icon, color: filled ? Colors.white : C.ink, size: size * .46)),
          ),
        ),
      ),
    );
  }
}

class PillField extends StatelessWidget {
  final String hint;
  final TextEditingController? controller;
  final bool obscure;
  final TextInputType? type;
  final ValueChanged<String>? onChanged;
  const PillField(this.hint, {super.key, this.controller, this.obscure = false, this.type, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: type,
      onChanged: onChanged,
      style: fig(18, w: FontWeight.w500),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: fig(18, w: FontWeight.w500, c: C.gray),
        filled: true,
        fillColor: C.field,
        contentPadding: const EdgeInsets.symmetric(horizontal: 26, vertical: 19),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
      ),
    );
  }
}

class SocialButton extends StatelessWidget {
  final Widget icon;
  final String label;
  final VoidCallback onTap;
  const SocialButton({super.key, required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(16);
    return Container(
      height: 54,
      decoration: BoxDecoration(color: Colors.white, borderRadius: r, boxShadow: softShadow),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            icon,
            const SizedBox(width: 12),
            Text(label, style: fig(17, w: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }
}

class GoogleG extends StatelessWidget {
  const GoogleG({super.key});
  @override
  Widget build(BuildContext context) => Image.asset('assets/images/google.png', height: 26);
}

class AuthLink extends StatelessWidget {
  final String prefix;
  final String action;
  final VoidCallback onTap;
  const AuthLink(this.prefix, this.action, {super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text('$prefix ', style: fig(17, w: FontWeight.w500, c: C.gray)),
      GestureDetector(onTap: onTap, child: Text(action, style: fig(17, w: FontWeight.w800, c: C.blue))),
    ]);
  }
}

/// Segmented pill control. [blue] = export style, otherwise white selected pill.
class PillSegments extends StatelessWidget {
  final List<String> items;
  final int index;
  final ValueChanged<int> onChanged;
  final bool blue;
  const PillSegments({super.key, required this.items, required this.index, required this.onChanged, this.blue = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: C.field, borderRadius: BorderRadius.circular(30)),
      child: Row(children: [
        for (var i = 0; i < items.length; i++)
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: i == index ? (blue ? C.blue : Colors.white) : Colors.transparent, borderRadius: BorderRadius.circular(26)),
                child: Text(items[i],
                    style: fig(16, w: FontWeight.w700, c: i == index ? (blue ? Colors.white : C.blue) : C.ink)),
              ),
            ),
          ),
      ]),
    );
  }
}

Future<T?> showAppSheet<T>(BuildContext context,
    {required WidgetBuilder builder, bool full = false, Color color = Colors.white}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: full,
    backgroundColor: color,
    showDragHandle: !full,
    enableDrag: !full,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => full ? SizedBox(height: double.infinity, child: builder(ctx)) : builder(ctx),
  );
}
