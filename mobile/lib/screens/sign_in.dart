import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../api/api.dart';
import '../state/session.dart';
import '../theme.dart';
import '../widgets/ui.dart';

/// A full-bleed photo with the sign-in card rising over it.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _busy = false;
  bool _hidden = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Enter your email and password.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context.read<Session>().signIn(_email.text, _password.text);
      HapticFeedback.mediumImpact();
    } on ApiError catch (error) {
      HapticFeedback.heavyImpact();
      setState(() => _error = error.status == 401 || error.status == 422 ? 'That email and password do not match an account.' : error.message);
    } catch (error) {
      setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    const ink = Colors.white;
    const muted = Color(0xFFB7C0CC);
    return Scaffold(
      backgroundColor: Palette.dark.bg,
      resizeToAvoidBottomInset: true,
      body: Stack(children: [
        Positioned.fill(child: Image.asset('assets/hero.webp', fit: BoxFit.cover, alignment: const Alignment(0.2, 0))),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black.withValues(alpha: 0.35), Colors.black.withValues(alpha: 0.2), Palette.dark.bg.withValues(alpha: 0.96), Palette.dark.bg],
                stops: const [0, 0.3, 0.62, 1],
              ),
            ),
          ),
        ),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 26),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: size.height - MediaQuery.of(context).padding.vertical),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const SizedBox(height: 16),
                Row(children: [
                  Image.asset('assets/mark.png', width: 40, height: 40),
                  const SizedBox(width: 8),
                  const Text('SASA', style: TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                ]),
                AnimatedContainer(duration: const Duration(milliseconds: 250), height: MediaQuery.of(context).viewInsets.bottom > 0 ? 24 : size.height * 0.22),
                const Text('Every concern.\nEvery commitment.',
                    style: TextStyle(color: ink, fontSize: 38, fontWeight: FontWeight.w800, letterSpacing: -1.4, height: 1.05)),
                const SizedBox(height: 10),
                Text('Stakeholder Intelligence for the people in the field.',
                    style: Font.body.copyWith(color: muted, fontSize: 17)),
                const SizedBox(height: 30),
                _Field(
                  controller: _email,
                  placeholder: 'Work email',
                  keyboard: TextInputType.emailAddress,
                  action: TextInputAction.next,
                  onSubmitted: (_) => _passwordFocus.requestFocus(),
                  autofill: const [AutofillHints.email, AutofillHints.username],
                ),
                const SizedBox(height: 10),
                _Field(
                  controller: _password,
                  focus: _passwordFocus,
                  placeholder: 'Password',
                  obscure: _hidden,
                  action: TextInputAction.go,
                  onSubmitted: (_) => _signIn(),
                  autofill: const [AutofillHints.password],
                  suffix: CupertinoButton(
                    padding: const EdgeInsets.only(right: 12),
                    minimumSize: Size.zero,
                    onPressed: () => setState(() => _hidden = !_hidden),
                    child: Icon(_hidden ? CupertinoIcons.eye : CupertinoIcons.eye_slash, color: muted, size: 20, semanticLabel: _hidden ? 'Show password' : 'Hide password'),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Row(children: [
                    const Icon(CupertinoIcons.exclamationmark_circle_fill, size: 16, color: Color(0xFFFF7A70)),
                    const SizedBox(width: 6),
                    Expanded(child: Text(_error!, style: Font.subhead.copyWith(color: const Color(0xFFFF9A92)))),
                  ]),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: PaletteScope(palette: Palette.dark, child: PillButton(label: 'Sign in', onTap: _signIn, busy: _busy)),
                ),
                const SizedBox(height: 18),
                Center(
                  child: Text('Use the same account as the SASA website.\nYour administrator can reset a password.',
                      textAlign: TextAlign.center, style: Font.footnote.copyWith(color: muted)),
                ),
                const SizedBox(height: 24),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.placeholder,
    this.focus,
    this.obscure = false,
    this.keyboard,
    this.action,
    this.onSubmitted,
    this.suffix,
    this.autofill,
  });

  final TextEditingController controller;
  final String placeholder;
  final FocusNode? focus;
  final bool obscure;
  final TextInputType? keyboard;
  final TextInputAction? action;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffix;
  final Iterable<String>? autofill;

  @override
  Widget build(BuildContext context) => CupertinoTextField(
        controller: controller,
        focusNode: focus,
        placeholder: placeholder,
        obscureText: obscure,
        keyboardType: keyboard,
        textInputAction: action,
        onSubmitted: onSubmitted,
        autocorrect: false,
        autofillHints: autofill,
        suffix: suffix,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        style: Font.body.copyWith(color: Colors.white, fontSize: 17),
        placeholderStyle: Font.body.copyWith(color: const Color(0xFF8D97A6), fontSize: 17),
        cursorColor: const Color(0xFFEE8A45),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
      );
}
