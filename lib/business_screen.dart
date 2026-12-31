import 'package:flutter/material.dart';
import 'chat_screen.dart';

class BusinessScreen extends StatefulWidget {
  const BusinessScreen({super.key});
  @override
  State<BusinessScreen> createState() => _BusinessScreenState();
}

class _BusinessScreenState extends State<BusinessScreen> {
  static const _blue = Color(0xFF0077E6);
  static const _darkBlue = Color(0xFF004E9A);

  final List<Map<String, dynamic>> _ads = [
    {
      'title': 'د کندهار خالص انار (صادراتي)',
      'price': '۱,۲۰۰ افغانی / کارتن',
      'company': 'احمدزي تجارتي شرکت • کندهار، افغانستان',
      'icon': Icons.local_shipping_rounded,
      'color': const Color(0xFF0077E6),
    },
    {
      'title': 'اصلي افغاني غالۍ (لاسي اوبدل شوې)',
      'price': '۱۸,۵۰۰ افغانی',
      'company': 'هرات هنري صنایع • هرات، افغانستان',
      'icon': Icons.storefront_rounded,
      'color': const Color(0xFF00897B),
    },
    {
      'title': 'سولر پینل او بیټرۍ سیستم',
      'price': '۳۵,۰۰۰ افغانی',
      'company': 'نور انرژي مرکز • کابل، افغانستان',
      'icon': Icons.solar_power_rounded,
      'color': const Color(0xFF0288D1),
    },
    {
      'title': 'زعفران (لومړۍ درجه - ۱۰ ګرامه)',
      'price': '۱,۵۰۰ افغانی',
      'company': 'پښتون زرعتي شرکت • کندهار، افغانستان',
      'icon': Icons.eco_rounded,
      'color': const Color(0xFF2E7D32),
    },
  ];

  void _addNewAd() {
    final tCtrl = TextEditingController();
    final pCtrl = TextEditingController();
    final cCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('نوی اعلان / New Ad', style: TextStyle(color: _darkBlue, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: tCtrl, decoration: const InputDecoration(labelText: 'د جنس نوم (Product Title)')),
            TextField(controller: pCtrl, decoration: const InputDecoration(labelText: 'بیه (Price)')),
            TextField(controller: cCtrl, decoration: const InputDecoration(labelText: 'شرکت او ځای (Company & City)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('لغوه')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _blue, foregroundColor: Colors.white),
            onPressed: () {
              if (tCtrl.text.trim().isNotEmpty) {
                setState(() {
                  _ads.insert(0, {
                    'title': tCtrl.text.trim(),
                    'price': pCtrl.text.trim().isEmpty ? 'تماس ونیسئ' : pCtrl.text.trim(),
                    'company': cCtrl.text.trim().isEmpty ? 'One World Market' : cCtrl.text.trim(),
                    'icon': Icons.shopping_bag_rounded,
                    'color': _blue,
                  });
                });
              }
              Navigator.pop(ctx);
            },
            child: const Text('خپرول'),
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
        title: const Text('One World Market', style: TextStyle(color: _darkBlue, fontWeight: FontWeight.bold)),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00A884),
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
              ),
              onPressed: _addNewAd,
              icon: const Icon(Icons.add_business, size: 18),
              label: const Text('نوی اعلان', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: _ads.length,
        itemBuilder: (context, i) {
          final item = _ads[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [BoxShadow(color: _blue.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: (item['color'] as Color).withValues(alpha: 0.12),
                  child: Icon(item['icon'] as IconData, color: item['color'] as Color, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['title'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _darkBlue)),
                      const SizedBox(height: 4),
                      Text(item['price'], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF00A884))),
                      const SizedBox(height: 4),
                      Text(item['company'], style: const TextStyle(fontSize: 12, color: Colors.black54)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chat_bubble_rounded, color: _blue),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ChatScreen(chatId: 'market_$i', receiverName: item['title'], receiverId: 'seller_$i')),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
