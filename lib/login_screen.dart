import 'package:flutter/material.dart';
import 'aqua_globe_icon.dart';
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
  bool _obscurePassword = true;

  void _pickLanguage() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: AppLanguage.languageNames.entries.map((e) {
          return ListTile(
            leading: const Icon(Icons.language, color: Color(0xFF0083B0)),
            title: Text(e.value),
            trailing: AppLanguage.currentLang == e.key
                ? const Icon(Icons.check_circle, color: Color(0xFF00B4DB))
                : null,
            onTap: () {
              setState(() => AppLanguage.currentLang = e.key);
              widget.onLanguageChanged();
              Navigator.pop(ctx);
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTab(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF0083B0) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : const Color(0xFF005C97),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputStyle(String label, IconData icon, {Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF0083B0)),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF2F9FC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: AppLanguage.textDirection,
      child: Scaffold(
        backgroundColor: const Color(0xFFE0F7FA),
        body: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: ActionChip(
                    avatar: const Icon(Icons.language, size: 18, color: Color(0xFF0083B0)),
                    label: Text(AppLanguage.languageNames[AppLanguage.currentLang]!.split(' ')[0]),
                    backgroundColor: Colors.white,
                    onPressed: _pickLanguage,
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Card(
                      elevation: 6,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const AquaGlobeIcon(size: 65),
                            const SizedBox(height: 10),
                            const Text(
                              'One World',
                              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF005C97)),
                            ),
                            Text(
                              _isLogin ? AppLanguage.t('login_title') : AppLanguage.t('signup_title'),
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE0F7FA),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  _buildTab(AppLanguage.t('email'), !_usePhone, () => setState(() => _usePhone = false)),
                                  _buildTab(AppLanguage.t('phone'), _usePhone, () => setState(() => _usePhone = true)),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (!_isLogin) ...[
                              TextField(decoration: _inputStyle(AppLanguage.t('full_name'), Icons.person_outline)),
                              const SizedBox(height: 12),
                            ],
                            TextField(
                              keyboardType: _usePhone ? TextInputType.phone : TextInputType.emailAddress,
                              decoration: _inputStyle(
                                _usePhone ? AppLanguage.t('phone') : AppLanguage.t('email'),
                                _usePhone ? Icons.phone_android : Icons.email_outlined,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              obscureText: _obscurePassword,
                              decoration: _inputStyle(
                                AppLanguage.t('password'),
                                Icons.lock_outline,
                                suffix: IconButton(
                                  icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: widget.onLoginSuccess,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0083B0),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                child: Text(
                                  _isLogin ? AppLanguage.t('login_btn') : AppLanguage.t('signup_btn'),
                                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => setState(() => _isLogin = !_isLogin),
                              child: Text(_isLogin ? AppLanguage.t('no_account') : AppLanguage.t('have_account')),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
