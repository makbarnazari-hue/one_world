import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'app_language.dart';
import 'call_screen.dart';

class ChatScreen extends StatefulWidget {
  final String chatId, receiverName, receiverId;
  const ChatScreen({super.key, required this.chatId, required this.receiverName, required this.receiverId});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgCtrl = TextEditingController();
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final _rec = AudioRecorder();
  final _player = AudioPlayer();

  bool _hasText = false, _isRec = false;
  int _sec = 0;
  Timer? _timer;
  String? _playingId;

  @override
  void initState() {
    super.initState();
    _msgCtrl.addListener(() => setState(() => _hasText = _msgCtrl.text.trim().isNotEmpty));
    _player.onPlayerComplete.listen((_) { if (mounted) setState(() => _playingId = null); });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _rec.dispose();
    _player.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  String _fmt(int s) => '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  Future<void> _startRec() async {
    if (!(await Permission.microphone.request()).isGranted) return;
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/v_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _rec.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
    setState(() { _isRec = true; _sec = 0; });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) { if (mounted) setState(() => _sec++); });
  }

  Future<void> _cancelRec() async {
    _timer?.cancel();
    final p = await _rec.stop();
    if (p != null && File(p).existsSync()) File(p).deleteSync();
    setState(() { _isRec = false; _sec = 0; });
  }

  Future<void> _sendVoice() async {
    _timer?.cancel();
    final dur = _fmt(_sec);
    final p = await _rec.stop();
    setState(() { _isRec = false; _sec = 0; });
    if (p == null || !File(p).existsSync()) return;
    final b64 = base64Encode(await File(p).readAsBytes());
    File(p).deleteSync();
    final uid = _auth.currentUser?.uid ?? 'guest_user';
    await _db.collection('chats').doc(widget.chatId).collection('messages').add({'senderId': uid, 'type': 'voice', 'audioData': b64, 'duration': dur, 'timestamp': FieldValue.serverTimestamp()});
    await _db.collection('chats').doc(widget.chatId).set({'lastMessage': '🎤 غږیز پیغام ($dur)', 'lastUpdated': FieldValue.serverTimestamp(), 'participants': [uid, widget.receiverId]}, SetOptions(merge: true));
  }

  Future<void> _playVoice(String id, String b64) async {
    if (_playingId == id) { await _player.stop(); setState(() => _playingId = null); return; }
    final f = File('${(await getTemporaryDirectory()).path}/p_$id.m4a');
    await f.writeAsBytes(base64Decode(b64));
    setState(() => _playingId = id);
    await _player.play(DeviceFileSource(f.path));
  }

  void _sendText() async {
    if (_msgCtrl.text.trim().isEmpty) return;
    final txt = _msgCtrl.text.trim();
    final uid = _auth.currentUser?.uid ?? 'guest_user';
    _msgCtrl.clear();
    await _db.collection('chats').doc(widget.chatId).collection('messages').add({'senderId': uid, 'type': 'text', 'text': txt, 'timestamp': FieldValue.serverTimestamp()});
    await _db.collection('chats').doc(widget.chatId).set({'lastMessage': txt, 'lastUpdated': FieldValue.serverTimestamp(), 'participants': [uid, widget.receiverId]}, SetOptions(merge: true));
  }

  void _call(bool vid) => Navigator.push(context, MaterialPageRoute(builder: (_) => CallScreen(roomId: widget.chatId, isCaller: true, isVideo: vid, receiverName: widget.receiverName)));

  @override
  Widget build(BuildContext context) {
    final uid = _auth.currentUser?.uid ?? 'guest_user';
    return Directionality(
      textDirection: AppLanguage.textDirection,
      child: Scaffold(
        backgroundColor: const Color(0xFFECE5DD),
        appBar: AppBar(
          backgroundColor: const Color(0xFF075E54),
          foregroundColor: Colors.white,
          title: Text(widget.receiverName),
          actions: [
            IconButton(icon: const Icon(Icons.call), onPressed: () => _call(false)),
            IconButton(icon: const Icon(Icons.videocam), onPressed: () => _call(true)),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _db.collection('chats').doc(widget.chatId).collection('messages').orderBy('timestamp', descending: true).snapshots(),
                builder: (ctx, snap) {
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  final msgs = snap.data!.docs;
                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(12),
                    itemCount: msgs.length,
                    itemBuilder: (ctx, i) {
                      final d = msgs[i].data() as Map<String, dynamic>;
                      final isMe = d['senderId'] == uid;
                      return Align(
                        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(color: isMe ? const Color(0xFFDCF8C6) : Colors.white, borderRadius: BorderRadius.circular(16)),
                          child: d['type'] == 'voice'
                              ? Row(mainAxisSize: MainAxisSize.min, children: [
                                  IconButton(icon: Icon(_playingId == msgs[i].id ? Icons.pause_circle_filled : Icons.play_circle_fill, color: const Color(0xFF075E54), size: 36), onPressed: () => _playVoice(msgs[i].id, d['audioData'] ?? '')),
                                  const Icon(Icons.graphic_eq, color: Colors.teal, size: 28),
                                  const SizedBox(width: 8),
                                  Text(d['duration'] ?? '00:00', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black54)),
                                ])
                              : Text(d['text'] ?? '', style: const TextStyle(color: Colors.black87, fontSize: 16)),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: _isRec
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
                        child: Row(children: [
                          IconButton(icon: const Icon(Icons.delete, color: Colors.red, size: 28), onPressed: _cancelRec),
                          const Icon(Icons.mic, color: Colors.red, size: 24),
                          const SizedBox(width: 8),
                          Text(_fmt(_sec), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red)),
                          const Spacer(),
                          CircleAvatar(backgroundColor: const Color(0xFF00A884), child: IconButton(icon: const Icon(Icons.send, color: Colors.white), onPressed: _sendVoice)),
                        ]),
                      )
                    : Row(children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                            child: TextField(controller: _msgCtrl, decoration: InputDecoration(hintText: AppLanguage.t('write_msg'), border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12))),
                          ),
                        ),
                        const SizedBox(width: 8),
                        CircleAvatar(radius: 24, backgroundColor: const Color(0xFF00A884), child: IconButton(icon: Icon(_hasText ? Icons.send : Icons.mic, color: Colors.white), onPressed: _hasText ? _sendText : _startRec)),
                      ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
