import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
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
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t), backgroundColor: ok ? Colors.green : Colors.redAccent));
  }

  Future<void> _saveUser(User u, String c, String n) async {
    final doc = FirebaseFirestore.instance.collection('users').doc(u.uid);
    if (!(await doc.get()).exists) {
      await doc.set({'uid': u.uid, 'name': n.isNotEmpty ? n : 'User', 'contact': c, 'createdAt': FieldValue.serverTimestamp()});
    }
  }

  Future<bool> _isDup(String c) async {
    final q = await FirebaseFirestore.instance.collection('users').where('contact', isEqualTo: c).get();
    return q.docs.isNotEmpty;
  }

  Future<void> _submit() async {
    final c = _contact.text.trim(), p = _pass.text.trim(), n = _name.text.trim();
    if (!_isLogin && n.length < 3) return _msg('بشپړ نوم ولیکئ');
    if (c.isEmpty) return _msg(_usePhone ? 'شمېره ولیکئ' : 'ایمیل ولیکئ');

    if (_usePhone) {
      String ph = c.replaceAll(RegExp(r'\s+|-'), '');
      if (RegExp(r'^07\d{8}$').hasMatch(ph)) ph = '+93${ph.substring(1)}';
      if (!RegExp(r'^\+\d{10,15}$').hasMatch(ph)) return _msg('شمېره سمه نه ده (0700123456)');
      setState(() => _loading = true);
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: ph,
        verificationCompleted: (cred) async {
          final uc = await FirebaseAuth.instance.signInWithCredential(cred);
          if (uc.user != null) await _saveUser(uc.user!, ph, n);
          if (mounted) widget.onLoginSuccess();
        },
        verificationFailed: (e) { if (mounted) setState(() => _loading = false); _msg('تېروتنه: ${e.message}'); },
        codeSent: (vid, _) { if (mounted) setState(() => _loading = false); _otpBox(vid, ph, n); },
        codeAutoRetrievalTimeout: (_) { if (mounted) setState(() => _loading = false); },
      );
      return;
    }

    if (!RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$').hasMatch(c)) return _msg('اصلي ایمیل ولیکئ');
    if (p.length < 6) return _msg('پاسورډ باید ۶+ توري وي');
    setState(() => _loading = true);
    try {
      if (_isLogin) {
        final u = await FirebaseAuth.instance.signInWithEmailAndPassword(email: c, password: p);
        await u.user?.reload();
        final cur = FirebaseAuth.instance.currentUser;
        if (cur != null && !cur.emailVerified) {
          await cur.sendEmailVerification();
          await FirebaseAuth.instance.signOut();
          return _msg('ایمیل تایید کړئ! خپل ایمیل وګورئ.');
        }
        if (cur != null && cur.emailVerified) { await _saveUser(cur, c, cur.displayName ?? ''); widget.onLoginSuccess(); }
      } else {
        if (await _isDup(c)) { setState(() => _loading = false); return _msg('دا ایمیل مخکې ثبت شوی دی!'); }
        final u = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: c, password: p);
        await u.user?.updateDisplayName(n);
        if (u.user != null) await _saveUser(u.user!, c, n);
        await u.user?.sendEmailVerification();
        await FirebaseAuth.instance.signOut();
        _msg('حساب جوړ شو! ایمیل تایید کړئ او بیا ننوځئ.', ok: true);
        setState(() => _isLogin = true);
      }
    } on FirebaseAuthException catch (e) {
      _msg(e.code == 'email-already-in-use' ? 'دا حساب مخکې جوړ شوی دی' : (e.message ?? 'تېروتنه'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _otpBox(String vid, String ph, String name) {
    final otp = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('SMS کوډ'),
        content: TextField(controller: otp, keyboardType: TextInputType.number, maxLength: 6),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('لغوه')),
          ElevatedButton(
            onPressed: () async {
              try {
                final cred = PhoneAuthProvider.credential(verificationId: vid, smsCode: otp.text.trim());
                final uc = await FirebaseAuth.instance.signInWithCredential(cred);
                if (uc.user != null) await _saveUser(uc.user!, ph, name);
                if (mounted) { Navigator.pop(ctx); widget.onLoginSuccess(); }
              } catch (_) { _msg('کوډ غلط دی!'); }
            },
            child: const Text('تایید'),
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
                      if (!_isLogin || _usePhone) TextField(controller: _name, decoration: InputDecoration(labelText: AppLanguage.t('full_name'))),
                      TextField(controller: _contact, keyboardType: _usePhone ? TextInputType.phone : TextInputType.emailAddress, decoration: InputDecoration(labelText: _usePhone ? AppLanguage.t('phone') : AppLanguage.t('email'))),
                      if (!_usePhone) TextField(controller: _pass, obscureText: _obscure, decoration: InputDecoration(labelText: AppLanguage.t('password'), suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _obscure = !_obscure)))),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _submit,
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0083B0), foregroundColor: Colors.white),
                          child: _loading ? const CircularProgressIndicator(color: Colors.white) : Text(_usePhone ? 'ننوتل / حساب جوړول' : (_isLogin ? AppLanguage.t('login_btn') : AppLanguage.t('signup_btn'))),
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
