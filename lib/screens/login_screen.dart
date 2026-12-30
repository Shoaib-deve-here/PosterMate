import 'package:flutter/material.dart';
import '../data/mock.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _enter() {
    tabIndex.value = 0;
    Navigator.of(context).pushReplacementNamed('/home');
  }

  void _submit() {
    if (_email.text.trim().isEmpty || _pass.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter your email and password')));
      return;
    }
    Session.email.value = _email.text.trim();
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
            const SizedBox(height: 70),
            Image.asset('assets/images/logo_p.png', height: 110),
            const SizedBox(height: 56),
            PillField('Email', controller: _email, type: TextInputType.emailAddress),
            const SizedBox(height: 14),
            PillField('Password', controller: _pass, obscure: true),
            const SizedBox(height: 18),
            PillButton('Log in', height: 60, size: 20, onTap: _submit),
            const SizedBox(height: 56),
            SocialButton(icon: const GoogleG(), label: 'Continue with Google', onTap: _enter),
            const SizedBox(height: 12),
            SocialButton(icon: Image.asset('assets/images/apple.png', height: 26), label: 'Continue with Apple', onTap: _enter),
            const SizedBox(height: 12),
            SocialButton(
                icon: Image.asset('assets/images/facebook.png', height: 28),
                label: 'Continue with Facebook',
                onTap: _enter),
            const SizedBox(height: 26),
            AuthLink('New to PosterMate?', 'Sign up', onTap: () => Navigator.of(context).pushReplacementNamed('/signup')),
            const SizedBox(height: 30),
          ]),
        ),
      ),
    );
  }
}
