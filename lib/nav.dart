import 'package:flutter/material.dart';
import 'screens/editor_screen.dart';
import 'screens/paywall_screen.dart';

void openEditor(BuildContext context, String title) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => EditorScreen(title: title)));
}

void openPaywall(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const PaywallScreen()));
}
