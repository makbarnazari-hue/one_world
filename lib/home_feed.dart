import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';

import 'aqua_globe_icon.dart';
import 'call_screen.dart';
import 'groups_screen.dart';
import 'business_screen.dart';

class HomeFeedScreen extends StatefulWidget {
  final VoidCallback? onOpenMessages;
  final VoidCallback? onOpenGroups;
  final VoidCallback? onOpenProfile;
  const HomeFeedScreen({
    super.key,
    this.onOpenMessages,
    this.onOpenGroups,
    this.onOpenProfile,
  });

  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  int _topTab = 0;
  bool _liked1 = false, _liked2 = false;
  double _balance = 123.50;
  final _postCtrl = TextEditingController();
  final List<Map<String, String>> _userPosts = [];
  final List<Map<String, dynamic>> _stories = [
    {'title': 'One World\n24h', 'bg': const Color(0xFF0288D1), 'icon': Icons.public},
    {'title': 'Ayesha\n2h', 'bg': const Color(0xFF00838F), 'icon': Icons.person},
    {'title': 'Travel\n5h', 'bg': const Color(0xFF1565C0), 'icon': Icons.flight_takeoff},
  ];

  static const _blue = Color(0xFF0077E6);
  static const _darkBlue = Color(0xFF004E9A);

