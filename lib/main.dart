import 'dart:convert';

import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zego_uikit/zego_uikit.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:zego_uikit_signaling_plugin/zego_uikit_signaling_plugin.dart';
import 'login_screen.dart';

const int zegoAppID = 788923854;
const String zegoAppSign =
    "02bc674b3f7197deb59c1770aab8bc06d5a71c30a482057d37bfb37ead5c29da";

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  ZegoUIKitPrebuiltCallInvitationService().setNavigatorKey(navigatorKey);
  ZegoUIKit().initLog().then((value) {
    ZegoUIKitPrebuiltCallInvitationService().useSystemCallingUI([
      ZegoUIKitSignalingPlugin(),
    ]);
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
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasData && snapshot.data != null) {
            return MainHomeScreen(currentUser: snapshot.data!);
          }
          return LoginScreen(
            onLoginSuccess: () {},
            onLanguageChanged: () {},
          );
        },
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool isLoading = false;
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();

    if (email.isEmpty || password.isEmpty || (!isLogin && name.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مهرباني وکړئ ټولې خانې ډکې کړئ')),
      );
      return;
    }

    setState(() => isLoading = true);
    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        await cred.user!.updateDisplayName(name);
        await FirebaseFirestore.instance
            .collection('users')
            .doc(cred.user!.uid)
            .set({
          'uid': cred.user!.uid,
          'name': name,
          'nameLower': name.toLowerCase(),
          'email': email,
          'friends': [],
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تېروتنه: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.public, size: 64, color: Colors.indigo),
                  const SizedBox(height: 12),
                  const Text(
                    'One World',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.indigo),
                  ),
                  const SizedBox(height: 20),
                  if (!isLogin)
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'ستاسو بشپړ نوم (Full Name)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                    ),
                  if (!isLogin) const SizedBox(height: 12),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'ایمیل (Email)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'پټنوم (Password - لږ تر لږه ۶ توري)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.lock),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: isLoading ? null : _submit,
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(isLogin ? 'ننوتل (Login)' : 'نوی حساب جوړول (Sign Up)'),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => isLogin = !isLogin),
                    child: Text(isLogin
                        ? 'نوی حساب نه لرئ؟ دلته یې جوړ کړئ'
                        : 'حساب لرئ؟ دلته ننوځئ'),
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
class MainHomeScreen extends StatefulWidget {
  final User currentUser;
  const MainHomeScreen({super.key, required this.currentUser});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _selectedIndex = 0;
  String _myName = '';

  @override
  void initState() {
    super.initState();
    _initUserAndZego();
  }

  Future<void> _initUserAndZego() async {
    if (!kIsWeb) {
      await [
        Permission.camera,
        Permission.microphone,
        Permission.systemAlertWindow,
      ].request();
    }

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.currentUser.uid)
        .get();

    String name = widget.currentUser.displayName ?? 'User';
    if (doc.exists &&
        doc.data() != null &&
        (doc.data()!['name'] ?? '').toString().isNotEmpty) {
      name = doc.data()!['name'];
    } else {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.currentUser.uid)
          .set({
        'uid': widget.currentUser.uid,
        'name': name,
        'nameLower': name.toLowerCase(),
        'email': widget.currentUser.email ?? '',
        'friends': [],
      }, SetOptions(merge: true));
    }

    if (mounted) {
      setState(() => _myName = name);
    }

    ZegoUIKitPrebuiltCallInvitationService().init(
      appID: zegoAppID,
      appSign: zegoAppSign,
      userID: widget.currentUser.uid,
      userName: name,
      plugins: [ZegoUIKitSignalingPlugin()],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      FriendsListTab(currentUid: widget.currentUser.uid, myName: _myName),
      SearchUsersTab(currentUid: widget.currentUser.uid, myName: _myName),
      FriendRequestsTab(currentUid: widget.currentUser.uid),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('One World',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Text(_myName, style: const TextStyle(fontSize: 14)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'وتل',
            onPressed: () async {
              ZegoUIKitPrebuiltCallInvitationService().uninit();
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.people), label: 'ملګري (Friends)'),
          NavigationDestination(
              icon: Icon(Icons.search), label: 'لټون (Search)'),
          NavigationDestination(
              icon: Icon(Icons.person_add), label: 'غوښتنې (Requests)'),
        ],
      ),
    );
  }
}

