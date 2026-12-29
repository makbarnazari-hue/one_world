import 'package:flutter/material.dart';
import 'app_language.dart';

class HomeFeedScreen extends StatefulWidget {
  const HomeFeedScreen({super.key});

  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  final List<Map<String, dynamic>> _posts = [
    {
      'name_ps': 'احمد ولي',
      'name_en': 'Ahmad Wali',
      'time_ps': '۱۰ دقیقې مخکې',
      'time_en': '10 mins ago',
      'text_ps': 'سلامونه ملګرو! د One World نوې نړیوالې شبکې ته ښه راغلاست. دلته به خپلې تجربې او کاروبارونه شریکوو.',
      'text_en': 'Hello friends! Welcome to the new One World global network. Here we will share our experiences and businesses.',
      'likes': 24,
      'isLiked': false,
      'comments': 5,
    },
    {
      'name_ps': 'سارا کریمي',
      'name_en': 'Sara Karimi',
      'time_ps': '۲ ساعته مخکې',
      'time_en': '2 hours ago',
      'text_ps': 'نن مو د خپل نوي انلاین کاروبار لومړۍ جوپه چمتو کړه. ستاسو ملاتړ ته اړتیا لرو!',
      'text_en': 'Today we prepared the first batch of our new online business. We need your support!',
      'likes': 58,
      'isLiked': true,
      'comments': 12,
    },
  ];

  final TextEditingController _postController = TextEditingController();

  bool get _isEn => AppLanguage.currentLang == 'en';

  void _addNewPost() {
    if (_postController.text.trim().isEmpty) return;
    final txt = _postController.text.trim();
    setState(() {
      _posts.insert(0, {
        'name_ps': 'تاسو (کاروونکی)',
        'name_en': 'You (User)',
        'time_ps': 'همدا اوس',
        'time_en': 'Just now',
        'text_ps': txt,
        'text_en': txt,
        'likes': 0,
        'isLiked': false,
        'comments': 0,
      });
      _postController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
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
                          hintText: _isEn ? "What's on your mind? Write here..." : 'په ذهن کې مو څه دي؟ دلته یې ولیکئ...',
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
                      label: Text(_isEn ? 'Photo' : 'انځور'),
                    ),
                    ElevatedButton(
                      onPressed: _addNewPost,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0A66C2),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: Text(_isEn ? 'Post' : 'پوسټ کول'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        ..._posts.map((post) {
          int index = _posts.indexOf(post);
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
                  title: Text(_isEn ? post['name_en'] : post['name_ps'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(_isEn ? post['time_en'] : post['time_ps']),
                  trailing: const Icon(Icons.more_horiz),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Text(_isEn ? post['text_en'] : post['text_ps'], style: const TextStyle(fontSize: 15)),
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
                      label: Text('${post['likes']} ${_isEn ? 'Like' : 'خوښول'}'),
                    ),
                    TextButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.comment_outlined, color: Colors.grey[700]),
                      label: Text('${post['comments']} ${_isEn ? 'Comments' : 'نظرونه'}'),
                    ),
                    TextButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.share_outlined, color: Colors.grey[700]),
                      label: Text(_isEn ? 'Share' : 'شریکول'),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
