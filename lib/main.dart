import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zego_uikit/zego_uikit.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:zego_uikit_signaling_plugin/zego_uikit_signaling_plugin.dart';
import 'login_screen.dart';
import 'home_feed.dart';
import 'chat_screen.dart';

const int zegoAppID = 788923854;
const String zegoAppSign = "02bc674b3f7197deb59c1770aab8bc06d5a71c30a482057d37bfb37ead5c29da";
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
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
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'One World',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true, scaffoldBackgroundColor: const Color(0xFFF0F2F5)),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasData && snapshot.data != null) {
            return MainHomeScreen(currentUser: snapshot.data!);
          }
          return LoginScreen(onLoginSuccess: () {}, onLanguageChanged: () {});
        },
      ),
    );
  }
}

class MainHomeScreen extends StatefulWidget {
  final User currentUser;
  const MainHomeScreen({super.key, required this.currentUser});
  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _tab = 0;
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    ZegoUIKitPrebuiltCallInvitationService().init(
      appID: zegoAppID,
      appSign: zegoAppSign,
      userID: widget.currentUser.uid,
      userName: widget.currentUser.displayName ?? widget.currentUser.email ?? 'User',
      plugins: [ZegoUIKitSignalingPlugin()],
    );
  }

  String _chatRoomId(String uid1, String uid2) => uid1.compareTo(uid2) < 0 ? '${uid1}_$uid2' : '${uid2}_$uid1';

  @override
  Widget build(BuildContext context) {
    final uid = widget.currentUser.uid;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text('One World', style: TextStyle(color: Color(0xFF1877F2), fontSize: 26, fontWeight: FontWeight.bold)),
        actions: [
          CircleAvatar(
            backgroundColor: Colors.grey.shade200,
            child: IconButton(icon: const Icon(Icons.search, color: Colors.black), onPressed: () => setState(() => _tab = 2)),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: Colors.grey.shade200,
            child: IconButton(icon: const Icon(Icons.chat_bubble, color: Colors.black), onPressed: () => setState(() => _tab = 1)),
          ),
          const SizedBox(width: 12),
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
        onTap: (i) => setState(() => _tab = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF1877F2),
        unselectedItemColor: Colors.grey[600],
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'کور'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'ملګري'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'لټون'),
          BottomNavigationBarItem(icon: Icon(Icons.menu), label: 'مېنو'),
        ],
      ),
    );
  }

  Widget _buildFriendsList(String uid) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
      builder: (ctx, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final users = snap.data!.docs.where((d) => d.id != uid).toList();
        if (users.isEmpty) return const Center(child: Text('تر اوسه کوم بل کاروونکی نشته'));
        return ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: users.length,
          itemBuilder: (ctx, i) {
            final data = users[i].data() as Map<String, dynamic>;
            final name = data['name'] ?? 'User';
            return Card(
              child: ListTile(
                leading: CircleAvatar(backgroundColor: const Color(0xFF1877F2), child: Text(name[0].toUpperCase(), style: const TextStyle(color: Colors.white))),
                title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(data['contact'] ?? ''),
                trailing: const Icon(Icons.chat, color: Color(0xFF00A884)),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(chatId: _chatRoomId(uid, users[i].id), receiverName: name, receiverId: users[i].id))),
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
            onChanged: (v) => setState(() => _query = v.toLowerCase()),
            decoration: InputDecoration(hintText: 'د ملګري نوم یا ایمیل ولیکئ...', prefixIcon: const Icon(Icons.search), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none)),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (ctx, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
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
                    leading: CircleAvatar(child: Text(name[0].toUpperCase())),
                    title: Text(name),
                    subtitle: Text(m['contact'] ?? ''),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(chatId: _chatRoomId(uid, list[i].id), receiverName: name, receiverId: list[i].id))),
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
          child: ListTile(
            leading: const CircleAvatar(radius: 26, backgroundColor: Color(0xFF1877F2), child: Icon(Icons.person, color: Colors.white, size: 30)),
            title: Text(widget.currentUser.displayName ?? 'One World User', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            subtitle: Text(widget.currentUser.email ?? widget.currentUser.phoneNumber ?? ''),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('له حساب څخه وتل (Log Out)', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            onTap: () async {
              ZegoUIKitPrebuiltCallInvitationService().uninit();
              await FirebaseAuth.instance.signOut();
            },
          ),
        ),
      ],
    );
  }
}
