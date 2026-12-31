import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zego_uikit/zego_uikit.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:zego_uikit_signaling_plugin/zego_uikit_signaling_plugin.dart';
import 'app_language.dart';
import 'login_screen.dart';
import 'home_feed.dart';
import 'chat_screen.dart';

const int zegoAppID = 788923854;
const String zegoAppSign = "02bc674b3f7197deb59c1770aab8bc06d5a71c30a482057d37bfb37ead5c29da";
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await AppLanguage.loadSavedLang();
  ZegoUIKitPrebuiltCallInvitationService().setNavigatorKey(navigatorKey);
  ZegoUIKit().initLog().then((_) {
    ZegoUIKitPrebuiltCallInvitationService().useSystemCallingUI([ZegoUIKitSignalingPlugin()]);
    runApp(const OneWorldApp());
  });
}

class OneWorldApp extends StatelessWidget {
  const OneWorldApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLanguage.langNotifier,
      builder: (context, lang, _) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          title: 'One World',
                      theme: ThemeData.light().copyWith(
              scaffoldBackgroundColor: const Color(0xFFF4F9FF),
              primaryColor: const Color(0xFF0077E6),
              colorScheme: const ColorScheme.light(
                primary: Color(0xFF0077E6),
                secondary: Color(0xFF004E9A),
                surface: Colors.white,
              ),
            ),

          home: StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(body: Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37))));
              }
              if (snapshot.hasData && snapshot.data != null) {
                return MainHomeScreen(currentUser: snapshot.data!);
              }
              return LoginScreen(
                onLoginSuccess: () {},
                onLanguageChanged: () => AppLanguage.langNotifier.value = AppLanguage.currentLang,
              );
            },
          ),
        );
      },
    );
  }
}

