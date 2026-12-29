import 'package:flutter/material.dart';
import 'app_language.dart';

class BusinessScreen extends StatefulWidget {
  const BusinessScreen({super.key});

  @override
  State<BusinessScreen> createState() => _BusinessScreenState();
}

class _BusinessScreenState extends State<BusinessScreen> {
  final List<Map<String, dynamic>> _products = [
    {
      'title_ps': 'د کندهار خالص انار (صادراتي)',
      'title_en': 'Pure Kandahar Pomegranates (Export)',
      'price_ps': '۱,۲۰۰ افغانی / کارټن',
      'price_en': '1,200 AFN / Carton',
      'seller_ps': 'احمدزي تجارتي شرکت • کندهار، افغانستان',
      'seller_en': 'Ahmadzai Trading Co. • Kandahar, Afghanistan',
      'icon': Icons.local_shipping,
    },
    {
      'title_ps': 'اصلي افغاني غالۍ (لاسي اوبدل شوې)',
      'title_en': 'Authentic Afghan Carpet (Handmade)',
      'price_ps': '۱۸,۵۰۰ افغانی',
      'price_en': '18,500 AFN',
      'seller_ps': 'هرات هنري صنایع • هرات، افغانستان',
      'seller_en': 'Herat Handicrafts • Herat, Afghanistan',
      'icon': Icons.store,
    },
    {
      'title_ps': 'سولر پینل او بیټرۍ سیسټم',
      'title_en': 'Solar Panel & Battery System',
      'price_ps': '۳۵,۰۰۰ افغانی',
      'price_en': '35,000 AFN',
      'seller_ps': 'نور انرژي مرکز • کابل، افغانستان',
      'seller_en': 'Noor Energy Center • Kabul, Afghanistan',
      'icon': Icons.solar_power,
    },
    {
      'title_ps': 'زعفران (لومړۍ درجه - ۱۰ ګرامه)',
      'title_en': 'Saffron (Grade A - 10g)',
      'price_ps': '۱,۵۰۰ افغانی',
      'price_en': '1,500 AFN',
      'seller_ps': 'پښتون زرعتي شرکت • کندهار، افغانستان',
      'seller_en': 'Pashtun Agro Co. • Kandahar, Afghanistan',
      'icon': Icons.eco,
    },
  ];

  bool get _isRtl =>
      AppLanguage.currentLang == 'ps' ||
      AppLanguage.currentLang == 'fa' ||
      AppLanguage.currentLang == 'ar' ||
      AppLanguage.currentLang == 'ur';

  void _showAddProductDialog() {
    final titleCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final locCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLanguage.t('new_ad')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: InputDecoration(
                labelText: _isRtl ? 'د توکي یا خدمت نوم' : 'Product or Service Name',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: priceCtrl,
              decoration: InputDecoration(
                labelText: _isRtl ? 'بیه (مثلاً: ۵۰۰ افغانی)' : 'Price (e.g. 500 AFN)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: locCtrl,
              decoration: InputDecoration(
                labelText: _isRtl ? 'ښار / موقعیت' : 'City / Location',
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
              if (titleCtrl.text.trim().isEmpty) return;
              final title = titleCtrl.text.trim();
              final price = priceCtrl.text.trim().isEmpty ? '---' : priceCtrl.text.trim();
              final loc = locCtrl.text.trim().isEmpty ? 'One World' : locCtrl.text.trim();
              setState(() {
                _products.insert(0, {
                  'title_ps': title,
                  'title_en': title,
                  'price_ps': price,
                  'price_en': price,
                  'seller_ps': '${AppLanguage.t('you_user')} • $loc',
                  'seller_en': '${AppLanguage.t('you_user')} • $loc',
                  'icon': Icons.shopping_bag,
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
              AppLanguage.t('market_title'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            ElevatedButton.icon(
              onPressed: _showAddProductDialog,
              icon: const Icon(Icons.add_business),
              label: Text(AppLanguage.t('new_ad')),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._products.map((item) {
          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: const Color(0xFFE0F7FA),
                child: Icon(item['icon'], color: const Color(0xFF0083B0)),
              ),
              title: Text(
                _isRtl ? item['title_ps'] : item['title_en'],
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    _isRtl ? item['price_ps'] : item['price_en'],
                    style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _isRtl ? item['seller_ps'] : item['seller_en'],
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.chat_outlined, color: Color(0xFF0083B0)),
                onPressed: () {},
              ),
            ),
          );
        }),
      ],
    );
  }
}
