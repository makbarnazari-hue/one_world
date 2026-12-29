import 'package:flutter/material.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final List<Map<String, dynamic>> _groups = [
    {
      'name': 'د افغانستان سوداګر او پانګوال',
      'members': '۱۲,۴۵۰ غړي',
      'desc': 'د کاروباري فرصتونو، وارداتو او صادراتو د معلوماتو شریکولو ګروپ.',
      'joined': true,
      'icon': Icons.business_center,
      'color': Colors.blue,
    },
    {
      'name': 'ټکنالوژي او سافټویر جوړونه',
      'members': '۸,۳۲۰ غړي',
      'desc': 'د موبایل اپلیکیشنونو، ویب سایټونو او نوي ټکنالوژۍ زده کړه.',
      'joined': false,
      'icon': Icons.computer,
      'color': Colors.teal,
    },
    {
      'name': 'نړیوال خبرونه او معلومات',
      'members': '۲۵,۱۰۰ غړي',
      'desc': 'د نړۍ او سیمې تازه اقتصادي، علمي او ټولنیز خبرونه.',
      'joined': false,
      'icon': Icons.public,
      'color': Colors.indigo,
    },
    {
      'name': 'انلاین زده کړې او بورسونه',
      'members': '۱۵,۸۰۰ غړي',
      'desc': 'د بهرنیو تحصیلي بورسونو او وړیا انلاین کورسونو لارښود.',
      'joined': true,
      'icon': Icons.school,
      'color': Colors.orange,
    },
  ];

  void _showCreateGroupDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('نوی ګروپ جوړول'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'د ګروپ نوم'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'د ګروپ لنډه پېژندنه'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('لغوه'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                setState(() {
                  _groups.insert(0, {
                    'name': nameController.text.trim(),
                    'members': '۱ غړی (تاسو)',
                    'desc': descController.text.trim().isEmpty
                        ? 'نوی جوړ شوی ګروپ'
                        : descController.text.trim(),
                    'joined': true,
                    'icon': Icons.group,
                    'color': const Color(0xFF0A66C2),
                  });
                });
                Navigator.pop(context);
              }
            },
            child: const Text('جوړول'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'مشهور ګروپونه',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: _showCreateGroupDialog,
                icon: const Icon(Icons.add),
                label: const Text('نوی ګروپ'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A66C2),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            itemCount: _groups.length,
            itemBuilder: (context, index) {
              final group = _groups[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: group['color'],
                            child: Icon(group['icon'], color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  group['name'],
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                Text(
                                  group['members'],
                                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _groups[index]['joined'] = !_groups[index]['joined'];
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              backgroundColor: group['joined'] ? Colors.grey[200] : const Color(0xFF0A66C2),
                              foregroundColor: group['joined'] ? Colors.black87 : Colors.white,
                            ),
                            child: Text(group['joined'] ? 'غړی یاست' : 'ګډون کول'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(group['desc'], style: const TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
