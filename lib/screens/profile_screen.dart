import 'package:flutter/material.dart';
import '../data/mock.dart';
import '../nav.dart';
import '../theme.dart';
import 'tool_sheets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Widget _row(IconData icon, String label, VoidCallback onTap, {Color? color}) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: softShadow),
          child: ListTile(
            onTap: onTap,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            leading: Icon(icon, color: color ?? C.blue),
            title: Text(label, style: fig(17, w: FontWeight.w700, c: color ?? C.ink)),
            trailing: Icon(Icons.chevron_right, color: color ?? C.gray),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 52, 20, 20),
        children: [
          Text('Profile', style: fig(36, w: FontWeight.w800)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26), boxShadow: softShadow),
            child: Row(children: [
              ValueListenableBuilder<String>(
                valueListenable: Session.name,
                builder: (_, n, __) => CircleAvatar(
                  radius: 30,
                  backgroundColor: C.blue,
                  child: Text(n.isEmpty ? 'A' : n[0].toUpperCase(), style: fig(26, w: FontWeight.w800, c: Colors.white)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  ValueListenableBuilder<String>(
                    valueListenable: Session.name,
                    builder: (_, n, __) => Text(n, style: fig(22, w: FontWeight.w800)),
                  ),
                  ValueListenableBuilder<String>(
                    valueListenable: Session.email,
                    builder: (_, e, __) => Text(e, style: fig(15, w: FontWeight.w500, c: C.gray)),
                  ),
                ]),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: C.tint, borderRadius: BorderRadius.circular(14)),
                child: Text('Pro', style: fig(14, w: FontWeight.w800, c: C.blue)),
              ),
            ]),
          ),
          const SizedBox(height: 18),
          _row(Icons.workspace_premium_outlined, 'Manage PosterMate Pro', () => openPaywall(context)),
          _row(Icons.work_outline, 'Brand Kit', () => showBrandSheet(context)),
          _row(Icons.help_outline, 'Help & support',
              () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Support would open here')))),
          _row(Icons.logout, 'Log out', () => Navigator.of(context).pushNamedAndRemoveUntil('/login', (r) => false), color: C.red),
        ],
      ),
    );
  }
}