class FriendsListTab extends StatelessWidget {
  final String currentUid;
  final String myName;
  const FriendsListTab(
      {super.key, required this.currentUid, required this.myName});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(currentUid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = snapshot.data!.data() as Map<String, dynamic>?;
        final List friends = data?['friends'] ?? [];

        if (friends.isEmpty) {
          return const Center(
            child: Text(
              'تر اوسه ملګري نه لرئ.\nد لټون (Search) له برخې خپل ملګری پیدا کړئ!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: friends.length,
          itemBuilder: (context, index) {
            final friendUid = friends[index].toString();
            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection('users')
                  .doc(friendUid)
                  .get(),
              builder: (context, userSnap) {
                if (!userSnap.hasData) return const SizedBox.shrink();
                final uData = userSnap.data!.data() as Map<String, dynamic>?;
                if (uData == null) return const SizedBox.shrink();
                final friendName = uData['name'] ?? 'User';
                final friendEmail = uData['email'] ?? '';

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.indigo,
                      child: Text(friendName[0].toUpperCase(),
                          style: const TextStyle(color: Colors.white)),
                    ),
                    title: Text(friendName,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(friendEmail),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FriendProfileScreen(
                            currentUid: currentUid,
                            myName: myName,
                            friendUid: friendUid,
                            friendName: friendName,
                            friendEmail: friendEmail,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
class SearchUsersTab extends StatefulWidget {
  final String currentUid;
  final String myName;
  const SearchUsersTab({super.key, required this.currentUid, required this.myName});

  @override
  State<SearchUsersTab> createState() => _SearchUsersTabState();
}

class _SearchUsersTabState extends State<SearchUsersTab> {
  String _searchQuery = '';

  Future<void> _sendRequest(String targetUid, String targetName) async {
    final reqId = '${widget.currentUid}_$targetUid';
    await FirebaseFirestore.instance.collection('friend_requests').doc(reqId).set({
      'fromUid': widget.currentUid,
      'fromName': widget.myName,
      'toUid': targetUid,
      'toName': targetName,
      'status': 'pending',
      'timestamp': FieldValue.serverTimestamp(),
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$targetName ته د ملګرتیا غوښتنه ولېږل شوه!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'د ملګري نوم ولیکئ...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: Colors.white,
            ),
            onChanged: (val) => setState(() => _searchQuery = val.trim().toLowerCase()),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

              final docs = snapshot.data!.docs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                if (data['uid'] == widget.currentUid) return false;
                if (_searchQuery.isEmpty) return true;
                final name = (data['name'] ?? '').toString().toLowerCase();
                return name.contains(_searchQuery);
              }).toList();

              if (docs.isEmpty) {
                return const Center(child: Text('په دې نوم کوم کاروونکی ونه موندل شو'));
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;
                  final uid = data['uid'];
                  final name = data['name'] ?? 'User';
                  final email = data['email'] ?? '';
                  final List friends = data['friends'] ?? [];
                  final bool isAlreadyFriend = friends.contains(widget.currentUid);

                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(child: Text(name[0].toUpperCase())),
                      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(email),
                      trailing: isAlreadyFriend
                          ? ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => FriendProfileScreen(
                                      currentUid: widget.currentUid,
                                      myName: widget.myName,
                                      friendUid: uid,
                                      friendName: name,
                                      friendEmail: email,
                                    ),
                                  ),
                                );
                              },
                              child: const Text('پروفایل'),
                            )
                          : ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.indigo,
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.person_add, size: 18),
                              label: const Text('ریکویسټ'),
                              onPressed: () => _sendRequest(uid, name),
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
}

class FriendRequestsTab extends StatelessWidget {
  final String currentUid;
  const FriendRequestsTab({super.key, required this.currentUid});

  Future<void> _acceptRequest(String docId, String fromUid) async {
    await FirebaseFirestore.instance.collection('users').doc(currentUid).update({
      'friends': FieldValue.arrayUnion([fromUid]),
    });
    await FirebaseFirestore.instance.collection('users').doc(fromUid).update({
      'friends': FieldValue.arrayUnion([currentUid]),
    });
    await FirebaseFirestore.instance.collection('friend_requests').doc(docId).delete();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('friend_requests')
          .where('toUid', isEqualTo: currentUid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return const Center(child: Text('د ملګرتیا کومه نوې غوښتنه نشته'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final fromName = data['fromName'] ?? 'User';
            final fromUid = data['fromUid'];

            return Card(
              child: ListTile(
                leading: CircleAvatar(child: Text(fromName[0].toUpperCase())),
                title: Text(fromName, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('تاسو ته یې د ملګرتیا غوښتنه رالېږلې'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _acceptRequest(docs[index].id, fromUid),
                      child: const Text('منل'),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () => FirebaseFirestore.instance
                          .collection('friend_requests')
                          .doc(docs[index].id)
                          .delete(),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class FriendProfileScreen extends StatelessWidget {
  final String currentUid;
  final String myName;
  final String friendUid;
  final String friendName;
  final String friendEmail;

  const FriendProfileScreen({
    super.key,
    required this.currentUid,
    required this.myName,
    required this.friendUid,
    required this.friendName,
    required this.friendEmail,
  });

  String get _chatRoomId {
    final ids = [currentUid, friendUid]..sort();
    return ids.join('_');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(friendName),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.indigo,
              child: Text(
                friendName[0].toUpperCase(),
                style: const TextStyle(fontSize: 40, color: Colors.white),
              ),
            ),
            const SizedBox(height: 16),
            Text(friendName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(friendEmail, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 36),
            const Text('د اړیکې ډول انتخاب کړئ:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: const CircleBorder(),
                        padding: const EdgeInsets.all(18),
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(
                              chatRoomId: _chatRoomId,
                              currentUid: currentUid,
                              myName: myName,
                              friendUid: friendUid,
                              friendName: friendName,
                            ),
                          ),
                        );
                      },
                      child: const Icon(Icons.message, size: 28),
                    ),
                    const SizedBox(height: 8),
                    const Text('پیغام / انځور'),
                  ],
                ),
                Column(
                  children: [
                    ZegoSendCallInvitationButton(
                      isVideoCall: false,
                      resourceID: "zegouikit_call",
                      invitees: [ZegoUIKitUser(id: friendUid, name: friendName)],
                      iconSize: const Size(60, 60),
                      buttonSize: const Size(64, 64),
                    ),
                    const SizedBox(height: 8),
                    const Text('غږیز کال'),
                  ],
                ),
                Column(
                  children: [
                    ZegoSendCallInvitationButton(
                      isVideoCall: true,
                      resourceID: "zegouikit_call",
                      invitees: [ZegoUIKitUser(id: friendUid, name: friendName)],
                      iconSize: const Size(60, 60),
                      buttonSize: const Size(64, 64),
                    ),
                    const SizedBox(height: 8),
                    const Text('ویډیويي کال'),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
class ChatScreen extends StatefulWidget {
  final String chatRoomId;
  final String currentUid;
  final String myName;
  final String friendUid;
  final String friendName;

  const ChatScreen({
    super.key,
    required this.chatRoomId,
    required this.currentUid,
    required this.myName,
    required this.friendUid,
    required this.friendName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgController = TextEditingController();
  final AudioRecorder _audioRecorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isRecording = false;
  String? _pendingAudioPath;
  String? _playingMsgId;

  Future<void> _sendTextMessage() async {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;
    _msgController.clear();

    await FirebaseFirestore.instance
        .collection('chats')
        .doc(widget.chatRoomId)
        .collection('messages')
        .add({
      'senderId': widget.currentUid,
      'type': 'text',
      'content': text,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _sendImageMessage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      imageQuality: 50,
    );
    if (image == null) return;

    final bytes = await image.readAsBytes();
    final base64Image = base64Encode(bytes);

    await FirebaseFirestore.instance
        .collection('chats')
        .doc(widget.chatRoomId)
        .collection('messages')
        .add({
      'senderId': widget.currentUid,
      'type': 'image',
      'content': base64Image,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _toggleRecording() async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('غږیز پیغام په موبایل اپلیکیشن کې کار کوي')),
      );
      return;
    }

    if (!_isRecording) {
      if (await _audioRecorder.hasPermission()) {
        final dir = await getTemporaryDirectory();
        final path = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 32000),
          path: path,
        );
        setState(() {
          _isRecording = true;
          _pendingAudioPath = null;
        });
      }
    } else {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _pendingAudioPath = path;
      });
    }
  }

  Future<void> _sendPendingAudio() async {
    if (_pendingAudioPath == null) return;
    final path = _pendingAudioPath!;
    setState(() => _pendingAudioPath = null);

    final file = File(path);
    if (await file.exists()) {
      final bytes = await file.readAsBytes();
      final base64Audio = base64Encode(bytes);
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(widget.chatRoomId)
          .collection('messages')
          .add({
        'senderId': widget.currentUid,
        'type': 'audio',
        'content': base64Audio,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> _deletePendingAudio() async {
    if (_pendingAudioPath != null) {
      final file = File(_pendingAudioPath!);
      if (await file.exists()) await file.delete();
    }
    await _audioPlayer.stop();
    setState(() {
      _pendingAudioPath = null;
      _playingMsgId = null;
    });
  }

  Future<void> _playPendingAudio() async {
    if (_pendingAudioPath == null) return;
    if (_playingMsgId == 'pending') {
      await _audioPlayer.stop();
      setState(() => _playingMsgId = null);
      return;
    }
    await _audioPlayer.play(DeviceFileSource(_pendingAudioPath!));
    setState(() => _playingMsgId = 'pending');
    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playingMsgId = null);
    });
  }

  Future<void> _playAudio(String msgId, String base64Audio) async {
    if (_playingMsgId == msgId) {
      await _audioPlayer.stop();
      setState(() => _playingMsgId = null);
      return;
    }

    final bytes = base64Decode(base64Audio);
    if (!kIsWeb) {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/play_$msgId.m4a');
      await file.writeAsBytes(bytes);
      await _audioPlayer.play(DeviceFileSource(file.path));
    } else {
      await _audioPlayer.play(BytesSource(bytes));
    }

    setState(() => _playingMsgId = msgId);
    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playingMsgId = null);
    });
  }

  void _confirmUnsend(String docId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('پیغام پاکول (Unsend)'),
        content: const Text('آیا غواړئ دا پیغام له دواړو لورو پاک کړئ؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('نه'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await FirebaseFirestore.instance
                  .collection('chats')
                  .doc(widget.chatRoomId)
                  .collection('messages')
                  .doc(docId)
                  .delete();
            },
            child: const Text('هو، پاک یې کړه'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    _msgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.friendName),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          ZegoSendCallInvitationButton(
            isVideoCall: false,
            resourceID: "zegouikit_call",
            invitees: [ZegoUIKitUser(id: widget.friendUid, name: widget.friendName)],
            iconSize: const Size(36, 36),
            buttonSize: const Size(40, 40),
          ),
          ZegoSendCallInvitationButton(
            isVideoCall: true,
            resourceID: "zegouikit_call",
            invitees: [ZegoUIKitUser(id: widget.friendUid, name: widget.friendName)],
            iconSize: const Size(36, 36),
            buttonSize: const Size(40, 40),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('chats')
                  .doc(widget.chatRoomId)
                  .collection('messages')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs;

                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final isMe = data['senderId'] == widget.currentUid;
                    final type = data['type'] ?? 'text';
                    final content = data['content'] ?? '';

                    Widget messageWidget;
                    if (type == 'image') {
                      messageWidget = ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(base64Decode(content), width: 200, fit: BoxFit.cover),
                      );
                    } else if (type == 'audio') {
                      final isPlaying = _playingMsgId == doc.id;
                      messageWidget = InkWell(
                        onTap: () => _playAudio(doc.id, content),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isPlaying ? Icons.stop_circle : Icons.play_circle_fill,
                              color: isMe ? Colors.white : Colors.indigo,
                              size: 32,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isPlaying ? 'غږ غږېږي...' : 'غږیز پیغام (Voice)',
                              style: TextStyle(color: isMe ? Colors.white : Colors.black87),
                            ),
                          ],
                        ),
                      );
                    } else {
                      messageWidget = Text(
                        content,
                        style: TextStyle(color: isMe ? Colors.white : Colors.black87, fontSize: 16),
                      );
                    }

                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: GestureDetector(
                        onLongPress: isMe ? () => _confirmUnsend(doc.id) : null,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isMe ? Colors.indigo : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: messageWidget,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          if (_pendingAudioPath != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: Colors.indigo.shade50,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red, size: 28),
                    tooltip: 'پاکول',
                    onPressed: _deletePendingAudio,
                  ),
                  IconButton(
                    icon: Icon(
                      _playingMsgId == 'pending' ? Icons.stop_circle : Icons.play_circle_fill,
                      color: Colors.indigo,
                      size: 32,
                    ),
                    onPressed: _playPendingAudio,
                  ),
                  const Expanded(
                    child: Text(
                      'غږیز پیغام چمتو دی (واورئ، پاک یا ولېږئ)',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  CircleAvatar(
                    backgroundColor: Colors.green,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: _sendPendingAudio,
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              color: Colors.white,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.image, color: Colors.indigo),
                    onPressed: _sendImageMessage,
                  ),
                  GestureDetector(
                    onTap: _toggleRecording,
                    child: CircleAvatar(
                      backgroundColor: _isRecording ? Colors.red : Colors.grey.shade200,
                      child: Icon(
                        _isRecording ? Icons.stop : Icons.mic,
                        color: _isRecording ? Colors.white : Colors.indigo,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      decoration: InputDecoration(
                        hintText: _isRecording ? 'غږ ثبتېږي... د بندولو لپاره کلیک وکړئ' : 'پیغام ولیکئ...',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: Colors.indigo),
                    onPressed: _sendTextMessage,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}


