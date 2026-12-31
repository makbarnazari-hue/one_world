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
class MainHomeScreen extends StatefulWidget {
  final User currentUser;
  const MainHomeScreen({super.key, required this.currentUser});
  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _idx = 0;
  String _search = '';
  final _searchCtrl = TextEditingController();
  static const _primaryBlue = Color(0xFF0077E6);
  static const _darkBlue = Color(0xFF004E9A);

  @override
  void initState() {
    super.initState();
    ZegoUIKitPrebuiltCallInvitationService().init(
      appID: zegoAppID,
      appSign: zegoAppSign,
      userID: widget.currentUser.uid,
      userName: widget.currentUser.displayName ?? widget.currentUser.email ?? 'One World User',
      plugins: [ZegoUIKitSignalingPlugin()],
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _chatId(String a, String b) => a.compareTo(b) < 0 ? '${a}_$b' : '${b}_$a';

  Widget _usersList({bool onlyFriends = false}) {
    final myUid = widget.currentUser.uid;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
            style: const TextStyle(color: Colors.black87),
            decoration: InputDecoration(
              hintText: 'Search users...',
              hintStyle: const TextStyle(color: Colors.grey),
              prefixIcon: const Icon(Icons.search, color: _primaryBlue),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: _primaryBlue.withValues(alpha: 0.2)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: _primaryBlue.withValues(alpha: 0.2)),
              ),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (context, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final docs = snap.data!.docs.where((d) {
                if (d.id == myUid) return false;
                final data = d.data() as Map<String, dynamic>;
                final name = (data['name'] ?? '').toString().toLowerCase();
                final contact = (data['contact'] ?? '').toString().toLowerCase();
                if (_search.isNotEmpty && !name.contains(_search) && !contact.contains(_search)) return false;
                return true;
              }).toList();
              if (docs.isEmpty) {
                return const Center(child: Text('No users found', style: TextStyle(color: Colors.black54)));
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                itemCount: docs.length,
                itemBuilder: (context, i) {
                  final u = docs[i].data() as Map<String, dynamic>;
                  final name = u['name'] ?? 'One World User';
                  final contact = u['contact'] ?? '';
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: _primaryBlue.withValues(alpha: 0.08), blurRadius: 8)],
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFE6F2FF),
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : 'U',
                          style: const TextStyle(color: _primaryBlue, fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(name, style: const TextStyle(color: _darkBlue, fontWeight: FontWeight.bold)),
                      subtitle: Text(contact, style: const TextStyle(color: Colors.black54, fontSize: 12)),
                      trailing: const Icon(Icons.chat_bubble_outline, color: _primaryBlue),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(
                            chatId: _chatId(myUid, docs[i].id),
                            receiverName: name,
                            receiverId: docs[i].id,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeFeedScreen(
        onOpenMessages: () => setState(() => _idx = 1),
        onOpenProfile: () => setState(() => _idx = 3),
      ),
      _usersList(onlyFriends: true),
      _usersList(onlyFriends: false),
      Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 42,
                backgroundColor: Color(0xFFE6F2FF),
                child: Icon(Icons.person, size: 46, color: _primaryBlue),
              ),
              const SizedBox(height: 12),
              Text(
                widget.currentUser.displayName ?? 'One World User',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _darkBlue),
              ),
              Text(widget.currentUser.email ?? widget.currentUser.phoneNumber ?? '', style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () async {
                    ZegoUIKitPrebuiltCallInvitationService().uninit();
                    await FirebaseAuth.instance.signOut();
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    ];

    return Scaffold(
      appBar: _idx == 0
          ? null
          : AppBar(
              backgroundColor: Colors.white,
              foregroundColor: _darkBlue,
              elevation: 0.5,
              title: Text(
                _idx == 1 ? 'Messages' : (_idx == 2 ? 'Discover' : 'Profile'),
                style: const TextStyle(color: _darkBlue, fontWeight: FontWeight.bold),
              ),
            ),
      body: pages[_idx],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _idx,
        onTap: (i) => setState(() => _idx = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: _primaryBlue,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_rounded), label: 'Messages'),
          BottomNavigationBarItem(icon: Icon(Icons.search_rounded), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}
