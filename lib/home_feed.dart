import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'aqua_globe_icon.dart';
import 'chat_screen.dart';
import 'call_screen.dart';
import 'business_screen.dart';
import 'profile_screen.dart';

class HomeFeedScreen extends StatefulWidget {
  final VoidCallback? onOpenMessages;
  final VoidCallback? onOpenGroups;
  final VoidCallback? onOpenProfile;
  const HomeFeedScreen({super.key, this.onOpenMessages, this.onOpenGroups, this.onOpenProfile});
  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  static const _primaryBlue = Color(0xFF0077E6);
  static const _darkBlue = Color(0xFF004E9A);

  void _snd() {
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.lightImpact();
  }

  Widget _gridCard(IconData icon, String title, Color iconColor, VoidCallback onTap) {
    return InkWell(
      onTap: () { _snd(); onTap(); },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: _primaryBlue.withValues(alpha: 0.12), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 28),
            ),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(color: _darkBlue, fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  void _showWalletSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF0077E6), Color(0xFF004E9A)]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('One World Wallet', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  SizedBox(height: 6),
                  Text('\$ 123.50', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _walletAction(Icons.arrow_upward, 'Send'),
                _walletAction(Icons.arrow_downward, 'Receive'),
                _walletAction(Icons.qr_code, 'QR Code'),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _walletAction(IconData icon, String label) {
    return Column(
      children: [
        CircleAvatar(radius: 24, backgroundColor: const Color(0xFFE6F2FF), child: Icon(icon, color: _primaryBlue)),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(color: _darkBlue, fontWeight: FontWeight.w600)),
      ],
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFD6EAFF), Color(0xFFF4F9FF), Colors.white],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.menu, color: _darkBlue, size: 28),
                      onPressed: () { if (widget.onOpenProfile != null) widget.onOpenProfile!(); },
                    ),
                    const Text('ONE WORLD', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1.2, color: _darkBlue)),
                    IconButton(icon: const Icon(Icons.notifications_none, color: _darkBlue, size: 28), onPressed: () {}),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: _primaryBlue.withValues(alpha: 0.2), blurRadius: 20)],
                  ),
                  child: const AquaGlobeIcon(size: 95),
                ),
                                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF0077E6), Color(0xFF005BB5)]),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [BoxShadow(color: _primaryBlue.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: const Column(
                    children: [
                      Text('Welcome!', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      SizedBox(height: 2),
                      Text('Together for a better world', style: TextStyle(color: Colors.white70, fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                GridView.count(
                  shrinkWrap: true,

                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.95,
                  children: [
                    _gridCard(Icons.chat_bubble_rounded, 'Messages', const Color(0xFF0077E6), () {
                      if (widget.onOpenMessages != null) { widget.onOpenMessages!(); }
                      else { Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatScreen(chatId: 'global_chat', receiverName: 'Global Friends', receiverId: 'global'))); }
                    }),
                    _gridCard(Icons.live_tv_rounded, 'Live', const Color(0xFFE53935), () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const CallScreen(callId: 'one_world_live', receiverName: 'One World Live', isVideo: true)));
                    }),
                    _gridCard(Icons.account_balance_wallet_rounded, 'Wallet', const Color(0xFF00A884), _showWalletSheet),
                    _gridCard(Icons.call_rounded, 'Calls', const Color(0xFF1E88E5), () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const CallScreen(callId: 'quick_call', receiverName: 'One World Call', isVideo: false)));
                    }),
                    _gridCard(Icons.explore_rounded, 'Discover', const Color(0xFF00897B), () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const BusinessScreen()));
                    }),
                    _gridCard(Icons.person_rounded, 'Profile', const Color(0xFF3949AB), () {
                      if (widget.onOpenProfile != null) { widget.onOpenProfile!(); }
                      else { Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen(onLogout: () {}))); }
                    }),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [BoxShadow(color: _primaryBlue.withValues(alpha: 0.08), blurRadius: 10)],
                  ),
                  child: const Row(
                    children: [
                      CircleAvatar(backgroundColor: Color(0xFFE6F2FF), child: Icon(Icons.public, color: _primaryBlue)),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('One World Global Community', style: TextStyle(fontWeight: FontWeight.bold, color: _darkBlue)),
                            SizedBox(height: 2),
                            Text('Talk • Translate • Connect with the world', style: TextStyle(color: Colors.black54, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
