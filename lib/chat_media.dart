import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

class ChatMedia {
  static const List<String> stickers = [
    '❤️', '😂', '👍', '🎉', '🔥', '🙏', '🌹', '😍', '🤝', '👏', '🥳', '💯'
  ];

  static Future<void> sendSticker(String chatId, String sticker) async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
    await FirebaseFirestore.instance.collection('chats').doc(chatId).collection('messages').add({
      'senderId': uid, 'type': 'sticker', 'text': sticker,
      'isSeen': false, 'deletedFor': [], 'timestamp': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> pickImage(String chatId, ImageSource src, Function(bool) onLoad) async {
    final p = await ImagePicker().pickImage(source: src, imageQuality: 70);
    if (p == null) return;
    onLoad(true);
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
      final ref = FirebaseStorage.instance.ref('chats/$chatId/img_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(File(p.path));
      final url = await ref.getDownloadURL();
      await FirebaseFirestore.instance.collection('chats').doc(chatId).collection('messages').add({
        'senderId': uid, 'type': 'image', 'fileUrl': url,
        'isSeen': false, 'deletedFor': [], 'timestamp': FieldValue.serverTimestamp(),
      });
    } finally {
      onLoad(false);
    }
  }

  static Future<void> pickDoc(String chatId, Function(bool) onLoad) async {
    final r = await FilePicker.platform.pickFiles();
    if (r == null || r.files.single.path == null) return;
    onLoad(true);
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
      final name = r.files.single.name;
      final ref = FirebaseStorage.instance.ref('chats/$chatId/doc_${DateTime.now().millisecondsSinceEpoch}_$name');
      await ref.putFile(File(r.files.single.path!));
      final url = await ref.getDownloadURL();
      await FirebaseFirestore.instance.collection('chats').doc(chatId).collection('messages').add({
        'senderId': uid, 'type': 'doc', 'fileUrl': url, 'fileName': name,
        'isSeen': false, 'deletedFor': [], 'timestamp': FieldValue.serverTimestamp(),
      });
    } finally {
      onLoad(false);
    }
  }

  static void showAttach(BuildContext context, String chatId, Function(bool) onLoad) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _btn(Icons.photo, 'ګالري', Colors.purple, () { Navigator.pop(ctx); pickImage(chatId, ImageSource.gallery, onLoad); }),
              _btn(Icons.camera_alt, 'کمره', Colors.pink, () { Navigator.pop(ctx); pickImage(chatId, ImageSource.camera, onLoad); }),
              _btn(Icons.insert_drive_file, 'فایل', Colors.indigo, () { Navigator.pop(ctx); pickDoc(chatId, onLoad); }),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _btn(IconData ic, String lbl, Color c, VoidCallback tap) {
    return InkWell(
      onTap: tap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(radius: 26, backgroundColor: c, child: Icon(ic, color: Colors.white)),
          const SizedBox(height: 6),
          Text(lbl),
        ],
      ),
    );
  }

  static Widget buildBubble(BuildContext context, Map<String, dynamic> d) {
    final t = d['type'];
    if (t == 'sticker') return Text(d['text'] ?? '❤️', style: const TextStyle(fontSize: 60));
    if (t == 'image') return ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.network(d['fileUrl'] ?? '', width: 200, height: 200, fit: BoxFit.cover));
    return InkWell(
      onTap: () {
        Clipboard.setData(ClipboardData(text: d['fileUrl'] ?? ''));
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لینک کاپي شو')));
      },
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.insert_drive_file, color: Colors.indigo),
        const SizedBox(width: 6),
        Flexible(child: Text(d['fileName'] ?? 'File', style: const TextStyle(decoration: TextDecoration.underline))),
      ]),
    );
  }
}
