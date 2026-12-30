import 'package:flutter/material.dart';
import 'app_language.dart';
import 'chat_screen.dart';

class HomeFeedScreen extends StatefulWidget {
  const HomeFeedScreen({super.key});

  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  final List<Map<String, dynamic>> _posts = [
    {
      'id': 'user_ahmad',
      'name_ps': 'احمد ولي',
      'name_en': 'Ahmad Wali',
      'time_ps': '۱۰ دقیقې مخکې',
      'time_en': '10 mins ago',
      'text_ps': 'د نړیوالې شبکې ته ښه راغلاست One World ملګرو! دلته به خپلې تجربې او کاروبارونه شریکوو.',
      'text_en': 'Hello friends! Welcome to the new One World global network. Here we will share our experiences and businesses.',
      'likes': 24,
      'isLiked': false,
    },
    {
      'id': 'user_sara',
      'name_ps': 'سارا کريمي',
      'name_en': 'Sara Karimi',
      'time_ps': '۲ ساعته مخکې',
      'time_en': '2 hours ago',
      'text_ps': 'نن مو د خپل نوي انلاین کاروبار لومړۍ جوپه چمتو کړه، ستاسو ملاتړ ته اړتیا لرو!',
      'text_en': 'Today we prepared the first batch of our new online business. We need your support!',
      'likes': 58,
      'isLiked': true,
    },
  ];

  final TextEditingController _postController = TextEditingController();
  bool get _isRtl => AppLanguage.textDirection == TextDirection.rtl;

  void _addNewPost() {
    if (_postController.text.trim().isEmpty) return;
    final txt = _postController.text.trim();
    setState(() {
      _posts.insert(0, {
        'id': 'user_me',
        'name_ps': 'تاسو (کاروونکی)',
        'name_en': 'You (User)',
        'time_ps': 'همدا اوس',
        'time_en': 'Just now',
        'text_ps': txt,
        'text_en': txt,
        'likes': 0,
        'isLiked': false,
      });
      _postController.clear();
    });
  }

  void _openSmartChat(Map<String, dynamic> post) {
    final name = _isRtl ? post['name_ps'] : post['name_en'];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          chatId: 'room_${post['id']}',
          receiverName: name,
          receiverId: post['id'],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLanguage.langNotifier,
      builder: (context, lang, _) {
        return ListView(
          padding: const EdgeInsets.all(10),
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: Color(0xFF0A66C2),
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _postController,
                            decoration: InputDecoration(
                              hintText: AppLanguage.t('post_hint'),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.image, color: Colors.green),
                          label: Text(AppLanguage.t('photo')),
                        ),
                        ElevatedButton(
                          onPressed: _addNewPost,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0A66C2),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          child: Text(AppLanguage.t('post_btn')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            ..._posts.map((post) {
              final index = _posts.indexOf(post);
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Colors.indigo,
                        child: Icon(Icons.person, color: Colors.white),
                      ),
                      title: Text(
                        _isRtl ? post['name_ps'] : post['name_en'],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(_isRtl ? post['time_ps'] : post['time_en']),
                      trailing: IconButton(
                        icon: const Icon(Icons.video_call, color: Color(0xFF0A66C2), size: 28),
                        onPressed: () => _openSmartChat(post),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: Text(
                        _isRtl ? post['text_ps'] : post['text_en'],
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _posts[index]['isLiked'] = !_posts[index]['isLiked'];
                              _posts[index]['likes'] += _posts[index]['isLiked'] ? 1 : -1;
                            });
                          },
                          icon: Icon(
                            post['isLiked'] ? Icons.thumb_up : Icons.thumb_up_outlined,
                            color: post['isLiked'] ? const Color(0xFF0A66C2) : Colors.grey[700],
                          ),
                          label: Text('${post['likes']} ${AppLanguage.t('like')}'),
                        ),
                        TextButton.icon(
                          onPressed: () => _openSmartChat(post),
                          icon: const Icon(Icons.chat_bubble_outline, color: Colors.teal),
                          label: Text(AppLanguage.t('msg_call')),
                        ),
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
