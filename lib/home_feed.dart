import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'aqua_globe_icon.dart';
import 'call_screen.dart';
import 'groups_screen.dart';
import 'business_screen.dart';

class HomeFeedScreen extends StatefulWidget {
  final VoidCallback? onOpenMessages;
  final VoidCallback? onOpenGroups;
  final VoidCallback? onOpenProfile;
  const HomeFeedScreen({super.key, this.onOpenMessages, this.onOpenGroups, this.onOpenProfile});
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
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: _darkBlue));
  }

  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Notifications (خبرتیاوې)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _darkBlue)),
            const SizedBox(height: 12),
            const ListTile(leading: CircleAvatar(backgroundColor: Color(0xFFE6F2FF), child: Icon(Icons.public, color: _blue)), title: Text('Welcome to One World!'), subtitle: Text('Together for a better world • Just now')),
            const ListTile(leading: CircleAvatar(backgroundColor: Color(0xFFE6F2FF), child: Icon(Icons.favorite, color: Colors.red)), title: Text('Sara Nazari liked your post'), subtitle: Text('15 minutes ago')),
            const ListTile(leading: CircleAvatar(backgroundColor: Color(0xFFE6F2FF), child: Icon(Icons.groups, color: Colors.teal)), title: Text('New business ads in Market'), subtitle: Text('1 hour ago')),
          ],
        ),
      ),
    );
  }

  void _openCreateStory() {
    final sCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Create Story (نوې کیسه)', style: TextStyle(color: _darkBlue, fontWeight: FontWeight.bold)),
        content: TextField(controller: sCtrl, decoration: const InputDecoration(hintText: 'د کیسې لنډ متن ولیکئ...')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('لغوه')),
                    ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _blue, foregroundColor: Colors.white),
            onPressed: () {
              if (sCtrl.text.trim().isNotEmpty) {
                setState(() => _stories.insert(0, {'title': '${sCtrl.text.trim()}\nJust now', 'bg': _blue, 'icon': Icons.auto_awesome}));
                _toast('ستاسو کیسه خپره شوه!');
              }
              Navigator.pop(ctx);
            },
            child: const Text('خپرول'),
          ),
        ],
      ),
    );
  }
  void _openReels() {
    const p = 'https://';

    const g1 = '${p}flutter' '.github.io/';
    
    const g2 = '${p}commondatastorage' '.googleapis' '.com/';

    final List<Map<String, dynamic>> reels = [
      {
        'user': '@OneWorld_Official',
        'desc': 'د نړۍ تر ټولو ښکلي طبیعي منظرې 🌍✨ #OneWorld #Nature',
        'likes': '45.2K',
        'comments': '1,230',
        'url': '${g1}assets-for-api-docs/assets/videos/bee.mp4',
        'liked': false,
      },
      {
        'user': '@Tech_Future',
        'desc': 'د راتلونکي زمانې حیرانوونکې ټکنالوژي 🚀🤖 #Tech #Innovation',
        'likes': '82.9K',
        'comments': '3,410',
        'url': '${g1}assets-for-api-docs/assets/videos/butterfly.mp4',
        'liked': false,
      },
      {
        'user': '@World_Culture',
        'desc': 'د نړۍ کلتور او ښکلي ځایونه ❤️✨ #Culture #Explore',
        'likes': '95.1K',
        'comments': '4,120',
        'url': '${g2}gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
        'liked': false,
      },
    ];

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
                itemBuilder: (context, i) {
                  final r = reels[i];
                  final bool liked = r['liked'] == true;
                  return Stack(
                    children: [
                      _ReelVideoPlayer(url: r['url'] as String),
                      Positioned(
                        right: 14,
                        bottom: 90,
                        child: Column(
                          children: [
                            IconButton(
                              icon: Icon(liked ? Icons.favorite : Icons.favorite_border, color: liked ? Colors.red : Colors.white, size: 34),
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
                                Clipboard.setData(ClipboardData(text: r['desc'] as String));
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
                            Text(r['desc'] as String, style: const TextStyle(color: Colors.white, fontSize: 14)),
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
                decoration: BoxDecoration(gradient: const LinearGradient(colors: [_blue, _darkBlue]), borderRadius: BorderRadius.circular(20)),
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
      onTap: () { _snd(); setState(() => _topTab = idx); onTap(); },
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
      onTap: () { _snd(); if (onTap != null) onTap(); },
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
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(author, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87)),
                if (verified) ...[const SizedBox(width: 4), const Icon(Icons.verified, color: _blue, size: 17)],
              ]),
              Row(children: [Text('$time • ', style: const TextStyle(color: Colors.grey, fontSize: 12)), const Icon(Icons.public, size: 13, color: Colors.grey)]),
            ])),
            const Icon(Icons.more_horiz, color: Colors.grey),
          ]),
          const SizedBox(height: 10),
          Text(text, style: const TextStyle(fontSize: 15, color: Colors.black87, height: 1.35)),
          if (showGlobeBanner) ...[
            const SizedBox(height: 10),
            Container(
              height: 175,
              width: double.infinity,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), gradient: const RadialGradient(colors: [Color(0xFF4FC3F7), Color(0xFF01579B), Color(0xFF002171)], radius: 1.1)),
              child: const Center(child: AquaGlobeIcon(size: 130)),
            ),
          ],
          const SizedBox(height: 10),
          Text(stats, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const Divider(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              InkWell(
                onTap: () { _snd(); onLike(); },
                child: Row(children: [
                  Icon(liked ? Icons.thumb_up : Icons.thumb_up_outlined, size: 19, color: liked ? _blue : Colors.grey.shade700),
                  const SizedBox(width: 5),
                  Text('Like', style: TextStyle(color: liked ? _blue : Colors.grey.shade700, fontWeight: FontWeight.w600)),
                ]),
              ),
              InkWell(
                onTap: () { _snd(); _openCommentDialog(author); },
                child: Row(children: [Icon(Icons.chat_bubble_outline, size: 19, color: Colors.grey.shade700), const SizedBox(width: 5), Text('Comment', style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w600))]),
              ),
              InkWell(
                onTap: () { _snd(); Clipboard.setData(ClipboardData(text: text)); _toast('د پوسټ لینک کاپي شو!'); },
                child: Row(children: [Icon(Icons.share_outlined, size: 19, color: Colors.grey.shade700), const SizedBox(width: 5), Text('Share', style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w600))]),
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
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                child: Column(children: [
                  Row(children: [
                    const AquaGlobeIcon(size: 44),
                    const SizedBox(width: 10),
                    const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('One World', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: _darkBlue)),
                      Text('Together for a better world', style: TextStyle(fontSize: 12, color: _blue)),
                    ])),
                    CircleAvatar(backgroundColor: const Color(0xFFEBF3FC), child: IconButton(icon: const Icon(Icons.search, color: _darkBlue), onPressed: () { if (widget.onOpenMessages != null) widget.onOpenMessages!(); })),
                    const SizedBox(width: 8),
                    Stack(children: [
                      CircleAvatar(backgroundColor: const Color(0xFFEBF3FC), child: IconButton(icon: const Icon(Icons.notifications, color: _darkBlue), onPressed: _showNotifications)),
                      const Positioned(right: 2, top: 2, child: CircleAvatar(radius: 8, backgroundColor: Colors.red, child: Text('3', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)))),
                    ]),
                  ]),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: [
                      _topPill(0, Icons.home, 'Home', () {}),
                      _topPill(1, Icons.people, 'Friends', () { if (widget.onOpenMessages != null) widget.onOpenMessages!(); }),
                      _topPill(2, Icons.groups, 'Groups', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GroupsScreen()))),
                      _topPill(3, Icons.video_library, 'Reels', _openReels),
                      _topPill(4, Icons.sensors, 'Live', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CallScreen(callId: 'one_world_live', receiverName: 'One World Live', isVideo: true)))),
                      _topPill(5, Icons.grid_view, 'More', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BusinessScreen()))),
                    ]),
                  ),
                ]),
              ),
              Container(
                color: Colors.white,
                height: 155,
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _storyCard(title: 'Create Story', bg: const Color(0xFF1976D2), isCreate: true, onTap: _openCreateStory),
                    ..._stories.map((s) => _storyCard(title: s['title'], bg: s['bg'], icon: s['icon'], onTap: () => _toast(s['title'].toString().replaceAll('\n', ' - ')))),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () { _snd(); _showWallet(); },
                child: Container(
                  margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(gradient: const LinearGradient(colors: [_blue, _darkBlue]), borderRadius: BorderRadius.circular(16)),
                  child: Row(children: [
                    const Icon(Icons.account_balance_wallet, color: Colors.white, size: 32),
                    const SizedBox(width: 10),
                    const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('One World Wallet', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('Send • Receive • Pay Globally', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ])),
                    Text('USD ${_balance.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                  ]),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                color: Colors.white,
                child: Row(children: [
                  GestureDetector(onTap: widget.onOpenProfile, child: const CircleAvatar(backgroundColor: Color(0xFFE6F2FF), child: Icon(Icons.person, color: _blue))),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: _openCreatePost,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(24)),
                        child: const Text("What's on your mind? (څه فکر کوئ؟)", style: TextStyle(color: Colors.grey)),
                      ),
                    ),
                  ),
                ]),
              ),
              ..._userPosts.map((p) => _postCard(
                author: p['name'] ?? 'You',
                time: p['time'] ?? 'Just now',
                text: p['text'] ?? '',
                stats: '1 Like • 0 Comments',
                liked: false,
                onLike: () => _toast('Liked!'),
              )),
              _postCard(
                author: 'One World Official',
                time: '2h',
                verified: true,
                showGlobeBanner: true,
                text: 'Welcome to One World! Together for a better world. 🌍💙',
                stats: '${_liked1 ? '1.2K' : '1.1K'} Likes • 340 Comments',
                liked: _liked1,
                onLike: () => setState(() => _liked1 = !_liked1),
              ),
              _postCard(
                author: 'Ahmad Shah',
                time: '5h',
                text: 'Connecting people across Afghanistan and the world! 🇦🇫✨',
                stats: '${_liked2 ? '846' : '845'} Likes • 92 Comments',
                liked: _liked2,
                onLike: () => setState(() => _liked2 = !_liked2),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),    );
  }
}

class _ReelVideoPlayer extends StatefulWidget {
  final String url;
  const _ReelVideoPlayer({required this.url});

  @override
  State<_ReelVideoPlayer> createState() => _ReelVideoPlayerState();
}

class _ReelVideoPlayerState extends State<_ReelVideoPlayer> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..initialize().then((_) {
        if (mounted) {
          setState(() {});
          _controller.setLooping(true);
          _controller.play();
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }
    return GestureDetector(
      onTap: () => _controller.value.isPlaying ? _controller.pause() : _controller.play(),
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _controller.value.size.width,
            height: _controller.value.size.height,
            child: VideoPlayer(_controller),
          ),
        ),
      ),
    );
  }
}
