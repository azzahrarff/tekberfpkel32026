
import 'package:flutter/material.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  static const navy = Color(0xFF183153);
  static const blue = Color(0xFF4A80C2);
  static const bg = Color(0xFFF7F9FC);

  String category = 'Semua';

  final List<Map<String, dynamic>> data = [
    {
      'title': 'Pembaruan Proyek',
      'message': 'Terdapat pembaruan pada salah satu proyek yang sedang kamu pantau.',
      'time': 'Baru saja',
      'category': 'Proyek',
      'group': 'Hari Ini',
      'icon': Icons.folder_open_rounded,
      'color': Color(0xFF4A80C2),
      'read': false,
    },
    {
      'title': 'Informasi Anggaran',
      'message': 'Terdapat perubahan informasi pada anggaran proyek.',
      'time': '1 jam yang lalu',
      'category': 'Anggaran',
      'group': 'Hari Ini',
      'icon': Icons.account_balance_wallet_rounded,
      'color': Color(0xFF2E9D78),
      'read': false,
    },
    {
      'title': 'Informasi Akun',
      'message': 'Selamat datang! Pastikan informasi profil akunmu sudah sesuai.',
      'time': 'Kemarin',
      'category': 'Akun',
      'group': 'Kemarin',
      'icon': Icons.person_rounded,
      'color': Color(0xFFDB9A42),
      'read': true,
    },
    {
      'title': 'Pengingat Proyek',
      'message': 'Jangan lupa periksa perkembangan proyek yang sedang berjalan.',
      'time': '2 hari yang lalu',
      'category': 'Proyek',
      'group': 'Minggu Ini',
      'icon': Icons.notifications_active_rounded,
      'color': Color(0xFF4A80C2),
      'read': true,
    },
  ];

  int get unread => data.where((n) => !n['read']).length;

  List<Map<String, dynamic>> get filtered => category == 'Semua'
      ? data
      : data.where((n) => n['category'] == category).toList();

  void markAllRead() {
    setState(() {
      for (final n in data) {
        n['read'] = true;
      }
    });
  }

  void openNotification(Map<String, dynamic> n) {
    setState(() => n['read'] = true);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(n['title'], style: const TextStyle(color: navy)),
        content: Text(n['message']),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: navy),
        ),
        title: const Text(
          'Notifikasi',
          style: TextStyle(color: navy, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: unread == 0 ? null : markAllRead,
            child: const Text('Baca Semua'),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            color: Colors.white,
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$unread pemberitahuan belum dibaca',
                    style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 16),
                const Text('Kategori',
                    style: TextStyle(
                        color: navy, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: ['Semua', 'Proyek', 'Anggaran', 'Akun']
                      .map((c) => ChoiceChip(
                            label: Text(c),
                            selected: category == c,
                            selectedColor: navy,
                            showCheckmark: false,
                            labelStyle: TextStyle(
                              color: category == c ? Colors.white : navy,
                            ),
                            onSelected: (_) => setState(() => category = c),
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final group in ['Hari Ini', 'Kemarin', 'Minggu Ini'])
                  if (filtered.any((n) => n['group'] == group)) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12, top: 4),
                      child: Text(group.toUpperCase(),
                          style: const TextStyle(
                              color: Colors.blueGrey,
                              fontWeight: FontWeight.w600,
                              fontSize: 12)),
                    ),
                    for (final n in filtered.where((n) => n['group'] == group))
                      notificationCard(n),
                    const SizedBox(height: 8),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget notificationCard(Map<String, dynamic> n) {
    final Color color = n['color'];
    final bool read = n['read'];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: read ? Colors.white : const Color(0xFFF0F5FD),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE8EDF3)),
      ),
      child: InkWell(
        onTap: () => openNotification(n),
        borderRadius: BorderRadius.circular(14),
        child: Row(
          children: [
            if (!read)
              Container(
                width: 4,
                height: 110,
                decoration: const BoxDecoration(
                  color: blue,
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(14),
                  ),
                ),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 23,
                      backgroundColor: color.withValues(alpha: 0.12),
                      child: Icon(n['icon'], color: color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(n['title'],
                              style: const TextStyle(
                                  color: navy,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 5),
                          Text(n['message'],
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                  height: 1.4)),
                          const SizedBox(height: 8),
                          Text('${n['category']} • ${n['time']}',
                              style: TextStyle(
                                  fontSize: 10,
                                  color: color,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    if (!read)
                      const Icon(Icons.circle, size: 9, color: blue),
                    const Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
