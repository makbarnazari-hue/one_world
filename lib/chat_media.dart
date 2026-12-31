import 'dart:convert';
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

  static Future<void> _saveMsg(String chatId, Map<String, dynamic> data) async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
    await FirebaseFirestore.instance.collection('chats').doc(chatId).collection('messages').add({
      'senderId': uid,
      'isSeen': false,
      'deletedFor': [],
      'timestamp': FieldValue.serverTimestamp(),
      ...data,
    });
  }

  static Future<void> sendSticker(String chatId, String sticker) async {
    await _saveMsg(chatId, {'type': 'sticker', 'text': sticker});
  }

  static Future<void> pickImage(BuildContext context, String chatId, ImageSource src, Function(bool) onLoad) async {
    final p = await ImagePicker().pickImage(source: src, imageQuality: 35, maxWidth: 800);
    if (p == null) return;
    onLoad(true);
    try {
      final bytes = await File(p.path).readAsBytes();
      final b64 = base64Encode(bytes);
      await _saveMsg(chatId, {'type': 'image', 'imgData': b64});
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تېروتنه: $e')));
    } finally {
      onLoad(false);
    }
  }

  static Future<void> pickVideo(BuildContext context, String chatId, Function(bool) onLoad) async {
    final v = await ImagePicker().pickVideo(source: ImageSource.gallery, maxDuration: const Duration(seconds: 30));
    if (v == null) return;
    onLoad(true);
    try {
      final ref = FirebaseStorage.instance.ref('chats/$chatId/vid_${DateTime.now().millisecondsSinceEpoch}.mp4');
      await ref.putFile(File(v.path));
      final url = await ref.getDownloadURL();
      await _saveMsg(chatId, {'type': 'video', 'fileUrl': url, 'fileName': v.name});
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ویډیو اپلوډ نه شوه، Firebase Storage وګورئ')));
    } finally {
      onLoad(false);
    }
  }

  static Future<void> pickDoc(BuildContext context, String chatId, Function(bool) onLoad) async {
    final r = await FilePicker.pickFile();
    if (r == null || r.path == null) return;
    onLoad(true);
    try {
      final ref = FirebaseStorage.instance.ref('chats/$chatId/doc_${DateTime.now().millisecondsSinceEpoch}_${r.name}');
      await ref.putFile(File(r.path!));
      final url = await ref.getDownloadURL();
      await _saveMsg(chatId, {'type': 'doc', 'fileUrl': url, 'fileName': r.name});
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('فایل اپلوډ نه شو')));
    } finally {
      onLoad(false);
    }
  }

  static void showTransferDialog(BuildContext context, String chatId) {
    final amtCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1710),
        title: const Text('Transfer / والټ پیسې لېږل', style: TextStyle(color: Color(0xFFD4AF37))),
        content: TextField(
          controller: amtCtrl,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(hintText: 'مقدار ولیکئ (مثلاً: 500 AFN)', hintStyle: TextStyle(color: Colors.white54)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('لغوه', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37)),
            onPressed: () async {
              final amt = amtCtrl.text.trim();
              if (amt.isEmpty) return;
              Navigator.pop(ctx);
              await _saveMsg(chatId, {'type': 'transfer', 'amount': amt});
            },
            child: const Text('لېږل', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  static void showAttach(BuildContext context, String chatId, Function(bool) onLoad) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1710),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            spacing: 24,
            runSpacing: 18,
            alignment: WrapAlignment.center,
            children: [
              _btn(Icons.insert_drive_file, 'Document', Colors.indigo, () { Navigator.pop(ctx); pickDoc(context, chatId, onLoad); }),
              _btn(Icons.photo, 'Gallery', Colors.purple, () { Navigator.pop(ctx); pickImage(context, chatId, ImageSource.gallery, onLoad); }),
              _btn(Icons.videocam, 'Video', Colors.redAccent, () { Navigator.pop(ctx); pickVideo(context, chatId, onLoad); }),
              _btn(Icons.camera_alt, 'Camera', Colors.pink, () { Navigator.pop(ctx); pickImage(context, chatId, ImageSource.camera, onLoad); }),
              _btn(Icons.account_balance_wallet, 'Transfer', const Color(0xFFD4AF37), () { Navigator.pop(ctx); showTransferDialog(context, chatId); }),
              _btn(Icons.location_on, 'Location', Colors.green, () { Navigator.pop(ctx); _saveMsg(chatId, {'type': 'text', 'text': '📍 زما اوسنی موقعیت (Kandahar, Afghanistan)'}); }),
              _btn(Icons.person, 'Contact', Colors.blue, () { Navigator.pop(ctx); _saveMsg(chatId, {'type': 'text', 'text': '👤 Contact: ${FirebaseAuth.instance.currentUser?.phoneNumber ?? "One World User"}'}); }),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _btn(IconData ic, String lbl, Color c, VoidCallback tap) {
    return InkWell(
      onTap: tap,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(radius: 26, backgroundColor: c, child: Icon(ic, color: Colors.white)),
            const SizedBox(height: 6),
            Text(lbl, style: const TextStyle(color: Colors.white, fontSize: 12), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  static Widget buildBubble(BuildContext context, Map<String, dynamic> d) {
    final t = d['type'];
    if (t == 'sticker') return Text(d['text'] ?? '❤️', style: const TextStyle(fontSize: 60));
    if (t == 'image') {
      if (d['imgData'] != null) {
        return ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.memory(base64Decode(d['imgData']), width: 210, height: 210, fit: BoxFit.cover));
      }
      return ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.network(d['fileUrl'] ?? '', width: 210, height: 210, fit: BoxFit.cover));
    }
    if (t == 'transfer') {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: const Color(0xFF1A1710), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFD4AF37))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.account_balance_wallet, color: Color(0xFFD4AF37), size: 28),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Wallet Transfer', style: TextStyle(color: Colors.white70, fontSize: 11)),
            Text('${d['amount']} AFN', style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 16)),
          ]),
        ]),
      );
    }
    if (t == 'video') {
      return InkWell(
        onTap: () { Clipboard.setData(ClipboardData(text: d['fileUrl'] ?? '')); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('د ویډیو لینک کاپي شو'))); },
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.play_circle_fill, color: Colors.red, size: 34),
          const SizedBox(width: 6),
          Flexible(child: Text(d['fileName'] ?? 'Video', style: const TextStyle(fontWeight: FontWeight.bold))),
        ]),
      );
    }
    return InkWell(
      onTap: () { Clipboard.setData(ClipboardData(text: d['fileUrl'] ?? '')); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لینک کاپي شو'))); },
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.insert_drive_file, color: Colors.indigo),
        const SizedBox(width: 6),
        Flexible(child: Text(d['fileName'] ?? 'File', style: const TextStyle(decoration: TextDecoration.underline))),
      ]),
    );
  }
}
