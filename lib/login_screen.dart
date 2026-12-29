import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'aqua_globe_icon.dart';
import 'app_language.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  final VoidCallback onLanguageChanged;
  const LoginScreen({super.key, required this.onLoginSuccess, required this.onLanguageChanged});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLogin = true, _usePhone = false, _obscure = true, _loading = false;
  final _name = TextEditingController(), _contact = TextEditingController(), _pass = TextEditingController();

  void _msg(String t, {bool ok = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t), backgroundColor: ok ? Colors.green : Colors.red));
  }

  Future<void> _submit() async {
    final c = _contact.text.trim(), p = _pass.text.trim(), n = _name.text.trim();
    if (!_isLogin && n.length < 3) return _msg('Enter full name');
    if (c.isEmpty) return _msg(_usePhone ? 'Enter phone number' : 'Enter email');
    if (_usePhone) {
      String ph = c.replaceAll(RegExp(r'\s+|-'), '');
      if (RegExp(r'^07\d{8}$').hasMatch(ph)) ph = '+93${ph.substring(1)}';
      if (!RegExp(r'^\+\d{10,15}$').hasMatch(ph)) return _msg('Invalid phone! Use 0700123456');
      setState(() => _loading = true);
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: ph,
        verificationCompleted: (cred) async {
          await FirebaseAuth.instance.signInWithCredential(cred);
          if (mounted) widget.onLoginSuccess();
        },
        verificationFailed: (e) {
          if (mounted) setState(() => _loading = false);
          _msg('Phone error: ${e.message}');
        },
        codeSent: (vid, _) {
          if (mounted) setState(() => _loading = false);
          _otpBox(vid);
        },
        codeAutoRetrievalTimeout: (_) {
          if (mounted) setState(() => _loading = false);
        },
      );
      return;
    }
    if (!RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$').hasMatch(c)) return _msg('Invalid email!');
    if (p.length < 6) return _msg('Password must be 6+ chars');
    setState(() => _loading = true);
    try {
      if (_isLogin) {
        final u = await FirebaseAuth.instance.signInWithEmailAndPassword(email: c, password: p);
        await u.user?.reload();
        final cur = FirebaseAuth.instance.currentUser;
        if (cur != null && !cur.emailVerified) {
          await cur.sendEmailVerification();
          await FirebaseAuth.instance.signOut();
          return _msg('Email not verified! Check inbox for link.');
        }
        if (cur != null && cur.emailVerified) widget.onLoginSuccess();
      } else {
        final u = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: c, password: p);
        await u.user?.updateDisplayName(n);
        await u.user?.sendEmailVerification();
        await FirebaseAuth.instance.signOut();
        _msg('Account created! Verify email link then login.', ok: true);
        setState(() => _isLogin = true);
      }
    } on FirebaseAuthException catch (e) {
      _msg(e.message ?? 'Auth failed');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _otpBox(String vid) {
    final otp = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('SMS Code'),
        content: TextField(controller: otp, keyboardType: TextInputType.number, maxLength: 6),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              try {
                final cred = PhoneAuthProvider.credential(verificationId: vid, smsCode: otp.text.trim());
                await FirebaseAuth.instance.signInWithCredential(cred);
                if (mounted) { Navigator.pop(ctx); widget.onLoginSuccess(); }
              } catch (_) { _msg('Wrong code!'); }
            },
            child: const Text('Verify'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = (AppLanguage.languageNames[AppLanguage.currentLang] ?? 'Pashto').split(' ').first;
    return Directionality(
      textDirection: AppLanguage.textDirection,
      child: Scaffold(
        backgroundColor: const Color(0xFFE0F7FA),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.topEnd,
                        child: ActionChip(
                          label: Text(lang),
                          onPressed: () => showModalBottomSheet(
                            context: context,
                            builder: (ctx) => ListView(
                              shrinkWrap: true,
                              children: AppLanguage.languageNames.entries.map((e) => ListTile(
                                title: Text(e.value),
                                onTap: () { setState(() => AppLanguage.currentLang = e.key); widget.onLanguageChanged(); Navigator.pop(ctx); },
                              )).toList(),
                            ),
                          ),
                        ),
                      ),
                      const AquaGlobeIcon(size: 60),
                      const Text('One World', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF005C97))),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: ElevatedButton(onPressed: () => setState(() => _usePhone = false), style: ElevatedButton.styleFrom(backgroundColor: !_usePhone ? const Color(0xFF0083B0) : Colors.grey[200], foregroundColor: !_usePhone ? Colors.white : Colors.black), child: Text(AppLanguage.t('email')))),
                          const SizedBox(width: 8),
                          Expanded(child: ElevatedButton(onPressed: () => setState(() => _usePhone = true), style: ElevatedButton.styleFrom(backgroundColor: _usePhone ? const Color(0xFF0083B0) : Colors.grey[200], foregroundColor: _usePhone ? Colors.white : Colors.black), child: Text(AppLanguage.t('phone')))),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (!_isLogin) TextField(controller: _name, decoration: InputDecoration(labelText: AppLanguage.t('full_name'))),
                      TextField(controller: _contact, keyboardType: _usePhone ? TextInputType.phone : TextInputType.emailAddress, decoration: InputDecoration(labelText: _usePhone ? AppLanguage.t('phone') : AppLanguage.t('email'))),
                      if (!_usePhone) TextField(controller: _pass, obscureText: _obscure, decoration: InputDecoration(labelText: AppLanguage.t('password'), suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _obscure = !_obscure)))),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _submit,
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0083B0), foregroundColor: Colors.white),
                          child: _loading ? const CircularProgressIndicator(color: Colors.white) : Text(_isLogin ? AppLanguage.t('login_btn') : AppLanguage.t('signup_btn')),
                        ),
                      ),
                      if (!_usePhone) TextButton(onPressed: () => setState(() => _isLogin = !_isLogin), child: Text(_isLogin ? AppLanguage.t('no_account') : AppLanguage.t('have_account'))),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
