import 'package:flutter/material.dart';
import '../data/mock.dart';
import '../nav.dart';
import '../theme.dart';
import '../widgets/art.dart';

class TemplatesScreen extends StatefulWidget {
  const TemplatesScreen({super.key});
  @override
  State<TemplatesScreen> createState() => _TemplatesScreenState();
}

class _TemplatesScreenState extends State<TemplatesScreen> {
  String _cat = 'Poster';
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final list = templates
        .where((t) => (_cat == 'All' || t.tags.contains(_cat)) && t.title.toLowerCase().contains(_q.toLowerCase()))
        .toList();
    return SafeArea(
      bottom: false,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: softShadow),
            child: TextField(
              onChanged: (v) => setState(() => _q = v),
              style: fig(18, w: FontWeight.w500),
              decoration: InputDecoration(
                hintText: 'Search templates…',
                hintStyle: fig(18, w: FontWeight.w500, c: C.gray),
                prefixIcon: const Icon(Icons.search, color: C.gray, size: 28),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 18),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 70,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final c = categories[i];
              final on = c == _cat;
              return GestureDetector(
                onTap: () => setState(() => _cat = c),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(color: on ? C.blue : Colors.transparent, borderRadius: BorderRadius.circular(24)),
                  child: Text(c, style: fig(17, w: FontWeight.w700, c: on ? Colors.white : C.ink)),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? Center(child: Text('No templates found', style: fig(17, w: FontWeight.w500, c: C.gray)))
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: .78),
                  itemCount: list.length,
                  itemBuilder: (_, i) => _TemplateCard(list[i]),
                ),
        ),
      ]),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  final TemplateItem t;
  const _TemplateCard(this.t);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openEditor(context, t.title),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), boxShadow: softShadow),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: SizedBox.expand(child: ThumbArt(t.thumb, card: true))),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(t.title, style: fig(17, w: FontWeight.w700, h: 1.2)),
              if (t.free) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(color: C.tint, borderRadius: BorderRadius.circular(14)),
                  child: Text('Free', style: fig(14, w: FontWeight.w700, c: C.blue)),
                ),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}
