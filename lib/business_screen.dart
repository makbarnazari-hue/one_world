import 'package:flutter/material.dart';

class BusinessScreen extends StatefulWidget {
  const BusinessScreen({super.key});

  @override
  State<BusinessScreen> createState() => _BusinessScreenState();
}

class _BusinessScreenState extends State<BusinessScreen> {
  final List<Map<String, dynamic>> _products = [
    {
      'title': 'د کندهار خالص انار (صادراتي)',
      'price': '۱,۲۰۰ افغانۍ / کارټن',
      'seller': 'احمدزي تجارتي شرکت',
      'location': 'کندهار، افغانستان',
      'icon': Icons.local_shipping,
    },
    {
      'title': 'اصلي افغاني غالۍ (لاسي اوبدل شوې)',
      'price': '۱۸,۵۰۰ افغانۍ',
      'seller': 'هرات هنري صنایع',
      'location': 'هرات، افغانستان',
      'icon': Icons.store,
    },
    {
      'title': 'سولر پینل او بیټرۍ سیسټم',
      'price': '۳۵,۰۰۰ افغانۍ',
      'seller': 'نور انرژي مرکز',
      'location': 'کابل، افغانستان',
      'icon': Icons.solar_power,
    },
    {
      'title': 'زعفران (لومړۍ درجه - ۱۰ ګرامه)',
      'price': '۱,۵۰۰ افغانۍ',
      'seller': 'پښتون زرعتي شرکت',
      'location': 'کندهار، افغانستان',
      'icon': Icons.eco,
    },
  ];

  void _showAddProductDialog() {
    final titleController = TextEditingController();
    final priceController = TextEditingController();
    final locationController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('نوی اعلان / توکی ثبتول'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'د توکي یا خدمت نوم'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: 'بیه (مثلاً: ۵۰۰ افغانۍ)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: locationController,
              decoration: const InputDecoration(labelText: 'ښار / موقعیت'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('لغوه'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.trim().isNotEmpty) {
                setState(() {
                  _products.insert(0, {
                    'title': titleController.text.trim(),
                    'price': priceController.text.trim().isEmpty ? 'بیه په اړیکه کې' : priceController.text.trim(),
                    'seller': 'تاسو (کاروباري حساب)',
                    'location': locationController.text.trim().isEmpty ? 'افغانستان' : locationController.text.trim(),
                    'icon': Icons.shopping_bag,
                  });
                });
                Navigator.pop(context);
              }
            },
            child: const Text('خپرول'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'کاروبار او بازار (Market)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: _showAddProductDialog,
                icon: const Icon(Icons.add_business),
                label: const Text('نوی اعلان'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            itemCount: _products.length,
            itemBuilder: (context, index) {
              final item = _products[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: Container(
                    width: 55,
                    height: 55,
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(item['icon'], color: const Color(0xFF0A66C2), size: 30),
                  ),
                  title: Text(item['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        item['price'],
                        style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text('${item['seller']} • ${item['location']}', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.message_outlined, color: Color(0xFF0A66C2)),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('له ${item['seller']} سره د اړیکې پیغام پرانیستل شو')),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
