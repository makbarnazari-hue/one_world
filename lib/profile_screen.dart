import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'app_language.dart';

class ProfileScreen extends StatelessWidget {
  final VoidCallback onLogout;

  const ProfileScreen({super.key, required this.onLogout});

  String _localizedName() {
    switch (AppLanguage.currentLang) {
      case 'ps':
      case 'fa':
      case 'ar':
      case 'ur':
        return 'محمد اکبر نظري';
      case 'zh':
        return '穆罕默德·阿克巴尔·纳扎里';
      default:
        return 'Mohammad Akbar Nazari';
    }
  }

  String _localizedSubtitle() {
    switch (AppLanguage.currentLang) {
      case 'ps':
        return 'د One World بنسټګر او کاروونکی';
      case 'fa':
        return 'بنیان‌گذار و کاربر One World';
      case 'ar':
        return 'مؤسس ومستخدم One World';
      case 'ur':
        return 'One World کے بانی اور صارف';
      case 'tr':
        return 'One World Kurucusu ve Kullanıcısı';
      case 'de':
        return 'Gründer und Nutzer von One World';
      case 'fr':
        return 'Fondateur et utilisateur de One World';
      case 'es':
        return 'Fundador y usuario de One World';
      case 'zh':
        return 'One World 创始人兼用户';
      default:
        return 'Founder & User of One World';
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final hasCustomName = user?.displayName != null && user!.displayName!.trim().isNotEmpty;
    final displayName = hasCustomName ? user.displayName! : _localizedName();

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 45,
                  backgroundColor: Color(0xFF0A66C2),
                  child: Icon(Icons.person, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  displayName,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                if (user?.email != null && user!.email!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(user.email!, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                ],
                const SizedBox(height: 4),
                Text(
                  _localizedSubtitle(),
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStat('12', AppLanguage.t('posts_count')),
                    _buildStat('340', AppLanguage.t('friends_count')),
                    _buildStat('4', AppLanguage.t('groups')),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.edit, color: Color(0xFF0A66C2)),
                title: Text(AppLanguage.t('edit_profile')),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {},
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.storefront, color: Colors.green),
                title: Text(AppLanguage.t('my_ads')),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {},
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.settings, color: Colors.grey),
                title: Text(AppLanguage.t('settings')),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {},
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 50,
          child: ElevatedButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
            label: Text(
              AppLanguage.t('logout'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStat(String count, String label) {
    return Column(
      children: [
        Text(count, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
      ],
    );
  }
}
