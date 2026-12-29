import 'package:flutter/material.dart';
import 'app_language.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final List<Map<String, dynamic>> _groups = [
    {
      'name_ps': 'د افغانستان سوداګر او پانګوال',
      'name_en': 'Afghan Traders & Investors',
      'count': '12,450',
      'desc_ps': 'د کاروباري فرصتونو، وارداتو او صادراتو د معلوماتو شریکولو ګروپ.',
      'desc_en': 'Group for sharing business opportunities, import, and export info.',
      'joined': true,
      'icon': Icons.business_center,
      'color': Colors.blue,
    },
    {
      'name_ps': 'ټکنالوژي او سافټویر جوړونه',
      'name_en': 'Technology & Software Dev',
      'count': '8,320',
      'desc_ps': 'د موبایل اپلیکېشنونو، ویب سایټونو او نوې ټکنالوژۍ زده کړه.',
      'desc_en': 'Learning mobile apps, websites, and modern technology.',
      'joined': false,
      'icon': Icons.computer,
      'color': Colors.teal,
    },
    {
      'name_ps': 'نړیوال خبرونه او معلومات',
      'name_en': 'Global News & Information',
      'count': '25,100',
      'desc_ps': 'د نړۍ او سیمې تازه اقتصادي، علمي او ټولنیز خبرونه.',
      'desc_en': 'Latest economic, scientific, and social news from the region and world.',
      'joined': false,
      'icon': Icons.public,
      'color': Colors.indigo,
    },
    {
      'name_ps': 'انلاین زده کړې او بورسونه',
      'name_en': 'Online Education & Scholarships',
      'count': '15,800',
      'desc_ps': 'د بهرنیو تحصیلي بورسونو او وړیا انلاین کورسونو لارښود.',
      'desc_en': 'Guide to international scholarships and free online courses.',
      'joined': true,
      'icon': Icons.school,
      'color': Colors.orange,
    },
  ];

  bool get _isRtl =>
      AppLanguage.currentLang == 'ps' ||
      AppLanguage.currentLang == 'fa' ||
      AppLanguage.currentLang == 'ar' ||
      AppLanguage.currentLang == 'ur';

  void _showCreateGroupDialog() {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLanguage.t('new_group')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: _isRtl ? 'د ګروپ نوم' : 'Group Name',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descCtrl,
              decoration: InputDecoration(
                labelText: _isRtl ? 'د ګروپ لنډه پېژندنه' : 'Short Description',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_isRtl ? 'لغوه' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              final name = nameCtrl.text.trim();
              final desc = descCtrl.text.trim().isEmpty ? 'One World Group' : descCtrl.text.trim();
              setState(() {
                _groups.insert(0, {
                  'name_ps': name,
                  'name_en': name,
                  'count': '1',
                  'desc_ps': desc,
                  'desc_en': desc,
                  'joined': true,
                  'icon': Icons.group,
                  'color': const Color(0xFF0083B0),
                });
              });
              Navigator.pop(ctx);
            },
            child: Text(AppLanguage.t('post_btn')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLanguage.t('popular_groups'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            ElevatedButton.icon(
              onPressed: _showCreateGroupDialog,
              icon: const Icon(Icons.add),
              label: Text(AppLanguage.t('new_group')),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0083B0),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._groups.map((group) {
          int index = _groups.indexOf(group);
          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: group['color'],
                        child: Icon(group['icon'], color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isRtl ? group['name_ps'] : group['name_en'],
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text(
                              '${group['count']} ${AppLanguage.t('members')}',
                              style: TextStyle(color: Colors.grey[600], fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _groups[index]['joined'] = !_groups[index]['joined'];
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: group['joined'] ? Colors.grey[200] : const Color(0xFF0083B0),
                          foregroundColor: group['joined'] ? Colors.black87 : Colors.white,
                        ),
                        child: Text(
                          group['joined'] ? AppLanguage.t('joined') : AppLanguage.t('join'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _isRtl ? group['desc_ps'] : group['desc_en'],
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
