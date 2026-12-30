import 'package:flutter/material.dart';
import '../data/mock.dart';
import '../nav.dart';
import '../theme.dart';
import '../widgets/art.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});
  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final List<Project> _items = seedProjects();

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _rename(Project p) async {
    final c = TextEditingController(text: p.title);
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Rename project', style: fig(20, w: FontWeight.w800)),
        content: TextField(controller: c, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    c.dispose();
    if (v != null && v.isNotEmpty) setState(() => p.title = v);
  }

  void _action(String a, Project p) {
    switch (a) {
      case 'open':
        openEditor(context, p.title);
      case 'rename':
        _rename(p);
      case 'dup':
        setState(() => _items.insert(_items.indexOf(p) + 1, Project('${p.title} copy', p.thumb, 'Updated just now')));
      case 'del':
        final i = _items.indexOf(p);
        setState(() => _items.remove(p));
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(
            content: const Text('Project deleted'),
            action: SnackBarAction(label: 'Undo', textColor: C.blueLight, onPressed: () => setState(() => _items.insert(i, p))),
          ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 52, 16, 20),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 18),
            child: Text('My Projects', style: fig(36, w: FontWeight.w800)),
          ),
          if (_items.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 80),
              child: Center(child: Text('No projects yet. Tap + to start one.', style: fig(17, w: FontWeight.w500, c: C.gray))),
            ),
          for (final p in _items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: softShadow),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => openEditor(context, p.title),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 8, 18),
                      child: Row(children: [
                        ThumbTile(p.thumb, size: 56),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(p.title, style: fig(18, w: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 2),
                            Text(p.updated, style: fig(16, w: FontWeight.w500, c: C.gray)),
                          ]),
                        ),
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert, color: C.ink),
                          color: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          onSelected: (a) => _action(a, p),
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'open', child: Text('Open')),
                            PopupMenuItem(value: 'rename', child: Text('Rename')),
                            PopupMenuItem(value: 'dup', child: Text('Duplicate')),
                            PopupMenuItem(value: 'del', child: Text('Delete')),
                          ],
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
