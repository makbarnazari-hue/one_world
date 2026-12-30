import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';
import 'home_feed.dart';
import 'groups_screen.dart';
import 'business_screen.dart';
import 'profile_screen.dart';
import 'aqua_globe_icon.dart';
import 'app_language.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const OneWorldApp());
}

class OneWorldApp extends StatefulWidget {
  const OneWorldApp({super.key});

  @override
  State<OneWorldApp> createState() => _OneWorldAppState();
}

class _OneWorldAppState extends State<OneWorldApp> {
  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'One World',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0083B0)),
        scaffoldBackgroundColor: const Color(0xFFF2F9FC),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final user = snapshot.data;
          if (user != null && (user.emailVerified || user.phoneNumber != null)) {
            return MainNavigationScreen(
              onLogout: () async {
                await FirebaseAuth.instance.signOut();
                _refresh();
              },
              onLanguageChanged: _refresh,
            );
          }
          return LoginScreen(
            onLoginSuccess: _refresh,
            onLanguageChanged: _refresh,
          );
        },
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final VoidCallback onLogout;
  final VoidCallback onLanguageChanged;

  const MainNavigationScreen({
    super.key,
    required this.onLogout,
    required this.onLanguageChanged,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  void _showLanguageSheet() {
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
              setState(() => AppLanguage.changeLang(e.key));
              widget.onLanguageChanged();
              Navigator.pop(ctx);
            },
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const HomeFeedScreen(),
      const GroupsScreen(),
      const BusinessScreen(),
      ProfileScreen(onLogout: widget.onLogout),
    ];

    return Directionality(
      textDirection: AppLanguage.textDirection,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: const Row(
            children: [
              AquaGlobeIcon(size: 32),
              SizedBox(width: 10),
              Text(
                'One World',
                style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF005C97)),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.language, color: Color(0xFF0083B0)),
              onPressed: _showLanguageSheet,
            ),
            IconButton(
              icon: const Icon(Icons.search, color: Color(0xFF005C97)),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.notifications_none, color: Color(0xFF005C97)),
              onPressed: () {},
            ),
          ],
        ),
        body: pages[_selectedIndex],
        bottomNavigationBar: NavigationBar(
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFEDF7FA),
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: AppLanguage.t('home'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.groups_outlined),
              selectedIcon: const Icon(Icons.groups),
              label: AppLanguage.t('groups'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.storefront_outlined),
              selectedIcon: const Icon(Icons.storefront),
              label: AppLanguage.t('business'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: AppLanguage.t('profile'),
            ),
          ],
        ),
      ),
    );
  }
}
