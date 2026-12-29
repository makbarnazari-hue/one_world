import 'package:flutter/material.dart';

class HomeFeedScreen extends StatefulWidget {
  const HomeFeedScreen({super.key});

  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  final List<Map<String, dynamic>> _posts = [
    {
      'name': 'احمد ولي',
      'time': '۱۰ دقیقې مخکې',
      'text': 'سلامونه ملګرو! د One World نوې نړیوالې شبکې ته ښه راغلاست. دلته به خپلې تجربې او کاروبارونه شریکوو.',
      'image': 'https://unsplash.com',
      'likes': 24,
      'isLiked': false,
      'comments': 5,
    },
    {
      'name': 'سارا کریمي',
      'time': '۲ ساعته مخکې',
      'text': 'نن مو د خپل نوي انلاین کاروبار لومړۍ جوپه چمتو کړه. ستاسو ملاتړ ته اړتیا لرو!',
      'image': 'https://unsplash.com',
      'likes': 58,
      'isLiked': true,
      'comments': 12,
    },
  ];

  final TextEditingController _postController = TextEditingController();

  void _addNewPost() {
    if (_postController.text.trim().isEmpty) return;
    setState(() {
      _posts.insert(0, {
        'name': 'تاسو (کاروونکی)',
        'time': 'همدا اوس',
        'text': _postController.text.trim(),
        'image': null,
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
                        decoration: const InputDecoration(
                          hintText: 'په ذهن کې مو څه دي؟ دلته یې ولیکئ...',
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
                      label: const Text('انځور'),
                    ),
                    ElevatedButton(
                      onPressed: _addNewPost,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0A66C2),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text('پوسټ کول'),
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
                  title: Text(post['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(post['time']),
                  trailing: const Icon(Icons.more_horiz),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Text(post['text'], style: const TextStyle(fontSize: 15)),
                ),
                if (post['image'] != null) ...[
                  const SizedBox(height: 8),
                  Image.network(
                    post['image'],
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const SizedBox(),
                  ),
                ],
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
                      label: Text('${post['likes']} خوښول'),
                    ),
                    TextButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.comment_outlined, color: Colors.grey[700]),
                      label: Text('${post['comments']} نظرونه'),
                    ),
                    TextButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.share_outlined, color: Colors.grey[700]),
                      label: const Text('شریکول'),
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