  void _snd() {
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.lightImpact();
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: _darkBlue),
    );
  }
  void _openCommentDialog(String author) {
    final cCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Comment on $author', style: const TextStyle(color: _darkBlue, fontWeight: FontWeight.bold)),
        content: TextField(controller: cCtrl, decoration: const InputDecoration(hintText: 'خپل نظر ولیکئ...')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('لغوه')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _blue, foregroundColor: Colors.white),
            onPressed: () {
              if (cCtrl.text.trim().isNotEmpty) _toast('ستاسو نظر ثبت شو: ${cCtrl.text.trim()}');
              Navigator.pop(ctx);
            },
            child: const Text('لېږل'),
          ),
        ],
      ),
    );
  }

  Widget _wBtn(IconData ic, String lbl, VoidCallback tap) => InkWell(
        onTap: tap,
        child: Column(children: [
          CircleAvatar(radius: 24, backgroundColor: const Color(0xFFE6F2FF), child: Icon(ic, color: _blue)),
          const SizedBox(height: 6),
          Text(lbl, style: const TextStyle(color: _darkBlue, fontWeight: FontWeight.w600)),
        ]),
      );


  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Notifications (خبرتیاوې)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _darkBlue),
            ),
            SizedBox(height: 12),
            ListTile(
              leading: CircleAvatar(backgroundColor: Color(0xFFE6F2FF), child: Icon(Icons.public, color: _blue)),
              title: Text('Welcome to One World!'),
              subtitle: Text('Together for a better world • Just now'),
            ),
            ListTile(
              leading: CircleAvatar(backgroundColor: Color(0xFFE6F2FF), child: Icon(Icons.favorite, color: Colors.red)),
              title: Text('Sara Nazari liked your post'),
              subtitle: Text('15 minutes ago'),
            ),
            ListTile(
              leading: CircleAvatar(backgroundColor: Color(0xFFE6F2FF), child: Icon(Icons.groups, color: Colors.teal)),
              title: Text('New business ads in Market'),
              subtitle: Text('1 hour ago'),
            ),
          ],
        ),
      ),
    );
  }

  void _openCreateStory() {
    final sCtrl = TextEditingController();
      Future<void> _openReels() async {
    int currentPage = 1;
    bool isLoadingMore = false;

    List<Map<String, dynamic>> reels = [
      {
        'url': Uri.https('commondatastorage.' 'googleapis.com', '/gtv-videos-bucket/sample/ForBiggerBlazes.mp4').toString(),
        'user': '@OneWorld_HD',
        'desc': 'د نړۍ تر ټولو صفا HD ویډیو 🔥🌍 #OneWorld #HD',
        'likes': '142K',
        'comments': '4,820',
        'liked': false,
      },
      {
        'url': Uri.https('commondatastorage.' 'googleapis.com', '/gtv-videos-bucket/sample/ForBiggerEscapes.mp4').toString(),
        'user': '@Nature_4K',
        'desc': 'د طبیعت حیرانوونکې ښکلا 🌿✨ #Nature #Reels',
        'likes': '98.4K',
        'comments': '2,890',
        'liked': false,
      },
      {
        'url': Uri.https('commondatastorage.' 'googleapis.com', '/gtv-videos-bucket/sample/ForBiggerJoy.mp4').toString(),
        'user': '@Viral_Clips',
        'desc': 'خوندورې او تفریحي شیبې 🎬✨ #Trending #Viral',
        'likes': '210K',
        'comments': '6,120',
        'liked': false,
      },
    ];

    Future<List<Map<String, dynamic>>> fetchMoreHdVideos(int page) async {
      List<Map<String, dynamic>> newVideos = [];
      try {
        final apiUrl = Uri.https('archive.org', '/advancedsearch.php', {
          'q': 'mediatype:movies AND format:h.264',
          'fl[]': 'identifier,title,creator',
          'rows': '20',
          'page': '$page',
          'output': 'json',
        });
        final response = await http.get(apiUrl);
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final List docs = data['response']?['docs'] ?? [];
          for (var doc in docs) {
            final id = doc['identifier'];
            if (id != null) {
              final mp4Url = Uri.https('archive.org', '/download/$id/$id.mp4').toString();
              newVideos.add({
                'url': mp4Url,
                'user': '@${(doc['creator'] ?? 'OneWorld_Creator').toString().replaceAll(' ', '_')}',
                'desc': '${doc['title'] ?? 'HD Reel'} 🔥 #OneWorld #HD',
                'likes': '${(id.hashCode % 90).abs() + 10}.5K',
                'comments': '${(id.hashCode % 800).abs() + 50}',
                'liked': false,
              });
            }
          }
        }
      } catch (_) {}
      return newVideos;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator(color: Colors.white)),
    );

    final initialBatch = await fetchMoreHdVideos(currentPage);
    reels.addAll(initialBatch);

    if (mounted) Navigator.pop(context);
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setRState) => SizedBox(
          height: MediaQuery.of(context).size.height,
          child: Stack(
            children: [
              PageView.builder(
                scrollDirection: Axis.vertical,
                itemCount: reels.length,
                onPageChanged: (index) async {
                  if (index >= reels.length - 4 && !isLoadingMore) {
                    isLoadingMore = true;
                    currentPage++;
                    final more = await fetchMoreHdVideos(currentPage);
                    if (more.isNotEmpty) {
                      setRState(() {
                        reels.addAll(more);
                      });
                    }
                    isLoadingMore = false;
                  }
                },
                itemBuilder: (context, i) {
                  final r = reels[i];
                  final bool liked = r['liked'] == true;
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: _NativeHdReelPlayer(videoUrl: r['url'] as String),
                      ),
                      Positioned(
                        right: 14,
                        bottom: 90,
                        child: Column(
                          children: [
                            IconButton(
                              icon: Icon(
                                liked ? Icons.favorite : Icons.favorite_border,
                                color: liked ? Colors.red : Colors.white,
                                size: 34,
                              ),
                              onPressed: () => setRState(() => r['liked'] = !liked),
                            ),
                            Text(r['likes'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 16),
                            IconButton(
                              icon: const Icon(Icons.comment, color: Colors.white, size: 32),
                              onPressed: () => _openCommentDialog(r['user'] as String),
                            ),
                            Text(r['comments'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 16),
                            IconButton(
                              icon: const Icon(Icons.share, color: Colors.white, size: 32),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: r['url'] as String));
                                _toast('د ریل لینک کاپي شو!');
                              },
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 16,
                        right: 80,
                        bottom: 35,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              const CircleAvatar(radius: 16, backgroundColor: Colors.white, child: Icon(Icons.person, color: _blue, size: 20)),
                              const SizedBox(width: 8),
                              Text(r['user'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                            ]),
                            const SizedBox(height: 8),
                            Text(r['desc'] as String, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 14)),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
              Positioned(
                top: 40,
                left: 16,
                right: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('One World Reels', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    IconButton(icon: const Icon(Icons.close, color: Colors.white, size: 30), onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
  }

  void _openCommentDialog(String author) {

    final cCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Comment on $author', style: const TextStyle(color: _darkBlue, fontWeight: FontWeight.bold)),
        content: TextField(controller: cCtrl, decoration: const InputDecoration(hintText: 'خپل نظر ولیکئ...')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('لغوه')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _blue, foregroundColor: Colors.white),
            onPressed: () {
              if (cCtrl.text.trim().isNotEmpty) _toast('ستاسو نظر ثبت شو: ${cCtrl.text.trim()}');
              Navigator.pop(ctx);
            },
            child: const Text('لېږل'),
          ),
        ],
      ),
    );
  }

  void _showWallet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setWState) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [_blue, _darkBlue]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('One World Wallet', style: TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 6),
                    Text('USD ${_balance.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _wBtn(Icons.arrow_upward, 'Send', () {
                    final toCtrl = TextEditingController();
                    final amtCtrl = TextEditingController();
                    showDialog(
                      context: context,
                      builder: (dCtx) => AlertDialog(
                        backgroundColor: Colors.white,
                        title: const Text('Send Money (پیسې لېږل)', style: TextStyle(color: _darkBlue, fontWeight: FontWeight.bold)),
                        content: Column(mainAxisSize: MainAxisSize.min, children: [
                          TextField(controller: toCtrl, decoration: const InputDecoration(labelText: 'د اخیستونکي نوم یا ID')),
                          TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'مقدار (USD)')),
                        ]),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('لغوه')),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: _blue, foregroundColor: Colors.white),
                            onPressed: () {
                              final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                              if (amt > 0 && amt <= _balance) {
                                setState(() => _balance -= amt);
                                setWState(() {});
                                _toast('USD ${amt.toStringAsFixed(2)} په بریالیتوب سره ولېږل شول!');
                              } else {
                                _toast('مقدار ناسم دی یا پیسې کافي نه دي');
                              }
                              Navigator.pop(dCtx);
                            },
                            child: const Text('لېږل'),
                          ),
                        ],
                      ),
                    );
                  }),
                  _wBtn(Icons.arrow_downward, 'Receive', () {
                    Clipboard.setData(const ClipboardData(text: 'OW-WALLET-78692'));
                    _toast('ستاسو والټ ID (OW-WALLET-78692) کاپي شو!');
                  }),
                  _wBtn(Icons.qr_code, 'Pay / QR', () {
                    showDialog(
                      context: context,
                      builder: (dCtx) => AlertDialog(
                        backgroundColor: Colors.white,
                        title: const Text('One World QR Pay', textAlign: TextAlign.center, style: TextStyle(color: _darkBlue, fontWeight: FontWeight.bold)),
                        content: const Column(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.qr_code_2, size: 170, color: _darkBlue),
                          SizedBox(height: 8),
                          Text('ID: OW-WALLET-78692', style: TextStyle(fontWeight: FontWeight.bold, color: _blue)),
                        ]),
                        actions: [TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('بندول'))],
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _wBtn(IconData ic, String lbl, VoidCallback tap) => InkWell(
        onTap: tap,
        child: Column(children: [
          CircleAvatar(radius: 24, backgroundColor: const Color(0xFFE6F2FF), child: Icon(ic, color: _blue)),
          const SizedBox(height: 6),
          Text(lbl, style: const TextStyle(color: _darkBlue, fontWeight: FontWeight.w600)),
        ]),
      );

  void _openCreatePost() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Create Post', style: TextStyle(color: _darkBlue, fontWeight: FontWeight.bold)),
        content: TextField(controller: _postCtrl, maxLines: 3, decoration: const InputDecoration(hintText: "What's on your mind?", border: OutlineInputBorder())),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _blue, foregroundColor: Colors.white),
            onPressed: () {
              if (_postCtrl.text.trim().isNotEmpty) {
                setState(() => _userPosts.insert(0, {'name': 'You', 'time': 'Just now', 'text': _postCtrl.text.trim()}));
                _postCtrl.clear();
              }
              Navigator.pop(ctx);
            },
            child: const Text('Post'),
          ),
        ],
      ),
    );
  }

  Widget _topPill(int idx, IconData icon, String label, VoidCallback onTap) {
    final active = _topTab == idx;
    return GestureDetector(
      onTap: () {
        _snd();
        setState(() => _topTab = idx);
        onTap();
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(color: active ? _blue : const Color(0xFFEBF3FC), borderRadius: BorderRadius.circular(20)),
        child: Row(children: [
          Icon(icon, size: 17, color: active ? Colors.white : _darkBlue),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(color: active ? Colors.white : _darkBlue, fontWeight: FontWeight.bold, fontSize: 13)),
        ]),
      ),
    );
  }

  Widget _storyCard({required String title, required Color bg, bool isCreate = false, IconData? icon, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: () {
        _snd();
        if (onTap != null) onTap();
      },
      child: Container(
        width: 102,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [bg.withValues(alpha: 0.75), _darkBlue]),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (isCreate)
              const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                CircleAvatar(radius: 20, backgroundColor: _blue, child: Icon(Icons.add, color: Colors.white, size: 26)),
                SizedBox(height: 10),
                Text('Create\nStory', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
              ])
            else ...[
              if (icon != null) Icon(icon, size: 46, color: Colors.white.withValues(alpha: 0.85)),
              Positioned(bottom: 8, left: 6, right: 6, child: Text(title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))),
            ],
          ],
        ),
      ),
    );
  }

  Widget _postCard({
    required String author,
    required String time,
    required String text,
    bool verified = false,
    bool showGlobeBanner = false,
    required String stats,
    required bool liked,
    required VoidCallback onLike,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            showGlobeBanner
                ? const AquaGlobeIcon(size: 42)
                : CircleAvatar(radius: 21, backgroundColor: const Color(0xFFE6F2FF), child: Text(author[0], style: const TextStyle(color: _blue, fontWeight: FontWeight.bold))),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(author, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: _darkBlue)),
                  if (verified) ...[const SizedBox(width: 4), const Icon(Icons.verified, color: _blue, size: 17)],
                ]),
                Text(time, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              ]),
            ),
            IconButton(icon: const Icon(Icons.more_horiz, color: Colors.grey), onPressed: () => _toast('Post options')),
          ]),
          const SizedBox(height: 10),
          Text(text, style: const TextStyle(fontSize: 15, height: 1.4, color: Colors.black87)),
          const SizedBox(height: 12),
          Text(stats, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          const Divider(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              TextButton.icon(
                onPressed: onLike,
                icon: Icon(liked ? Icons.thumb_up : Icons.thumb_up_outlined, color: liked ? _blue : Colors.grey.shade700, size: 20),
                label: Text('Like', style: TextStyle(color: liked ? _blue : Colors.grey.shade700)),
              ),
              TextButton.icon(
                onPressed: () => _openCommentDialog(author),
                icon: Icon(Icons.comment_outlined, color: Colors.grey.shade700, size: 20),
                label: Text('Comment', style: TextStyle(color: Colors.grey.shade700)),
              ),
              TextButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: text));
                  _toast('پوسټ کاپي شو!');
                },
                icon: Icon(Icons.share_outlined, color: Colors.grey.shade700, size: 20),
                label: Text('Share', style: TextStyle(color: Colors.grey.shade700)),
              ),
            ],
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
        elevation: 0.5,
        title: Row(children: const [
          AquaGlobeIcon(size: 30),
          SizedBox(width: 8),
          Text('One World', style: TextStyle(color: _darkBlue, fontWeight: FontWeight.bold, fontSize: 21)),
        ]),
        actions: [
          IconButton(icon: const Icon(Icons.account_balance_wallet_outlined, color: _blue), onPressed: _showWallet),
          IconButton(icon: const Icon(Icons.notifications_none, color: _darkBlue), onPressed: _showNotifications),
          if (widget.onOpenMessages != null)
            IconButton(icon: const Icon(Icons.chat_bubble_outline, color: _darkBlue), onPressed: widget.onOpenMessages),
        ],
      ),
      body: ListView(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                _topPill(0, Icons.home, 'Home', () {}),
                _topPill(1, Icons.video_library, 'Reels', _openReels),
                _topPill(2, Icons.groups, 'Groups', () {
                  if (widget.onOpenGroups != null) {
                    widget.onOpenGroups!();
                  } else {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const GroupsScreen()));
                  }
                }),
                _topPill(3, Icons.storefront, 'Market', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const BusinessScreen()));
                }),
                _topPill(4, Icons.call, 'Calls', () {
                                                   Navigator.push(context, MaterialPageRoute(builder: (_) => const CallScreen(isVideo: false, receiverName: 'One World')));

                  
                }),
              ]),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 8),
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              GestureDetector(
                onTap: widget.onOpenProfile,
                child: const CircleAvatar(backgroundColor: Color(0xFFE6F2FF), child: Icon(Icons.person, color: _blue)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: _openCreatePost,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.grey.shade300)),
                    child: const Text("What's on your mind? (فکر مو ولیکئ...)", style: TextStyle(color: Colors.grey)),
                  ),
                ),
              ),
            ]),
          ),
          Container(
            margin: const EdgeInsets.only(top: 8),
            color: Colors.white,
            height: 155,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _storyCard(title: 'Create', bg: _blue, isCreate: true, onTap: _openCreateStory),
                ..._stories.map((s) => _storyCard(
                      title: s['title'] as String,
                      bg: s['bg'] as Color,
                      icon: s['icon'] as IconData,
                      onTap: () => _toast('Story: ${(s['title'] as String).replaceAll('\n', ' - ')}'),
                    )),
              ],
            ),
          ),
                    ..._userPosts.map((p) => _postCard(
                author: p['name']!,
                time: p['time']!,
                text: p['text']!,
                stats: '1 Like • 0 Comments',
                liked: true,
                onLike: () {},
              )),
          _postCard(
            author: 'One World Official',
            time: '1h ago • Public',
            text: 'Welcome to One World! Connect with friends, watch trending reels, and manage your global wallet in one place. 🌍💙',
            verified: true,
            showGlobeBanner: true,
            stats: '${_liked1 ? 1241 : 1240} Likes • 89 Comments',
            liked: _liked1,
            onLike: () => setState(() => _liked1 = !_liked1),
          ),
          _postCard(
            author: 'Ahmad Shah',
            time: '3h ago • Kandahar',
            text: 'په ګډه د یو پرمختللي او روښانه راتلونکي په لور! ✨🇦🇫',
            stats: '${_liked2 ? 315 : 314} Likes • 24 Comments',
            liked: _liked2,
            onLike: () => setState(() => _liked2 = !_liked2),
          ),          const SizedBox(height: 24),
        ],
      ),
    );

  void _openCommentDialog(String author) {
    final cCtrl = TextEditingController();
    showDialog(
      context: context,
      

class _NativeHdReelPlayer extends StatefulWidget {

  @override
  State<_NativeHdReelPlayer> createState() => _NativeHdReelPlayerState();
}

class _NativeHdReelPlayerState extends State<_NativeHdReelPlayer> {
  late VideoPlayerController _ctrl;
  bool _initialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _ctrl = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..setLooping(true)
      ..initialize().then((_) {
        if (mounted) {
          setState(() => _initialized = true);
          _ctrl.play();
        }
      }).catchError((_) {
        if (mounted) setState(() => _hasError = true);
      });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.play_circle_outline, color: Colors.white54, size: 54),
            SizedBox(height: 8),
            Text('بلې ویډیو ته پورته کش کړئ ↑', style: TextStyle(color: Colors.white70)),
          ],
        ),
      );
    }
    if (!_initialized) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }
    return GestureDetector(
      onTap: () {
        setState(() {
          _ctrl.value.isPlaying ? _ctrl.pause() : _ctrl.play();
        });
      },
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _ctrl.value.size.width,
            height: _ctrl.value.size.height,
            child: VideoPlayer(_ctrl),
          ),
        ),
      ),
    );
  }
}

  
    );
  }
}
