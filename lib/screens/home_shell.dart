import 'package:flutter/material.dart';
import '../nav.dart';
import '../theme.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'projects_screen.dart';
import 'templates_screen.dart';

/// Selected tab: 0 Home, 1 Folders, 2 Templates, 3 Profile.
final tabIndex = ValueNotifier<int>(0);

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: tabIndex,
      builder: (context, i, _) => Scaffold(
        body: IndexedStack(index: i, children: const [HomeScreen(), ProjectsScreen(), TemplatesScreen(), ProfileScreen()]),
        bottomNavigationBar: _NavBar(index: i),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  final int index;
  const _NavBar({required this.index});

  Widget _item(IconData icon, int i) => Expanded(
        child: InkWell(
          onTap: () => tabIndex.value = i,
          child: SizedBox(height: 64, child: Icon(icon, size: 30, color: index == i ? C.blue : C.gray)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return SizedBox(
      height: 92 + bottom,
      child: Stack(children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 64 + bottom,
          child: Container(
            padding: EdgeInsets.only(bottom: bottom),
            decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFEDEFF5)))),
            child: Row(children: [
              _item(Icons.home_outlined, 0),
              _item(Icons.folder_outlined, 1),
              const Expanded(child: SizedBox()),
              _item(Icons.grid_view_outlined, 2),
              _item(Icons.person_outline, 3),
            ]),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Center(
            child: GestureDetector(
              onTap: () => openEditor(context, 'Untitled design'),
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: buttonGradient,
                  boxShadow: [BoxShadow(color: C.blue.withOpacity(.35), blurRadius: 20, offset: const Offset(0, 8))],
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 36),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
