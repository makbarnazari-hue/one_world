import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'app_language.dart';
import 'call_screen.dart';
import 'chat_media.dart';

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

  bool _hasText = false, _isRec = false, _isLocked = false, _isPaused = false, _isViewOnce = false;
  bool _showEmoji = false, _isUploading = false;
  int _sec = 0;
  double _dragDx = 0.0, _dragDy = 0.0;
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

  void _snd() {
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.lightImpact();
  }

  String _dur(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

  String _clk(Timestamp? ts) {
    final dt = ts?.toDate() ?? DateTime.now();
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    return '$h:${dt.minute.toString().padLeft(2, '0')} ${dt.hour >= 12 ? 'PM' : 'AM'}';
  }

  Future<void> _startHoldRec() async {
    _snd();
    if (!(await Permission.microphone.request()).isGranted) return;
    final dir = await getTemporaryDirectory();
    await _rec.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: '${dir.path}/v_${DateTime.now().millisecondsSinceEpoch}.m4a');
    setState(() {
      _isRec = true; _isLocked = false; _isPaused = false; _isViewOnce = false;
      _sec = 0; _dragDx = 0; _dragDy = 0; _showEmoji = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) { if (mounted && !_isPaused) setState(() => _sec++); });
  }

  void _onMicMove(LongPressMoveUpdateDetails details) {
    if (!_isRec || _isLocked) return;
    final dx = details.offsetFromOrigin.dx;
    final dy = details.offsetFromOrigin.dy;
    setState(() { _dragDx = dx; _dragDy = dy; });
    if (dx < -90) {
      _cancelRec();
    } else if (dy < -75) {
      _snd();
      setState(() { _isLocked = true; _dragDx = 0; _dragDy = 0; });
    }
  }

  void _onMicEnd(LongPressEndDetails details) {
    if (_isRec && !_isLocked) _sendVoice();
  }

  Future<void> _pauseRec() async {
    _snd();
    if (_isPaused) { await _rec.resume(); setState(() => _isPaused = false); }
    else { await _rec.pause(); setState(() => _isPaused = true); }
  }

  Future<void> _cancelRec() async {
    _snd();
    _timer?.cancel();
    final p = await _rec.stop();
    if (p != null && File(p).existsSync()) File(p).deleteSync();
    setState(() { _isRec = false; _isLocked = false; _isPaused = false; _sec = 0; _dragDx = 0; _dragDy = 0; });
  }

  Future<void> _sendVoice() async {
    _snd();
    _timer?.cancel();
    final d = _dur(_sec), once = _isViewOnce;
    final p = await _rec.stop();
    setState(() { _isRec = false; _isLocked = false; _isPaused = false; _sec = 0; _dragDx = 0; _dragDy = 0; });
    if (p == null || !File(p).existsSync()) return;
    final b64 = base64Encode(await File(p).readAsBytes());
    File(p).deleteSync();
    final uid = _auth.currentUser?.uid ?? 'guest';
    await _db.collection('chats').doc(widget.chatId).collection('messages').add({
      'senderId': uid, 'type': 'voice', 'audioData': b64, 'duration': d,
      'isSeen': false, 'viewOnce': once, 'opened': false, 'deletedFor': [], 'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _playVoice(String id, Map<String, dynamic> d, bool isMe) async {
    _snd();
    if (d['viewOnce'] == true && d['opened'] == true) return;
    if (_playingId == id) { await _player.stop(); setState(() => _playingId = null); return; }
    if (!isMe) await _db.collection('chats').doc(widget.chatId).collection('messages').doc(id).update({'opened': true, 'isSeen': true});
    final f = File('${(await getTemporaryDirectory()).path}/p_$id.m4a');
    await f.writeAsBytes(base64Decode(d['audioData'] ?? ''));
    setState(() => _playingId = id);
    await _player.play(DeviceFileSource(f.path));
  }

  void _sendText() async {
    _snd();
    if (_msgCtrl.text.trim().isEmpty) return;
    final txt = _msgCtrl.text.trim();
    final uid = _auth.currentUser?.uid ?? 'guest';
    _msgCtrl.clear();
    await _db.collection('chats').doc(widget.chatId).collection('messages').add({
      'senderId': uid, 'type': 'text', 'text': txt, 'isSeen': false, 'deletedFor': [], 'timestamp': FieldValue.serverTimestamp(),
    });
  }

  void _menu(DocumentReference ref, bool isMe, String uid) {
    _snd();
    showModalBottomSheet(context: context, builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      if (isMe) ListTile(leading: const Icon(Icons.undo, color: Colors.orange), title: const Text('Unsend (د دواړو لپاره پاکول)'), onTap: () async { Navigator.pop(ctx); await ref.delete(); }),
      ListTile(leading: const Icon(Icons.delete, color: Colors.red), title: const Text('Delete for me (زما له خوا پاکول)'), onTap: () async { Navigator.pop(ctx); await ref.update({'deletedFor': FieldValue.arrayUnion([uid])}); }),
    ])));
  }

  Future<void> _block(String uid, bool blk) async {
    _snd();
    final doc = _db.collection('users').doc(uid);
    await doc.set({'blocked': blk ? FieldValue.arrayRemove([widget.receiverId]) : FieldValue.arrayUnion([widget.receiverId])}, SetOptions(merge: true));
  }
  @override
  Widget build(BuildContext context) {
    final uid = _auth.currentUser?.uid ?? 'guest';
    return Directionality(
      textDirection: AppLanguage.textDirection,
      child: StreamBuilder<DocumentSnapshot>(
        stream: _db.collection('users').doc(uid).snapshots(),
        builder: (ctx, mySnap) {
          final blk = List<String>.from(((mySnap.data?.data() as Map<String, dynamic>?) ?? {})['blocked'] ?? []).contains(widget.receiverId);
          return Scaffold(
            backgroundColor: const Color(0xFFECE5DD),
            appBar: AppBar(
              backgroundColor: const Color(0xFF075E54),
              foregroundColor: Colors.white,
              title: StreamBuilder<DocumentSnapshot>(
                stream: _db.collection('users').doc(widget.receiverId).snapshots(),
                builder: (ctx, uSnap) {
                  final u = (uSnap.data?.data() as Map<String, dynamic>?) ?? {};
                  final st = u['isOnline'] == true ? 'Online (آنلاین)' : (u['lastSeen'] != null ? 'Last seen ${_clk(u['lastSeen'])}' : 'Offline');
                  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(widget.receiverName, style: const TextStyle(fontSize: 17)),
                    Text(st, style: const TextStyle(fontSize: 12, color: Colors.white70)),
                  ]);
                },
              ),
              actions: [
                IconButton(icon: const Icon(Icons.call), onPressed: () { _snd(); Navigator.push(context, MaterialPageRoute(builder: (_) => CallScreen(roomId: widget.chatId, isCaller: true, isVideo: false, receiverName: widget.receiverName))); }),
                IconButton(icon: const Icon(Icons.videocam), onPressed: () { _snd(); Navigator.push(context, MaterialPageRoute(builder: (_) => CallScreen(roomId: widget.chatId, isCaller: true, isVideo: true, receiverName: widget.receiverName))); }),
                PopupMenuButton<String>(onSelected: (_) => _block(uid, blk), itemBuilder: (_) => [PopupMenuItem(value: 'b', child: Text(blk ? 'Unblock (بلاک خلاصول)' : 'Block (بلاک کول)'))]),
              ],
            ),
            body: Column(children: [
              if (_isUploading) const LinearProgressIndicator(color: Color(0xFF00A884)),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _db.collection('chats').doc(widget.chatId).collection('messages').orderBy('timestamp', descending: true).snapshots(),
                  builder: (ctx, snap) {
                    if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                    final msgs = snap.data!.docs.where((doc) => !List<String>.from((doc.data() as Map<String, dynamic>)['deletedFor'] ?? []).contains(uid)).toList();
                    return ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.all(10),
                      itemCount: msgs.length,
                      itemBuilder: (ctx, i) {
                        final d = msgs[i].data() as Map<String, dynamic>;
                        final isMe = d['senderId'] == uid, seen = d['isSeen'] == true;
                        if (!isMe && !seen) msgs[i].reference.update({'isSeen': true});
                        final type = d['type'] ?? 'text';
                        final once = d['viewOnce'] == true, open = d['opened'] == true;
                        return Align(
                          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                          child: GestureDetector(
                            onLongPress: () => _menu(msgs[i].reference, isMe, uid),
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              padding: type == 'sticker' ? const EdgeInsets.all(4) : const EdgeInsets.fromLTRB(12, 8, 10, 6),
                              decoration: type == 'sticker' ? null : BoxDecoration(color: isMe ? const Color(0xFFDCF8C6) : Colors.white, borderRadius: BorderRadius.circular(14)),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
                                if (type == 'sticker' || type == 'image' || type == 'doc')
                                  ChatMedia.buildBubble(context, d)
                                else if (type == 'voice' && once)
                                  InkWell(onTap: () => _playVoice(msgs[i].id, d, isMe), child: Row(mainAxisSize: MainAxisSize.min, children: [
                                    Icon(open ? Icons.block : Icons.looks_one, color: open ? Colors.grey : const Color(0xFF00A884), size: 26),
                                    const SizedBox(width: 8),
                                    Text(open ? 'اورېدل شوی غږ' : 'یو ځل اورېدونکی غږ'),
                                  ]))
                                else if (type == 'voice')
                                  Row(mainAxisSize: MainAxisSize.min, children: [
                                    IconButton(padding: EdgeInsets.zero, constraints: const BoxConstraints(), icon: Icon(_playingId == msgs[i].id ? Icons.pause_circle_filled : Icons.play_circle_fill, color: const Color(0xFF075E54), size: 36), onPressed: () => _playVoice(msgs[i].id, d, isMe)),
                                    const SizedBox(width: 6),
                                    const Icon(Icons.graphic_eq, color: Colors.teal, size: 28),
                                    const SizedBox(width: 6),
                                    Text(d['duration'] ?? '0:00', style: const TextStyle(fontSize: 12)),
                                  ])
                                else
                                  Text(d['text'] ?? '', style: const TextStyle(fontSize: 16)),
                                const SizedBox(height: 3),
                                Row(mainAxisSize: MainAxisSize.min, children: [
                                  Text(_clk(d['timestamp'] as Timestamp?), style: const TextStyle(fontSize: 11, color: Colors.black45)),
                                  if (isMe) ...[const SizedBox(width: 4), Icon(Icons.done_all, size: 16, color: seen ? const Color(0xFF00C853) : Colors.grey)],
                                ]),
                              ]),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              if (blk)
                Container(padding: const EdgeInsets.all(12), color: Colors.red.shade100, width: double.infinity, child: const Text('You blocked this user', textAlign: TextAlign.center, style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)))
              else
                SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isRec && _isLocked)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          color: Colors.white,
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            Row(children: [
                              Text(_dur(_sec), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(width: 12),
                              Expanded(child: Icon(_isPaused ? Icons.more_horiz : Icons.graphic_eq, color: _isPaused ? Colors.grey : Colors.red, size: 28)),
                              IconButton(icon: Icon(Icons.looks_one_outlined, color: _isViewOnce ? const Color(0xFF00A884) : Colors.grey, size: 28), onPressed: () { _snd(); setState(() => _isViewOnce = !_isViewOnce); }),
                            ]),
                            const SizedBox(height: 8),
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                              IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red, size: 30), onPressed: _cancelRec),
                              OutlinedButton.icon(onPressed: _pauseRec, icon: Icon(_isPaused ? Icons.mic : Icons.pause, color: Colors.red), label: Text(_isPaused ? 'Resume' : 'Pause')),
                              CircleAvatar(radius: 24, backgroundColor: const Color(0xFF00A884), child: IconButton(icon: const Icon(Icons.send, color: Colors.white), onPressed: _sendVoice)),
                            ]),
                          ]),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          child: Row(children: [
                            Expanded(
                                                           child: _isRec
                                  ? Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                                      child: Row(children: [
                                        const Icon(Icons.mic, color: Colors.red),
                                        const SizedBox(width: 8),
                                        Text(_dur(_sec), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                        const Spacer(),
                                        const Text('< لغوه (Slide) | ^ قلف', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                      ]),
                                    )
                                  : Container(
                                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                                      child: Row(children: [
                                        IconButton(icon: Icon(_showEmoji ? Icons.keyboard : Icons.emoji_emotions_outlined, color: Colors.grey), onPressed: () { _snd(); setState(() => _showEmoji = !_showEmoji); }),
                                        Expanded(child: TextField(controller: _msgCtrl, onTap: () { if (_showEmoji) setState(() => _showEmoji = false); }, decoration: InputDecoration(hintText: AppLanguage.t('write_msg'), border: InputBorder.none))),
                                        IconButton(icon: const Icon(Icons.attach_file, color: Colors.grey), onPressed: () { _snd(); ChatMedia.showAttach(context, widget.chatId, (v) => setState(() => _isUploading = v)); }),
                                        IconButton(icon: const Icon(Icons.camera_alt, color: Colors.grey), onPressed: () { _snd(); ChatMedia.pickImage(context, widget.chatId, ImageSource.camera, (v) => setState(() => _isUploading = v)); }),
                                      ]),
                                    ),
                            ),
                            const SizedBox(width: 8),
                            if (_hasText)
                              CircleAvatar(radius: 24, backgroundColor: const Color(0xFF00A884), child: IconButton(icon: const Icon(Icons.send, color: Colors.white), onPressed: _sendText))

                            else
                              Stack(
                                clipBehavior: Clip.none,
                                alignment: Alignment.bottomCenter,
                                children: [
                                  if (_isRec && !_isLocked)
                                    Positioned(
                                      bottom: 65 + (-_dragDy).clamp(0, 50),
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)]),
                                        child: Column(
                                          children: const [
                                            Icon(Icons.lock_open, color: Color(0xFF00A884), size: 22),
                                            Icon(Icons.keyboard_arrow_up, color: Colors.grey, size: 18),
                                          ],
                                        ),
                                      ),
                                    ),
                                  GestureDetector(
                                    onLongPressStart: (_) => _startHoldRec(),
                                    onLongPressMoveUpdate: _onMicMove,
                                    onLongPressEnd: _onMicEnd,
                                    child: Transform.translate(
                                      offset: Offset(_dragDx.clamp(-80, 0), _dragDy.clamp(-70, 0)),
                                      child: CircleAvatar(radius: _isRec ? 28 : 24, backgroundColor: _isRec ? Colors.red : const Color(0xFF00A884), child: const Icon(Icons.mic, color: Colors.white)),
                                    ),
                                  ),
                                ],
                              ),
                          ]),
                        ),
                      if (_showEmoji)
                        SizedBox(

                          height: 270,
                          child: Column(children: [
                            Container(
                              height: 50,
                              color: Colors.white,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: ChatMedia.stickers.length,
                                itemBuilder: (_, idx) => InkWell(onTap: () { _snd(); ChatMedia.sendSticker(widget.chatId, ChatMedia.stickers[idx]); }, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), child: Text(ChatMedia.stickers[idx], style: const TextStyle(fontSize: 28)))),
                              ),
                            ),
                            Expanded(child: EmojiPicker(textEditingController: _msgCtrl, config: const Config(height: 220))),
                          ]),
                        ),
                    ],
                  ),
                ),
            ]),
          );
        },
      ),
    );
  }
}
