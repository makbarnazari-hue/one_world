import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'app_language.dart';

class CallScreen extends StatefulWidget {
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
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  final RTCVideoRenderer _localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer _remoteRenderer = RTCVideoRenderer();
  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;

  bool _isMuted = false;
  bool _isCameraOff = false;
  int _selectedFilterIndex = 0;

  List<Map<String, dynamic>> get _filters => [
    {'name': AppLanguage.t('f_normal'), 'matrix': null},
    {
      'name': AppLanguage.t('f_bw'),
      'matrix': <double>[
        0.21, 0.72, 0.07, 0, 0,
        0.21, 0.72, 0.07, 0, 0,
        0.21, 0.72, 0.07, 0, 0,
        0, 0, 0, 1, 0,
      ]
    },
    {
      'name': AppLanguage.t('f_bright'),
      'matrix': <double>[
        1.2, 0, 0, 0, 20,
        0, 1.2, 0, 0, 20,
        0, 0, 1.2, 0, 20,
        0, 0, 0, 1, 0,
      ]
    },
  ];

  @override
  void initState() {
    super.initState();
    _initWebRTC();
  }

  Future<void> _initWebRTC() async {
    await _localRenderer.initialize();
    await _remoteRenderer.initialize();

    _localStream = await navigator.mediaDevices.getUserMedia({
      'audio': true,
      'video': widget.isVideo ? {'facingMode': 'user'} : false,
    });
    _localRenderer.srcObject = _localStream;

    final config = {
      'iceServers': [
        {'urls': 'stun:stun.l.' 'google.com:19302'},
      ]
    };

    _peerConnection = await createPeerConnection(config);
    _localStream?.getTracks().forEach((t) => _peerConnection?.addTrack(t, _localStream!));

    _peerConnection?.onTrack = (event) {
      if (event.streams.isNotEmpty) {
        setState(() => _remoteRenderer.srcObject = event.streams[0]);
      }
    };

    final roomRef = FirebaseFirestore.instance.collection('calls').doc(widget.roomId);

    if (widget.isCaller) {
      _peerConnection?.onIceCandidate = (c) => roomRef.collection('callerCandidates').add(c.toMap());
      var offer = await _peerConnection!.createOffer();
      await _peerConnection!.setLocalDescription(offer);
      await roomRef.set({'offer': {'type': offer.type, 'sdp': offer.sdp}, 'isVideo': widget.isVideo});

      roomRef.snapshots().listen((snap) async {
        final data = snap.data();
        if (data != null && data['answer'] != null) {
          await _peerConnection?.setRemoteDescription(
            RTCSessionDescription(data['answer']['sdp'], data['answer']['type']),
          );
        }
      });

      roomRef.collection('calleeCandidates').snapshots().listen((snap) {
        for (var change in snap.docChanges) {
          if (change.type == DocumentChangeType.added) {
            final d = change.doc.data()!;
            _peerConnection?.addCandidate(RTCIceCandidate(d['candidate'], d['sdpMid'], d['sdpMLineIndex']));
          }
        }
      });
    } else {
      _peerConnection?.onIceCandidate = (c) => roomRef.collection('calleeCandidates').add(c.toMap());
      final snap = await roomRef.get();
      if (snap.exists) {
        final offer = snap.data()!['offer'];
        await _peerConnection?.setRemoteDescription(RTCSessionDescription(offer['sdp'], offer['type']));
        var answer = await _peerConnection!.createAnswer();
        await _peerConnection!.setLocalDescription(answer);
        await roomRef.update({'answer': {'type': answer.type, 'sdp': answer.sdp}});

        roomRef.collection('callerCandidates').snapshots().listen((s) {
          for (var change in s.docChanges) {
            if (change.type == DocumentChangeType.added) {
              final d = change.doc.data()!;
              _peerConnection?.addCandidate(RTCIceCandidate(d['candidate'], d['sdpMid'], d['sdpMLineIndex']));
            }
          }
        });
      }
    }
    setState(() {});
  }

  void _endCall() async {
    _localStream?.getTracks().forEach((t) => t.stop());
    await _peerConnection?.close();
    await FirebaseFirestore.instance.collection('calls').doc(widget.roomId).delete();
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _localRenderer.dispose();
    _remoteRenderer.dispose();
    _localStream?.dispose();
    _peerConnection?.dispose();
    super.dispose();
  }

  Widget _applyFilter(Widget child) {
    final matrix = _filters[_selectedFilterIndex]['matrix'];
    return matrix == null ? child : ColorFiltered(colorFilter: ColorFilter.matrix(matrix), child: child);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: widget.isVideo
                ? _applyFilter(RTCVideoView(_remoteRenderer, objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover))
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(widget.receiverName, style: const TextStyle(color: Colors.white, fontSize: 24)),
                        const SizedBox(height: 8),
                        Text(AppLanguage.t('voice_call'), style: const TextStyle(color: Colors.white70, fontSize: 16)),
                      ],
                    ),
                  ),
          ),
          if (widget.isVideo)
            Positioned(
              top: 50,
              right: 20,
              width: 100,
              height: 150,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _applyFilter(RTCVideoView(_localRenderer, mirror: true, objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover)),
              ),
            ),
          if (widget.isVideo)
            Positioned(
              bottom: 100,
              left: 16,
              right: 16,
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                itemBuilder: (c, i) => GestureDetector(
                  onTap: () => setState(() => _selectedFilterIndex = i),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: _selectedFilterIndex == i ? Colors.teal : Colors.black54,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(_filters[i]['name'], style: const TextStyle(color: Colors.white)),
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: Icon(_isMuted ? Icons.mic_off : Icons.mic, color: Colors.white, size: 30),
                  onPressed: () {
                    setState(() => _isMuted = !_isMuted);
                    _localStream?.getAudioTracks().forEach((t) => t.enabled = !_isMuted);
                  },
                ),
                if (widget.isVideo)
                  IconButton(
                    icon: Icon(_isCameraOff ? Icons.videocam_off : Icons.videocam, color: Colors.white, size: 30),
                    onPressed: () {
                      setState(() => _isCameraOff = !_isCameraOff);
                      _localStream?.getVideoTracks().forEach((t) => t.enabled = !_isCameraOff);
                    },
                  ),
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.red,
                  child: IconButton(icon: const Icon(Icons.call_end, color: Colors.white), onPressed: _endCall),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
