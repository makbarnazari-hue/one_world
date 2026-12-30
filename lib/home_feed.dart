import 'package:flutter/material.dart';
import 'app_language.dart';
import 'chat_screen.dart';

class HomeFeedScreen extends StatefulWidget {
  const HomeFeedScreen({super.key});
  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  final List<Map<String, String>> _stories = [
    {'id': 'user_me', 'name_ps': 'ستاسو سټوري', 'name_en': 'Your Story', 'isMe': 'true'},
    {'id': 'user_ahmed', 'name_ps': 'احمد ولي', 'name_en': 'Ahmed Wali', 'isMe': 'false'},
    {'id': 'user_sara', 'name_ps': 'سارا کریمي', 'name_en': 'Sara Karimi', 'isMe': 'false'},
    {'id': 'user_omer', 'name_ps': 'عمر خان', 'name_en': 'Omer Khan', 'isMe': 'false'},
    {'id': 'user_zala', 'name_ps': 'ځلا ساپۍ', 'name_en': 'Zala Safi', 'isMe': 'false'},
  ];

  final List<Map<String, dynamic>> _posts = [
    {
      'id': 'user_ahmed',
      'name_ps': 'احمد ولي',
      'name_en': 'Ahmed Wali',
      'time_ps': '۱۰ دقیقې مخکې',
      'time_en': '10 mins ago',
      'text_ps': 'ملګرو! د One World نوي نړیوال شبکې ته ښه راغلاست. دلته به موږ خپلې تجربې او کاروبارونه شریکوو.',
      'text_en': 'Hello friends! Welcome to the new One World global network.',
      'likes': 24,
      'isLiked': false,
    },
    {
      'id': 'user_sara',
      'name_ps': 'سارا کریمي',
      'name_en': 'Sara Karimi',
      'time_ps': '۲ ساعته مخکې',
      'time_en': '2 hours ago',
      'text_ps': 'نن مو د خپل نوي آنلاین کاروبار لومړۍ جوپه چمتو کړه. ستاسو ملاتړ ته اړتیا لرو!',
      'text_en': 'Today we prepared the first batch of our new online business.',
      'likes': 50,
      'isLiked': true,
    },
  ];

  final _postCtrl = TextEditingController();
  bool get _isRtl => AppLanguage.textDirection == TextDirection.rtl;

  void _addPost() {
    if (_postCtrl.text.trim().isEmpty) return;
    final txt = _postCtrl.text.trim();
    setState(() {
      _posts.insert(0, {'id': 'user_me', 'name_ps': 'تاسو', 'name_en': 'You', 'time_ps': 'همدا اوس', 'time_en': 'Just now', 'text_ps': txt, 'text_en': txt, 'likes': 0, 'isLiked': false});
      _postCtrl.clear();
    });
  }

  void _openChat(Map<String, dynamic> p) {
    final name = _isRtl ? p['name_ps'] : p['name_en'];
    Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(chatId: 'room_${p['id']}', receiverName: name, receiverId: p['id'])));
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLanguage.langNotifier,
      builder: (context, lang, _) {
        return ListView(
          padding: const EdgeInsets.all(10),
          children: [
            SizedBox(
              height: 105,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _stories.length,
                itemBuilder: (ctx, i) {
                  final st = _stories[i];
                  final isMe = st['isMe'] == 'true';
                  return GestureDetector(
                    onTap: () { if (!isMe) _openChat(st); },
                    child: Container(
                      width: 78,
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: isMe ? null : const LinearGradient(colors: [Color(0xFF0083B0), Color(0xFF00B4DB), Colors.purpleAccent]),
                              border: isMe ? Border.all(color: Colors.grey.shade400, width: 2) : null,
                            ),
                            child: CircleAvatar(radius: 30, backgroundColor: isMe ? Colors.blue.shade50 : Colors.indigo.shade100, child: Icon(isMe ? Icons.add_a_photo : Icons.person, color: const Color(0xFF0A66C2), size: 28)),
                          ),
                          const SizedBox(height: 5),
                          Text(_isRtl ? st['name_ps']! : st['name_en']!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 6),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(backgroundColor: Color(0xFF0A66C2), child: Icon(Icons.person, color: Colors.white)),
                        const SizedBox(width: 10),
                        Expanded(child: TextField(controller: _postCtrl, decoration: InputDecoration(hintText: AppLanguage.t('post_hint'), border: InputBorder.none))),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton.icon(onPressed: () {}, icon: const Icon(Icons.image, color: Colors.green), label: Text(AppLanguage.t('photo'))),
                        ElevatedButton(onPressed: _addPost, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0A66C2), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))), child: Text(AppLanguage.t('post_btn'))),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            ..._posts.map((post) {
              final idx = _posts.indexOf(post);
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      leading: const CircleAvatar(backgroundColor: Colors.indigo, child: Icon(Icons.person, color: Colors.white)),
                      title: Text(_isRtl ? post['name_ps'] : post['name_en'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(_isRtl ? post['time_ps'] : post['time_en']),
                      trailing: IconButton(icon: const Icon(Icons.video_call, color: Color(0xFF0A66C2), size: 28), onPressed: () => _openChat(post)),
                    ),
                    Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: Text(_isRtl ? post['text_ps'] : post['text_en'], style: const TextStyle(fontSize: 15))),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        TextButton.icon(
                          onPressed: () => setState(() { _posts[idx]['isLiked'] = !_posts[idx]['isLiked']; _posts[idx]['likes'] += _posts[idx]['isLiked'] ? 1 : -1; }),
                          icon: Icon(post['isLiked'] ? Icons.thumb_up : Icons.thumb_up_outlined, color: post['isLiked'] ? const Color(0xFF0A66C2) : Colors.grey[700]),
                          label: Text('${post['likes']} ${AppLanguage.t('like')}'),
                        ),
                        TextButton.icon(onPressed: () => _openChat(post), icon: const Icon(Icons.chat_bubble_outline, color: Colors.teal), label: Text(AppLanguage.t('msg_call'))),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
