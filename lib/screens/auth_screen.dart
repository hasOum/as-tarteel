import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../theme.dart';
import '../widgets/gradients.dart';
import '../widgets/language_switch.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _signUp = false;
  bool _busy = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  String _message(Object e, AppLocalizations t) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'weak-password':
          return t.errorWeakPassword;
        case 'email-already-in-use':
          return t.errorEmailInUse;
        case 'invalid-email':
          return t.errorInvalidEmail;
        case 'wrong-password':
        case 'user-not-found':
        case 'invalid-credential':
          return t.errorCredentials;
        case 'popup-closed-by-user':
        case 'web-context-canceled':
        case 'canceled':
          return '';
      }
    }
    return t.errorGeneric;
  }

  Future<void> _run(Future<void> Function() f) async {
    final t = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await f();
    } catch (e) {
      final m = _message(e, t);
      if (mounted) setState(() => _error = m.isEmpty ? null : m);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final auth = FirebaseAuth.instance;
    await _run(() async {
      if (_signUp) {
        final cred = await auth.createUserWithEmailAndPassword(email: _email.text.trim(), password: _pass.text);
        if (_name.text.trim().isNotEmpty) await cred.user?.updateDisplayName(_name.text.trim());
      } else {
        await auth.signInWithEmailAndPassword(email: _email.text.trim(), password: _pass.text);
      }
    });
  }

  Future<void> _google() => _run(() async {
        final provider = GoogleAuthProvider()..addScope('email');
        if (kIsWeb) {
          await FirebaseAuth.instance.signInWithPopup(provider);
        } else {
          await FirebaseAuth.instance.signInWithProvider(provider);
        }
      });

  Future<void> _reset() async {
    final t = AppLocalizations.of(context);
    if (_email.text.trim().isEmpty) {
      setState(() => _error = t.errorInvalidEmail);
      return;
    }
    await _run(() async {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: _email.text.trim());
      if (mounted) setState(() => _info = t.resetSent);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: GradientBody(child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            decoration: const BoxDecoration(gradient: AppGradients.deep),
            padding: EdgeInsets.fromLTRB(24, MediaQuery.paddingOf(context).top + 18, 24, 34),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Align(alignment: AlignmentDirectional.centerEnd, child: LanguageSwitch(onDark: true)),
              const SizedBox(height: 18),
              const Text('الترتيل', style: TextStyle(fontFamily: 'AmiriQuran', fontSize: 44, color: AppColors.onBlue, height: 1.3)),
              const Text('As Tarteel', style: TextStyle(color: AppColors.onBlue, fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(t.tagline, style: const TextStyle(color: AppColors.onBlueMuted, fontSize: 16)),
            ]),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Form(
                  key: _form,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(_signUp ? t.signUp : t.signIn, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 16),
                    if (_signUp) ...[
                      TextFormField(
                        controller: _name,
                        decoration: InputDecoration(labelText: t.name),
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _email,
                      decoration: InputDecoration(labelText: t.email),
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      validator: (v) => (v == null || !v.contains('@')) ? t.errorInvalidEmail : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _pass,
                      decoration: InputDecoration(labelText: t.password),
                      obscureText: true,
                      textDirection: TextDirection.ltr,
                      autofillHints: [_signUp ? AutofillHints.newPassword : AutofillHints.password],
                      onFieldSubmitted: (_) => _submit(),
                      validator: (v) => (v == null || v.length < 6) ? t.errorWeakPassword : null,
                    ),
                    if (!_signUp)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(onPressed: _busy ? null : _reset, child: Text(t.forgotPassword)),
                      ),
                    if (_error != null) ...[
                      const SizedBox(height: 6),
                      Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                    ],
                    if (_info != null) ...[
                      const SizedBox(height: 6),
                      Text(_info!, style: TextStyle(color: theme.colorScheme.primary)),
                    ],
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                          : Text(_signUp ? t.signUp : t.signIn),
                    ),
                    const SizedBox(height: 14),
                    Row(children: [
                      const Expanded(child: Divider()),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(t.orDivider)),
                      const Expanded(child: Divider()),
                    ]),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _google,
                      icon: const Text('G', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: Color(0xFF4285F4))),
                      label: Text(t.continueWithGoogle),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: _busy ? null : () => setState(() {
                        _signUp = !_signUp;
                        _error = null;
                        _info = null;
                      }),
                      child: Text(_signUp ? t.haveAccount : t.noAccount),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ],
      )),
    );
  }
}
