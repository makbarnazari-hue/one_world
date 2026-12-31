import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zego_uikit/zego_uikit.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:audioplayers/audioplayers.dart';
import 'main.dart';

class CallScreen extends StatefulWidget {
  final String? roomId;
  final String? callId;
  final bool isCaller;
  final bool isVideo;
  final String receiverName;

  const CallScreen({
    super.key,
    this.roomId,
    this.callId,
    this.isCaller = true,
    required this.isVideo,
    required this.receiverName,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  final AudioPlayer _tonePlayer = AudioPlayer();
  Timer? _beepTimer;
  bool _stopped = false;

  @override
  void initState() {
    super.initState();
    _startInEarRingback();
  }

  Future<void> _startInEarRingback() async {
    await _tonePlayer.setAudioContext(
      AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: widget.isVideo,
          stayAwake: true,
          contentType: AndroidContentType.speech,
          usageType: AndroidUsageType.voiceCommunicationSignalling,
          audioFocus: AndroidAudioFocus.gainTransient,
        ),
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playAndRecord,
          options: {if (widget.isVideo) AVAudioSessionOptions.defaultToSpeaker},
        ),
      ),
    );
    final wavBytes = _generateDialToneWav();
    _playSingleBeep(wavBytes);
    _beepTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_stopped) _playSingleBeep(wavBytes);
    });
  }

  Future<void> _playSingleBeep(Uint8List bytes) async {
    try {
      await _tonePlayer.stop();
      await _tonePlayer.play(BytesSource(bytes), volume: 0.5);
    } catch (_) {}
  }

  Uint8List _generateDialToneWav() {
    const sampleRate = 8000;
    const durationSec = 1;
    const numSamples = sampleRate * durationSec;
    final dataSize = numSamples * 2;
    final byteData = ByteData(44 + dataSize);

    void writeStr(int offset, String s) {
      for (int i = 0; i < s.length; i++) {
        byteData.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeStr(0, 'RIFF');
    byteData.setUint32(4, 36 + dataSize, Endian.little);
    writeStr(8, 'WAVE');
    writeStr(12, 'fmt ');
    byteData.setUint32(16, 16, Endian.little);
    byteData.setUint16(20, 1, Endian.little);
    byteData.setUint16(22, 1, Endian.little);
    byteData.setUint32(24, sampleRate, Endian.little);
    byteData.setUint32(28, sampleRate * 2, Endian.little);
    byteData.setUint16(32, 2, Endian.little);
    byteData.setUint16(34, 16, Endian.little);
    writeStr(36, 'data');
    byteData.setUint32(40, dataSize, Endian.little);

    for (int i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      final sample = (sin(2 * pi * 425 * t) * 12000).toInt();
      byteData.setInt16(44 + i * 2, sample, Endian.little);
    }
    return byteData.buffer.asUint8List();
  }

  void _stopRingback() {
    if (_stopped) return;
    _stopped = true;
    _beepTimer?.cancel();
    _tonePlayer.stop();
  }

  @override
  void dispose() {
    _stopRingback();
    _tonePlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid ?? 'guest_${DateTime.now().millisecondsSinceEpoch}';
    final uname = user?.displayName ?? user?.email ?? 'One World User';
    final activeRoomId = widget.roomId ?? widget.callId ?? 'room_default';

    final config = widget.isVideo
        ? ZegoUIKitPrebuiltCallConfig.oneOnOneVideoCall()
        : ZegoUIKitPrebuiltCallConfig.oneOnOneVoiceCall();

    config.duration.isVisible = false;
    config.topMenuBar.isVisible = true;
    config.topMenuBar.title = widget.receiverName;

    return StreamBuilder<List<ZegoUIKitUser>>(
      stream: ZegoUIKit().getUserListStream(),
      builder: (context, snapshot) {
        final users = snapshot.data ?? [];
        final otherJoined = users.any((u) => u.id != uid);

        if (otherJoined) {
          _stopRingback();
          config.duration.isVisible = true;
        }

        return Stack(
          children: [
            ZegoUIKitPrebuiltCall(
              appID: zegoAppID,
              appSign: zegoAppSign,
              userID: uid,
              userName: uname,
              callID: activeRoomId,
              config: config,
            ),
            if (!otherJoined)
              Positioned(
                top: 70,
                left: 0,
                right: 0,
                child: Material(
                  color: Colors.transparent,
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 42,
                        backgroundColor: const Color(0xFF0077E6),
                        child: Text(
                          widget.receiverName.isNotEmpty ? widget.receiverName[0].toUpperCase() : 'U',
                          style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.receiverName,
                        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(12)),
                        child: const Text(
                          'Calling... (زنګ روان دی)',
                          style: TextStyle(color: Color(0xFF80D8FF), fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
