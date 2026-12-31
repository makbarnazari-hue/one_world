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
  Duration _pos = Duration.zero, _total = const Duration(seconds: 1);

  @override
  void initState() {
    super.initState();
    _msgCtrl.addListener(() => setState(() => _hasText = _msgCtrl.text.trim().isNotEmpty));
    _player.onPositionChanged.listen((p) { if (mounted) setState(() => _pos = p); });
    _player.onDurationChanged.listen((d) { if (mounted && d.inMilliseconds > 0) setState(() => _total = d); });
    _player.onPlayerComplete.listen((_) { if (mounted) setState(() { _playingId = null; _pos = Duration.zero; }); });
  }

  @override
  void dispose() {
    _timer?.cancel(); _rec.dispose(); _player.dispose(); _msgCtrl.dispose();
    super.dispose();
  }

  void _snd() { SystemSound.play(SystemSoundType.click); HapticFeedback.lightImpact(); }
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
    setState(() { _isRec = true; _isLocked = false; _isPaused = false; _isViewOnce = false; _sec = 0; _dragDx = 0; _dragDy = 0; _showEmoji = false; });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) { if (!_isPaused && mounted) setState(() => _sec++); });
  }

  void _onMicMove(LongPressMoveUpdateDetails d) {
    if (!_isRec || _isLocked) return;
    setState(() { _dragDx = d.offsetFromOrigin.dx; _dragDy = d.offsetFromOrigin.dy; });
    if (_dragDx < -75) { _cancelRec(); }
    else if (_dragDy < -60) { _snd(); setState(() { _isLocked = true; _dragDx = 0; _dragDy = 0; }); }
  }

  void _onMicEnd(LongPressEndDetails d) { if (_isRec && !_isLocked) _stopAndSendRec(); }

  Future<void> _togglePauseRec() async {
    _snd();
    _isPaused ? await _rec.resume() : await _rec.pause();
    setState(() => _isPaused = !_isPaused);
  }

  Future<void> _cancelRec() async {
    _snd(); _timer?.cancel();
    final p = await _rec.stop();
    if (p != null && File(p).existsSync()) File(p).deleteSync();
    setState(() { _isRec = false; _isLocked = false; _isPaused = false; _sec = 0; });
  }

  Future<void> _stopAndSendRec() async {
    _snd(); _timer?.cancel();
    final path = await _rec.stop();
    final durText = _dur(_sec);
    setState(() { _isRec = false; _isLocked = false; _isPaused = false; _sec = 0; });
    if (path == null || !File(path).existsSync()) return;
    setState(() => _isUploading = true);
    try {
      final b64 = base64Encode(await File(path).readAsBytes());
      final user = _auth.currentUser;
      await _db.collection('chats').doc(widget.chatId).collection('messages').add({
        'senderId': user?.uid ?? 'guest', 'senderPhoto': user?.photoURL ?? '', 'type': 'voice',
        'voiceData': b64, 'duration': durText, 'isSeen': false, 'deletedFor': [], 'timestamp': FieldValue.serverTimestamp(),
      });
    } finally { if (mounted) setState(() => _isUploading = false); }
  }

  Future<void> _sendText() async {
    final txt = _msgCtrl.text.trim();
    if (txt.isEmpty) return;
    _snd(); _msgCtrl.clear();
    await _db.collection('chats').doc(widget.chatId).collection('messages').add({
      'senderId': _auth.currentUser?.uid ?? 'guest', 'type': 'text', 'text': txt,
      'isSeen': false, 'deletedFor': [], 'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _playVoice(String id, String? b64) async {
    if (b64 == null || b64.isEmpty) return;
    if (_playingId == id) { await _player.pause(); setState(() => _playingId = null); return; }
    final dir = await getTemporaryDirectory();
    final f = File('${dir.path}/play_$id.m4a');
    await f.writeAsBytes(base64Decode(b64));
    await _player.play(DeviceFileSource(f.path));
    setState(() { _playingId = id; _pos = Duration.zero; });
  }
  Widget _micAvatar(String? url) {
    return Stack(alignment: Alignment.bottomRight, children: [
      CircleAvatar(radius: 21, backgroundColor: Colors.grey.shade300,
        backgroundImage: (url != null && url.isNotEmpty) ? NetworkImage(url) : null,
        child: (url == null || url.isEmpty) ? const Icon(Icons.person, color: Colors.white) : null),
      const CircleAvatar(radius: 8.5, backgroundColor: Colors.white, child: Icon(Icons.mic, size: 13, color: Color(0xFF00A884))),
    ]);
  }

  Widget _buildVoiceBubble(String id, Map<String, dynamic> d, bool isMe) {
    final isPlaying = _playingId == id;
    final progress = isPlaying ? (_pos.inMilliseconds / _total.inMilliseconds).clamp(0.0, 1.0) : 0.0;
    return Container(
      width: 260, padding: const EdgeInsets.fromLTRB(8, 8, 10, 6),
      child: Row(children: [
        if (isMe) ...[_micAvatar(d['senderPhoto']), const SizedBox(width: 4)],
        GestureDetector(onTap: () => _playVoice(id, d['voiceData']),
          child: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.grey.shade700, size: 36)),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SliderTheme(
            data: SliderThemeData(trackHeight: 2.5, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6), overlayShape: SliderComponentShape.noOverlay),
            child: Slider(value: progress, activeColor: const Color(0xFF00A884), inactiveColor: Colors.grey.shade400,
              onChanged: (v) { if (isPlaying) _player.seek(Duration(milliseconds: (v * _total.inMilliseconds).toInt())); })),
          const SizedBox(height: 4),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(isPlaying ? _dur(_pos.inSeconds) : (d['duration'] ?? '0:03'), style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
            Row(children: [
              Text(_clk(d['timestamp']), style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
              if (isMe) ...[const SizedBox(width: 3), Icon(Icons.done_all, size: 15, color: (d['isSeen'] == true) ? const Color(0xFF53BDEB) : Colors.grey)],
            ]),
          ]),
        ])),
        if (!isMe) ...[const SizedBox(width: 4), _micAvatar(d['senderPhoto'])],
      ]),
    );
  }

  Widget _buildLockedRecordingPanel() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20)), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)]),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Text(_dur(_sec), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
          const SizedBox(width: 12),
          const Expanded(child: Icon(Icons.graphic_eq, color: Colors.black54, size: 28)),
          IconButton(icon: Icon(Icons.looks_one_outlined, color: _isViewOnce ? const Color(0xFF00A884) : Colors.black54), onPressed: () => setState(() => _isViewOnce = !_isViewOnce)),
        ]),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          CircleAvatar(backgroundColor: Colors.red.withValues(alpha: 0.1), child: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: _cancelRec)),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.grey.shade200, foregroundColor: Colors.black87, elevation: 0, shape: const StadiumBorder(), padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10)),
            onPressed: _togglePauseRec, icon: Icon(_isPaused ? Icons.mic : Icons.pause), label: Text(_isPaused ? 'Resume' : 'Pause')),
          GestureDetector(onTap: _stopAndSendRec, child: const CircleAvatar(radius: 24, backgroundColor: Color(0xFF00A884), child: Icon(Icons.send, color: Colors.white, size: 22))),
        ]),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final myUid = _auth.currentUser?.uid ?? 'guest';
    return Scaffold(
      backgroundColor: const Color(0xFFECE5DD),
      appBar: AppBar(
        backgroundColor: const Color(0xFF075E54), foregroundColor: Colors.white, titleSpacing: 0,
        title: Row(children: [
          const CircleAvatar(radius: 18, backgroundColor: Colors.white24, child: Icon(Icons.person, color: Colors.white)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.receiverName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Text('Online', style: TextStyle(fontSize: 12, color: Colors.white70)),
          ])),
        ]),
        actions: [
          IconButton(icon: const Icon(Icons.call), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => CallScreen(callId: widget.chatId, receiverName: widget.receiverName, isVideo: false)))),
          IconButton(icon: const Icon(Icons.videocam), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => CallScreen(callId: widget.chatId, receiverName: widget.receiverName, isVideo: true)))),
        ],
      ),
      body: Column(children: [
        if (_isUploading) const LinearProgressIndicator(color: Color(0xFF00A884)),
        Expanded(child: StreamBuilder(
          stream: _db.collection('chats').doc(widget.chatId).collection('messages').orderBy('timestamp', descending: true).snapshots(),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final docs = snap.data!.docs;
            return ListView.builder(reverse: true, padding: const EdgeInsets.all(10), itemCount: docs.length, itemBuilder: (context, i) {
              final doc = docs[i]; final d = doc.data() as Map<String, dynamic>; final isMe = d['senderId'] == myUid;
              return Align(alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(color: isMe ? const Color(0xFFD9FDD3) : Colors.white, borderRadius: BorderRadius.circular(14)),
                  child: d['type'] == 'voice' ? _buildVoiceBubble(doc.id, d, isMe) : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: d['type'] == 'text' ? Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text(d['text'] ?? '', style: const TextStyle(fontSize: 16)),
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(_clk(d['timestamp']), style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                        if (isMe) ...[const SizedBox(width: 3), Icon(Icons.done_all, size: 15, color: (d['isSeen'] == true) ? const Color(0xFF53BDEB) : Colors.grey)],
                      ]),
                    ]) : ChatMedia.buildBubble(context, d),
                  ),
                ));
            });
          },
        )),
        if (_isLocked) _buildLockedRecordingPanel() else Padding(
          padding: const EdgeInsets.fromLTRB(6, 4, 6, 8),
          child: Row(children: [
            Expanded(child: Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26)),
              child: _isRec ? Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), child: Row(children: [
                const Icon(Icons.mic, color: Colors.red), const SizedBox(width: 8),
                Text(_dur(_sec), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const Spacer(), const Text('< لغوه (Slide) | ^ قلف', style: TextStyle(color: Colors.grey)),
              ])) : Row(children: [
                IconButton(icon: Icon(_showEmoji ? Icons.keyboard : Icons.emoji_emotions_outlined, color: Colors.grey), onPressed: () => setState(() => _showEmoji = !_showEmoji)),
                Expanded(child: TextField(controller: _msgCtrl, onTap: () { if (_showEmoji) setState(() => _showEmoji = false); },
                  decoration: const InputDecoration(hintText: 'Message', hintStyle: TextStyle(color: Colors.grey, fontSize: 16), border: InputBorder.none))),
                IconButton(icon: const Icon(Icons.attach_file, color: Colors.grey), onPressed: () => ChatMedia.showAttach(context, widget.chatId, (v) => setState(() => _isUploading = v))),
                IconButton(icon: const Icon(Icons.camera_alt, color: Colors.grey), onPressed: () => ChatMedia.pickImage(context, widget.chatId, ImageSource.camera, (v) => setState(() => _isUploading = v))),
              ]),
            )),
            const SizedBox(width: 6),
            if (_hasText) GestureDetector(onTap: _sendText, child: const CircleAvatar(radius: 24, backgroundColor: Color(0xFF00A884), child: Icon(Icons.send, color: Colors.white, size: 22)))
            else Stack(clipBehavior: Clip.none, alignment: Alignment.bottomCenter, children: [
              if (_isRec && !_isLocked) Positioned(bottom: 65 + (-_dragDy).clamp(0, 50), child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: const Column(children: [Icon(Icons.lock_open, color: Color(0xFF00A884), size: 22), Icon(Icons.keyboard_arrow_up, color: Colors.grey, size: 18)]))),
              GestureDetector(onLongPressStart: (d) => _startHoldRec(), onLongPressMoveUpdate: _onMicMove, onLongPressEnd: _onMicEnd,
                child: Transform.translate(offset: Offset(_dragDx.clamp(-80, 0), _dragDy.clamp(-70, 0)),
                child: CircleAvatar(radius: _isRec ? 28 : 24, backgroundColor: const Color(0xFF00A884), child: const Icon(Icons.mic, color: Colors.white, size: 24)))),
            ]),
          ]),
        ),
        if (_showEmoji) SizedBox(height: 270, child: Column(children: [
          Container(height: 50, color: Colors.white, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: ChatMedia.stickers.length,
            itemBuilder: (c, idx) => InkWell(onTap: () { _snd(); ChatMedia.sendSticker(widget.chatId, ChatMedia.stickers[idx]); },
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Center(child: Text(ChatMedia.stickers[idx], style: const TextStyle(fontSize: 28))))))),
          Expanded(child: EmojiPicker(textEditingController: _msgCtrl)),
        ])),
      ]),
    );
  }
}