class MainHomeScreen extends StatefulWidget {
  final User currentUser;
  const MainHomeScreen({super.key, required this.currentUser});
  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> with WidgetsBindingObserver {
  int _tab = 0;
  final _searchCtrl = TextEditingController();
  String _query = '';
  static const _gold = Color(0xFFD4AF37);
  static const _card = Color(0xFF1A1710);

  void _snd() {
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.lightImpact();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _setOnline(true);
    ZegoUIKitPrebuiltCallInvitationService().init(
      appID: zegoAppID,
      appSign: zegoAppSign,
      userID: widget.currentUser.uid,
      userName: widget.currentUser.displayName ?? widget.currentUser.email ?? 'User',
      plugins: [ZegoUIKitSignalingPlugin()],
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _setOnline(false);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _setOnline(state == AppLifecycleState.resumed);
  }
  Future<void> _setOnline(bool online) async {
    await FirebaseFirestore.instance.collection('users').doc(widget.currentUser.uid).set({
      'isOnline': online,
      'lastSeen': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  String _chatRoomId(String u1, String u2) => u1.compareTo(u2) < 0 ? '${u1}_$u2' : '${u2}_$u1';

    void _pickLanguage() {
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
                trailing: AppLanguage.currentLang == e.key ? const Icon(Icons.check, color: _gold) : null,
                onTap: () async {
                  _snd();
                  await AppLanguage.changeLang(e.key);
                  if (mounted) setState(() {});
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
            )
            .toList(),
      ),
    );
  }

                  
  @override
  Widget build(BuildContext context) {
    final uid = widget.currentUser.uid;
    return Directionality(
      textDirection: AppLanguage.textDirection,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: _card,
          elevation: 1,
          title: const Text('ONE WORLD', style: TextStyle(color: _gold, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
          actions: [
            IconButton(icon: const Icon(Icons.language, color: _gold), onPressed: _pickLanguage),
            IconButton(icon: const Icon(Icons.search, color: _gold), onPressed: () { _snd(); setState(() => _tab = 2); }),
            IconButton(icon: const Icon(Icons.chat_bubble, color: _gold), onPressed: () { _snd(); setState(() => _tab = 1); }),
          ],
        ),
        body: IndexedStack(
          index: _tab,
          children: [
            const HomeFeedScreen(),
            _buildFriendsList(uid),
            _buildSearchUsers(uid),
            _buildMenuPage(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _tab,
          backgroundColor: _card,
          onTap: (i) { _snd(); setState(() => _tab = i); },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: _gold,
          unselectedItemColor: Colors.grey,
          items: [
            BottomNavigationBarItem(icon: const Icon(Icons.home), label: AppLanguage.t('home')),
            BottomNavigationBarItem(icon: const Icon(Icons.people), label: AppLanguage.t('friends')),
            BottomNavigationBarItem(icon: const Icon(Icons.search), label: AppLanguage.t('search')),
            BottomNavigationBarItem(icon: const Icon(Icons.menu), label: AppLanguage.t('menu')),
          ],
        ),
      ),
    );
  }

  Widget _buildFriendsList(String uid) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
      builder: (ctx, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: _gold));
        final users = snap.data!.docs.where((d) => d.id != uid).toList();
        return ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: users.length,
          itemBuilder: (ctx, i) {
            final data = users[i].data() as Map<String, dynamic>;
            final name = data['name'] ?? 'User';
            final online = data['isOnline'] == true;
            return Card(
              color: _card,
              child: ListTile(
                leading: Stack(
                  children: [
                    CircleAvatar(backgroundColor: _gold, child: Text(name[0].toUpperCase(), style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
                    if (online) const Positioned(right: 0, bottom: 0, child: CircleAvatar(radius: 5, backgroundColor: Colors.green)),
                  ],
                ),
                title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                subtitle: Text(online ? 'Online' : (data['contact'] ?? ''), style: TextStyle(color: online ? Colors.green : Colors.white54)),
                trailing: const Icon(Icons.chat, color: _gold),
                onTap: () {
                  _snd();
                  Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(chatId: _chatRoomId(uid, users[i].id), receiverName: name, receiverId: users[i].id)));
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSearchUsers(String uid) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _searchCtrl,
            style: const TextStyle(color: Colors.white),
            onChanged: (v) => setState(() => _query = v.toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Search...',
              hintStyle: const TextStyle(color: Colors.white54),
              prefixIcon: const Icon(Icons.search, color: _gold),
              filled: true,
              fillColor: _card,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (ctx, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: _gold));
              final list = snap.data!.docs.where((d) {
                if (d.id == uid) return false;
                final m = d.data() as Map<String, dynamic>;
                return (m['name'] ?? '').toString().toLowerCase().contains(_query) || (m['contact'] ?? '').toString().toLowerCase().contains(_query);
              }).toList();
              return ListView.builder(
                itemCount: list.length,
                itemBuilder: (ctx, i) {
                  final m = list[i].data() as Map<String, dynamic>;
                  final name = m['name'] ?? 'User';
                  return ListTile(
                    leading: CircleAvatar(backgroundColor: _gold, child: Text(name[0].toUpperCase(), style: const TextStyle(color: Colors.black))),
                    title: Text(name, style: const TextStyle(color: Colors.white)),
                    subtitle: Text(m['contact'] ?? '', style: const TextStyle(color: Colors.white54)),
                    onTap: () {
                      _snd();
                      Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(chatId: _chatRoomId(uid, list[i].id), receiverName: name, receiverId: list[i].id)));
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMenuPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: _card,
          child: ListTile(
            leading: const CircleAvatar(radius: 26, backgroundColor: _gold, child: Icon(Icons.person, color: Colors.black, size: 30)),
            title: Text(widget.currentUser.displayName ?? 'One World User', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
            subtitle: Text(widget.currentUser.email ?? widget.currentUser.phoneNumber ?? '', style: const TextStyle(color: Colors.white54)),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: _card,
          child: ListTile(
            leading: const Icon(Icons.language, color: _gold),
            title: const Text('Languages (ژبې)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            onTap: _pickLanguage,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: _card,
          child: ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Log Out (وتل)', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            onTap: () async {
              _snd();
              await _setOnline(false);
              ZegoUIKitPrebuiltCallInvitationService().uninit();
              await FirebaseAuth.instance.signOut();
            },
          ),
        ),
      ],
    );
  }
}


