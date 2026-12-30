import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/common.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});
  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  bool _yearly = false;
  static const _features = ['Unlimited downloads', 'Premium templates', 'AI design assistant', 'Priority support', 'No watermark'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          child: Column(children: [
            Align(alignment: Alignment.centerLeft, child: CircleBtn(Icons.close_rounded, size: 44, onTap: () => Navigator.pop(context))),
            const SizedBox(height: 36),
            Text('Upgrade to\nPosterMate Pro', textAlign: TextAlign.center, style: fig(38, w: FontWeight.w800, h: 1.1)),
            const SizedBox(height: 14),
            Text('Get full access to all features', style: fig(18, w: FontWeight.w500)),
            const SizedBox(height: 28),
            Container(
              height: 68,
              decoration: BoxDecoration(color: C.field, borderRadius: BorderRadius.circular(34)),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('Monthly', style: fig(18, w: FontWeight.w700)),
                const SizedBox(width: 14),
                Switch(value: _yearly, onChanged: (v) => setState(() => _yearly = v)),
                const SizedBox(width: 14),
                Text('Save 20%', style: fig(18, w: FontWeight.w700)),
              ]),
            ),
            const SizedBox(height: 10),
            Text(_yearly ? r'$7.99 / month, billed $95.90 yearly' : r'$9.99 / month',
                style: fig(16, w: FontWeight.w600, c: C.gray)),
            const SizedBox(height: 28),
            for (final f in _features)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 0, 22),
                child: Row(children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(color: C.blue, shape: BoxShape.circle),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 16),
                  Text(f, style: fig(20, w: FontWeight.w600)),
                ]),
              ),
            const Spacer(),
            PillButton('Start free trial', height: 62, size: 20, onTap: () {
              final m = ScaffoldMessenger.of(context);
              Navigator.pop(context);
              m.showSnackBar(const SnackBar(content: Text('Free trial started')));
            }),
          ]),
        ),
      ),
    );
  }
}
