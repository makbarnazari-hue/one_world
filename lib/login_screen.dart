import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'app_language.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  final VoidCallback onLanguageChanged;
  const LoginScreen({
    super.key,
    required this.onLoginSuccess,
    required this.onLanguageChanged,
  });
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLogin = true;
  bool _usePhone = false;
  bool _obscure = true;
  bool _loading = false;

  final _name = TextEditingController();
  final _contact = TextEditingController();
  final _pass = TextEditingController();

  static const _bg = Color(0xFF0D0D0D);
  static const _card = Color(0xFF1A1710);
  static const _gold = Color(0xFFD4AF37);
  static const _goldL = Color(0xFFF3D066);

  void _snd() {
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.lightImpact();
  }

  void _msg(String t, {bool ok = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t),
        backgroundColor: ok ? Colors.green : Colors.redAccent,
      ),
    );
  }

  Future<void> _save(User u, String c, String n) async {
    final d = FirebaseFirestore.instance.collection('users').doc(u.uid);
    if (!(await d.get()).exists) {
      await d.set({
        'uid': u.uid,
        'name': n.isNotEmpty ? n : 'One World User',
        'contact': c,
        'isOnline': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> _submit() async {
    _snd();
    final c = _contact.text.trim();
    final p = _pass.text.trim();
    final n = _name.text.trim();

    if (!_isLogin && n.length < 3) return _msg('Full Name is required');
    if (c.isEmpty) return _msg(_usePhone ? 'Enter Phone Number' : 'Enter Original Email');

    if (_usePhone) {
      String ph = c.replaceAll(RegExp(r'\s+|-'), '');
      if (RegExp(r'^07\d{8}$').hasMatch(ph)) ph = '+93${ph.substring(1)}';
      if (!RegExp(r'^\+\d{10,15}$').hasMatch(ph)) return _msg('Invalid Phone (0700123456)');
      setState(() => _loading = true);
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: ph,
        verificationCompleted: (cr) async {
          final uc = await FirebaseAuth.instance.signInWithCredential(cr);
          if (uc.user != null) await _save(uc.user!, ph, n);
          if (mounted) widget.onLoginSuccess();
        },
        verificationFailed: (e) {
          if (mounted) setState(() => _loading = false);
          _msg('${e.message}');
        },
        codeSent: (vid, _) {
          if (mounted) setState(() => _loading = false);
          _otp(vid, ph, n);
        },
        codeAutoRetrievalTimeout: (_) {
          if (mounted) setState(() => _loading = false);
        },
      );
      return;
    }

    if (!RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$').hasMatch(c)) {
      return _msg('Enter valid original email');
    }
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
          return _msg('Verify your original email first!');
        }
        if (cur != null) {
          await _save(cur, c, cur.displayName ?? '');
          widget.onLoginSuccess();
        }
      } else {
        final q = await FirebaseFirestore.instance.collection('users').where('contact', isEqualTo: c).get();
        if (q.docs.isNotEmpty) {
          setState(() => _loading = false);
          return _msg('Account already exists!');
        }
        final u = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: c, password: p);
        await u.user?.updateDisplayName(n);
        if (u.user != null) await _save(u.user!, c, n);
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

  void _otp(String vid, String ph, String name) {
    final otp = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _card,
        title: const Text('SMS Code', style: TextStyle(color: _gold)),
        content: TextField(
          controller: otp,
          style: const TextStyle(color: Colors.white),
          keyboardType: TextInputType.number,
          maxLength: 6,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black),
            onPressed: () async {
              try {
                final uc = await FirebaseAuth.instance.signInWithCredential(
                  PhoneAuthProvider.credential(verificationId: vid, smsCode: otp.text.trim()),
                );
                if (uc.user != null) await _save(uc.user!, ph, name);
                if (mounted) {
                  Navigator.pop(ctx);
                  widget.onLoginSuccess();
                }
              } catch (_) {
                _msg('Wrong code!');
              }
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
        backgroundColor: _bg,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: ActionChip(
                      backgroundColor: _card,
                      side: const BorderSide(color: _gold),
                      label: Text(lang, style: const TextStyle(color: _gold)),
                      onPressed: () {
                        _snd();
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: _card,
                          builder: (ctx) => ListView(
                            shrinkWrap: true,
                            children: AppLanguage.languageNames.entries
                                .map(
                                  (e) => ListTile(
                                    title: Text(e.value, style: const TextStyle(color: Colors.white)),
                                    onTap: () {
                                      _snd();
                                      setState(() => AppLanguage.currentLang = e.key);
                                      AppLanguage.langNotifier.value = e.key;
                                      widget.onLanguageChanged();
                                      Navigator.pop(ctx);
                                    },
                                  ),
                                )
                                .toList(),
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: _gold.withOpacity(0.35), blurRadius: 30)],
                      gradient: const LinearGradient(colors: [_goldL, _gold]),
                    ),
                    child: const Icon(Icons.public, size: 70, color: _bg),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'ONE WORLD',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 2, color: _gold),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _gold.withOpacity(0.4)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () { _snd(); setState(() => _usePhone = false); },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(color: !_usePhone ? _gold : Colors.transparent, borderRadius: BorderRadius.circular(10)),
                              alignment: Alignment.center,
                              child: Text('Email', style: TextStyle(color: !_usePhone ? Colors.black : _gold, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () { _snd(); setState(() => _usePhone = true); },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(color: _usePhone ? _gold : Colors.transparent, borderRadius: BorderRadius.circular(10)),
                              alignment: Alignment.center,
                              child: Text('Phone', style: TextStyle(color: _usePhone ? Colors.black : _gold, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!_isLogin || _usePhone) ...[
                    TextField(
                      controller: _name,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Full Name',
                        hintStyle: const TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: const Color(0xFF1E1E1E),
                        prefixIcon: const Icon(Icons.person_outline, color: _gold),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: _contact,
                    style: const TextStyle(color: Colors.white),
                    keyboardType: _usePhone ? TextInputType.phone : TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: _usePhone ? '0700123456' : 'example@gmail.com',
                      hintStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: const Color(0xFF1E1E1E),
                      prefixIcon: Icon(_usePhone ? Icons.phone : Icons.email_outlined, color: _gold),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (!_usePhone) ...[
                    TextField(
                      controller: _pass,
                      obscureText: _obscure,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: '••••••••',
                        hintStyle: const TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: const Color(0xFF1E1E1E),
                        prefixIcon: const Icon(Icons.lock_outline, color: _gold),
                        suffixIcon: IconButton(
                          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: Colors.white70),
                          onPressed: () { _snd(); setState(() => _obscure = !_obscure); },
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                  Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: const LinearGradient(colors: [_goldL, _gold]),
                    ),
                    child: ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.black,
                      ),
                      child: _loading
                          ? const CircularProgressIndicator(color: Colors.black)
                          : Text(_usePhone ? 'CONTINUE' : (_isLogin ? 'LOGIN' : 'CREATE ACCOUNT'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text('Verify original email to access', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  const SizedBox(height: 16),
                  if (!_usePhone)
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () { _snd(); setState(() => _isLogin = !_isLogin); },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: _gold),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(
                          _isLogin ? 'Create New Account' : 'Already have an account? Login',
                          style: const TextStyle(color: _gold, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
