import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zego_uikit/zego_uikit.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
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
  @override
  void initState() {
    super.initState();
    FlutterRingtonePlayer().play(
      android: AndroidSounds.ringtone,
      ios: IosSounds.electronic,
      looping: true,
      volume: 1.0,
      asAlarm: false,
    );
  }

  @override
  void dispose() {
    FlutterRingtonePlayer().stop();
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
          FlutterRingtonePlayer().stop();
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
                        backgroundColor: const Color(0xFFD4AF37),
                        child: Text(
                          widget.receiverName.isNotEmpty ? widget.receiverName[0].toUpperCase() : 'U',
                          style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.black),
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
                          style: TextStyle(color: Color(0xFFD4AF37), fontSize: 15),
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
