import 'package:flutter/material.dart';
import '../data/mock.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _pwError = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _enter() {
    tabIndex.value = 0;
    Navigator.of(context).pushReplacementNamed('/home');
  }

  void _submit() {
    if (_pass.text.length < 8) {
      setState(() => _pwError = true);
      return;
    }
    final n = _name.text.trim();
    if (n.isNotEmpty) Session.name.value = n.split(' ').first;
    if (_email.text.trim().isNotEmpty) Session.email.value = _email.text.trim();
    _enter();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(children: [
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).pushReplacementNamed('/login'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text('‹ Back', style: fig(18, w: FontWeight.w700, c: C.gray)),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Image.asset('assets/images/logo_p.png', height: 80),
            const SizedBox(height: 28),
            Text('Create account', style: fig(36, w: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('It takes less than a minute', style: fig(18, w: FontWeight.w500, c: C.gray)),
            const SizedBox(height: 24),
            PillField('Name', controller: _name),
            const SizedBox(height: 14),
            PillField('Email', controller: _email, type: TextInputType.emailAddress),
            const SizedBox(height: 14),
            PillField('Password', controller: _pass, obscure: true, onChanged: (_) {
              if (_pwError) setState(() => _pwError = _pass.text.length < 8);
            }),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Text('Use 8 or more characters', style: fig(15, w: FontWeight.w500, c: _pwError ? C.red : C.gray)),
              ),
            ),
            const SizedBox(height: 16),
            PillButton('Create account', height: 60, size: 20, onTap: _submit),
            const SizedBox(height: 18),
            SocialButton(icon: const GoogleG(), label: 'Continue with Google', onTap: _enter),
            const SizedBox(height: 12),
            SocialButton(icon: Image.asset('assets/images/apple.png', height: 26), label: 'Continue with Apple', onTap: _enter),
            const SizedBox(height: 22),
            AuthLink('Already have an account?', 'Log in', onTap: () => Navigator.of(context).pushReplacementNamed('/login')),
            const SizedBox(height: 30),
          ]),
        ),
      ),
    );
  }
}
