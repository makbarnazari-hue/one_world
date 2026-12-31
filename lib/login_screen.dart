import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'app_language.dart';
import 'aqua_globe_icon.dart';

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
  bool _showForm = false;
  bool _isLogin = true;
  bool _usePhone = false;
  bool _obscure = true;
  bool _loading = false;

  final _name = TextEditingController();
  final _contact = TextEditingController();
  final _pass = TextEditingController();

  static const _primaryBlue = Color(0xFF0077E6);
  static const _darkBlue = Color(0xFF004E9A);
  static const _lightBg = Color(0xFFF3F8FF);

  void _snd() {
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.lightImpact();
  }

  void _msg(String t, {bool ok = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t),
        backgroundColor: ok ? const Color(0xFF00A884) : Colors.redAccent,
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
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('SMS Verification Code', style: TextStyle(color: _darkBlue, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: otp,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: InputDecoration(
            hintText: '6-digit code',
            filled: true,
            fillColor: _lightBg,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _primaryBlue, foregroundColor: Colors.white),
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

  Widget _langChip(String lang) {
    return ActionChip(
      backgroundColor: Colors.white,
      side: const BorderSide(color: _primaryBlue),
      avatar: const Icon(Icons.language, size: 18, color: _primaryBlue),
      label: Text(lang, style: const TextStyle(color: _darkBlue, fontWeight: FontWeight.w600)),
      onPressed: () {
        _snd();
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          builder: (ctx) => ListView(
            shrinkWrap: true,
            children: AppLanguage.languageNames.entries.map((e) => ListTile(
              title: Text(e.value, style: const TextStyle(color: _darkBlue, fontWeight: FontWeight.w500)),
              onTap: () {
                _snd();
                setState(() => AppLanguage.currentLang = e.key);
                AppLanguage.langNotifier.value = e.key;
                widget.onLanguageChanged();
                Navigator.pop(ctx);
              },
            )).toList(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = (AppLanguage.languageNames[AppLanguage.currentLang] ?? 'Pashto').split(' ').first;
    return Directionality(
      textDirection: AppLanguage.textDirection,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFD6EAFF), Colors.white, Color(0xFFEBF4FF)],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (_showForm)
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios_new, color: _darkBlue),
                            onPressed: () { _snd(); setState(() => _showForm = false); },
                          )
                        else
                          const SizedBox(width: 40),
                        _langChip(lang),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [BoxShadow(color: _primaryBlue.withValues(alpha: 0.25), blurRadius: 30, spreadRadius: 4)],
                      ),
                      child: const AquaGlobeIcon(size: 130),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'ONE WORLD',
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 1.5, color: _darkBlue),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'One World – One Family',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF3A6EA5)),
                    ),
                    const SizedBox(height: 30),
                    if (!_showForm) ...[
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: () { _snd(); setState(() { _showForm = true; _isLogin = false; }); },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryBlue,
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shadowColor: _primaryBlue.withValues(alpha: 0.4),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Get Started', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_ios, size: 18),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton(
                          onPressed: () { _snd(); setState(() { _showForm = true; _isLogin = true; }); },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: _primaryBlue, width: 1.5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                          child: const Text('Login', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _darkBlue)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: () { _snd(); setState(() { _showForm = true; _isLogin = false; }); },
                            child: const Text('Create Account', style: TextStyle(color: _primaryBlue, fontWeight: FontWeight.w600)),
                          ),
                          const Text('  |  ', style: TextStyle(color: Colors.grey)),
                          const Text('About Us', style: TextStyle(color: Color(0xFF3A6EA5), fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [BoxShadow(color: _primaryBlue.withValues(alpha: 0.1), blurRadius: 20)],
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(color: _lightBg, borderRadius: BorderRadius.circular(14)),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () { _snd(); setState(() => _usePhone = false); },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 10),
                                        decoration: BoxDecoration(color: !_usePhone ? _primaryBlue : Colors.transparent, borderRadius: BorderRadius.circular(10)),
                                        alignment: Alignment.center,
                                        child: Text('Email', style: TextStyle(color: !_usePhone ? Colors.white : _darkBlue, fontWeight: FontWeight.bold)),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () { _snd(); setState(() => _usePhone = true); },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 10),
                                        decoration: BoxDecoration(color: _usePhone ? _primaryBlue : Colors.transparent, borderRadius: BorderRadius.circular(10)),
                                        alignment: Alignment.center,
                                        child: Text('Phone', style: TextStyle(color: _usePhone ? Colors.white : _darkBlue, fontWeight: FontWeight.bold)),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            if (!_isLogin || _usePhone) ...[
                              TextField(
                                controller: _name,
                                decoration: InputDecoration(
                                  hintText: 'Full Name',
                                  filled: true,
                                  fillColor: _lightBg,
                                  prefixIcon: const Icon(Icons.person_outline, color: _primaryBlue),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            TextField(
                              controller: _contact,
                              keyboardType: _usePhone ? TextInputType.phone : TextInputType.emailAddress,
                              decoration: InputDecoration(
                                hintText: _usePhone ? '0700123456' : 'example@gmail.com',
                                filled: true,
                                fillColor: _lightBg,
                                prefixIcon: Icon(_usePhone ? Icons.phone : Icons.email_outlined, color: _primaryBlue),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (!_usePhone) ...[
                              TextField(
                                controller: _pass,
                                obscureText: _obscure,
                                decoration: InputDecoration(
                                  hintText: 'Password',
                                  filled: true,
                                  fillColor: _lightBg,
                                  prefixIcon: const Icon(Icons.lock_outline, color: _primaryBlue),
                                  suffixIcon: IconButton(
                                    icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                                    onPressed: () { _snd(); setState(() => _obscure = !_obscure); },
                                  ),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: _loading ? null : _submit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _primaryBlue,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                child: _loading
                                    ? const CircularProgressIndicator(color: Colors.white)
                                    : Text(_usePhone ? 'CONTINUE' : (_isLogin ? 'LOGIN' : 'CREATE ACCOUNT'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              ),
                            ),
                            if (!_usePhone) ...[
                              const SizedBox(height: 10),
                              TextButton(
                                onPressed: () { _snd(); setState(() => _isLogin = !_isLogin); },
                                child: Text(
                                  _isLogin ? 'Create New Account' : 'Already have an account? Login',
                                  style: const TextStyle(color: _primaryBlue, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
