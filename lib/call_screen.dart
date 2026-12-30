import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'main.dart';

class CallScreen extends StatelessWidget {
  final String roomId;
  final bool isCaller;
  final bool isVideo;
  final String receiverName;

  const CallScreen({
    super.key,
    required this.roomId,
    required this.isCaller,
    required this.isVideo,
    required this.receiverName,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid ?? 'guest_${DateTime.now().millisecondsSinceEpoch}';
    final uname = user?.displayName ?? user?.email ?? 'One World User';

    return ZegoUIKitPrebuiltCall(
      appID: zegoAppID,
      appSign: zegoAppSign,
      userID: uid,
      userName: uname,
      callID: roomId,
      config: isVideo
          ? ZegoUIKitPrebuiltCallConfig.oneOnOneVideoCall()
          : ZegoUIKitPrebuiltCallConfig.oneOnOneVoiceCall(),
    );
  }
}
