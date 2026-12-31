import 'package:flutter/material.dart';
import 'chat_screen.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});
  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  static const _blue = Color(0xFF0077E6);
  static const _darkBlue = Color(0xFF004E9A);

  final List<Map<String, dynamic>> _groups = [
    {
      'name': 'د افغانستان سوداګر او پانګوال',
      'members': '12,450 members',
      'desc': 'د کاروباري فرصتونو، وارداتو او صادراتو د معلوماتو شریکولو ګروپ.',
      'joined': true,
      'icon': Icons.business_center_rounded,
      'color': const Color(0xFF0077E6),
    },
    {
      'name': 'ټکنالوژي او سافټویر جوړونه',
      'members': '8,320 members',
      'desc': 'د موبایل اپلیکېشنونو، ویب سایټونو او نوې ټکنالوژۍ زده کړه.',
      'joined': false,
      'icon': Icons.computer_rounded,
      'color': const Color(0xFF00897B),
    },
    {
      'name': 'نړیوال خبرونه او معلومات',
      'members': '25,100 members',
      'desc': 'د نړۍ او سیمې تازه اقتصادي، علمي او ټولنیز خبرونه.',
      'joined': false,
      'icon': Icons.public_rounded,
      'color': const Color(0xFF1565C0),
    },
    {
      'name': 'انلاین زده کړې او بورسونه',
      'members': '15,800 members',
      'desc': 'د بهرنیو تحصیلي بورسونو او وړیا انلاین کورسونو لارښود.',
      'joined': true,
      'icon': Icons.school_rounded,
      'color': const Color(0xFFEF6C00),
    },
  ];

  void _createGroup() {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('نوی ګروپ / New Group', style: TextStyle(color: _darkBlue, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'د ګروپ نوم (Group Name)')),
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'توضیحات (Description)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('لغوه')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _blue, foregroundColor: Colors.white),
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                setState(() {
                  _groups.insert(0, {
                    'name': nameCtrl.text.trim(),
                    'members': '1 member',
                    'desc': descCtrl.text.trim().isEmpty ? 'One World Community Group' : descCtrl.text.trim(),
                    'joined': true,
                    'icon': Icons.groups_rounded,
                    'color': _blue,
                  });
                });
              }
              Navigator.pop(ctx);
            },
            child: const Text('جوړول'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _darkBlue,
        elevation: 0.5,
        title: const Text('Popular Groups', style: TextStyle(color: _darkBlue, fontWeight: FontWeight.bold)),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: _blue,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
              ),
              onPressed: _createGroup,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('نوی ګروپ', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: _groups.length,
        itemBuilder: (context, i) {
          final g = _groups[i];
          final joined = g['joined'] as bool;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [BoxShadow(color: _blue.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: (g['color'] as Color).withValues(alpha: 0.12),
                      child: Icon(g['icon'] as IconData, color: g['color'] as Color, size: 26),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(g['name'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _darkBlue)),
                          const SizedBox(height: 2),
                          Text(g['members'], style: const TextStyle(fontSize: 12, color: Colors.black54)),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: joined ? const Color(0xFFE6F2FF) : _blue,
                        foregroundColor: joined ? _darkBlue : Colors.white,
                        elevation: 0,
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () {
                        if (joined) {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(chatId: 'group_$i', receiverName: g['name'], receiverId: 'group_$i')));
                        } else {
                          setState(() => g['joined'] = true);
                        }
                      },
                      child: Text(joined ? 'Open' : 'Join', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(g['desc'], style: const TextStyle(fontSize: 13, color: Colors.black87)),
              ],
            ),
          );
        },
      ),
    );
  }
}
