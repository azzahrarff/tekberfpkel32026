
import 'package:flutter/material.dart';

import '../../core/services/supabase_service.dart';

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

  List<Map<String, dynamic>> data = [];
  int? profileId;

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  // Mengambil notifikasi berdasarkan profil pengguna yang login.
  Future<void> loadNotifications() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final user = SupabaseService.currentUser;

      if (user == null) {
        throw Exception('Silakan login terlebih dahulu.');
      }

      // Mengambil ID profil berdasarkan ID akun Auth.
      final profile = await SupabaseService.client
          .from('profiles')
          .select('id')
          .eq('auth_user_id', user.id)
          .maybeSingle();

      if (profile == null) {
        throw Exception('Data profil pengguna tidak ditemukan.');
      }

      profileId = (profile['id'] as num).toInt();

      // Mengambil notifikasi milik profil pengguna.
      final response = await SupabaseService.client
          .from('notifications')
          .select(
            'id, profile_id, project_id, budget_id, '
            'notification_type, title, message, is_read, created_at',
          )
          .eq('profile_id', profileId!)
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        data = List<Map<String, dynamic>>.from(response);
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  // Mengubah jenis notifikasi database menjadi kategori tampilan.
  String getCategory(Map<String, dynamic> n) {
    final type = (n['notification_type'] ?? '')
        .toString()
        .toLowerCase();

    if (type.contains('project') || type.contains('proyek')) {
      return 'Proyek';
    }

    if (type.contains('budget') || type.contains('anggaran')) {
      return 'Anggaran';
    }

    if (type.contains('account') ||
        type.contains('akun') ||
        type.contains('profile') ||
        type.contains('user')) {
      return 'Akun';
    }

    return 'Lainnya';
  }

  IconData getIcon(String type) {
    switch (type) {
      case 'Proyek':
        return Icons.folder_open_rounded;
      case 'Anggaran':
        return Icons.account_balance_wallet_rounded;
      case 'Akun':
        return Icons.person_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color getColor(String type) {
    switch (type) {
      case 'Proyek':
        return blue;
      case 'Anggaran':
        return const Color(0xFF2E9D78);
      case 'Akun':
        return const Color(0xFFDB9A42);
      default:
        return Colors.blueGrey;
    }
  }

  int get unread => data.where((n) => n['is_read'] == false).length;

  List<Map<String, dynamic>> get filtered {
    if (category == 'Semua') return data;

    return data.where((n) => getCategory(n) == category).toList();
  }

  // Format waktu notifikasi.
  String formatTime(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '');

    if (date == null) return '-';

    final difference = DateTime.now().difference(date.toLocal());

    if (difference.inMinutes < 1) return 'Baru saja';
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} menit yang lalu';
    }
    if (difference.inHours < 24) {
      return '${difference.inHours} jam yang lalu';
    }
    if (difference.inDays == 1) return 'Kemarin';
    if (difference.inDays < 7) {
      return '${difference.inDays} hari yang lalu';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  // Mengelompokkan notifikasi berdasarkan tanggal.
  String getGroup(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '');

    if (date == null) return 'Lainnya';

    final now = DateTime.now();
    final localDate = date.toLocal();

    final today = DateTime(now.year, now.month, now.day);
    final notificationDate = DateTime(
      localDate.year,
      localDate.month,
      localDate.day,
    );

    final difference = today.difference(notificationDate).inDays;

    if (difference == 0) return 'Hari Ini';
    if (difference == 1) return 'Kemarin';
    if (difference >= 2 && difference < 7) return 'Minggu Ini';

    return 'Sebelumnya';
  }

  // Menandai seluruh notifikasi sebagai sudah dibaca di Supabase.
  Future<void> markAllRead() async {
    if (profileId == null || unread == 0) return;

    try {
      await SupabaseService.client
          .from('notifications')
          .update({'is_read': true})
          .eq('profile_id', profileId!)
          .eq('is_read', false);

      if (!mounted) return;

      setState(() {
        for (final n in data) {
          n['is_read'] = true;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua notifikasi telah dibaca.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui notifikasi: $e')),
      );
    }
  }

  // Menandai satu notifikasi sebagai sudah dibaca.
  Future<void> openNotification(Map<String, dynamic> n) async {
    if (n['is_read'] == false) {
      try {
        await SupabaseService.client
            .from('notifications')
            .update({'is_read': true})
            .eq('id', n['id'])
            .eq('profile_id', profileId!);

        if (!mounted) return;

        setState(() {
          n['is_read'] = true;
        });
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui status: $e')),
        );
        return;
      }
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          n['title']?.toString() ?? 'Notifikasi',
          style: const TextStyle(color: navy),
        ),
        content: Text(n['message']?.toString() ?? '-'),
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
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton(
            onPressed: unread == 0 || isLoading ? null : markAllRead,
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
                Text(
                  '$unread pemberitahuan belum dibaca',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Kategori',
                  style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: ['Semua', 'Proyek', 'Anggaran', 'Akun']
                      .map(
                        (c) => ChoiceChip(
                          label: Text(c),
                          selected: category == c,
                          selectedColor: navy,
                          showCheckmark: false,
                          labelStyle: TextStyle(
                            color: category == c ? Colors.white : navy,
                          ),
                          onSelected: (_) {
                            setState(() {
                              category = c;
                            });
                          },
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          Expanded(child: buildNotificationBody()),
        ],
      ),
    );
  }

  Widget buildNotificationBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 12),
              const Text(
                'Gagal memuat notifikasi',
                style: TextStyle(
                  color: navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: loadNotifications,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (filtered.isEmpty) {
      return RefreshIndicator(
        onRefresh: loadNotifications,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 100),
            Icon(
              Icons.notifications_none_rounded,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Center(
              child: Text(
                'Belum ada notifikasi',
                style: TextStyle(
                  color: navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 6),
            Center(
              child: Text(
                'Notifikasi terbaru akan muncul di sini.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      );
    }

    final groups = ['Hari Ini', 'Kemarin', 'Minggu Ini', 'Sebelumnya'];

    return RefreshIndicator(
      onRefresh: loadNotifications,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          for (final group in groups)
            if (filtered.any((n) => getGroup(n['created_at']) == group)) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 12, top: 4),
                child: Text(
                  group.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.blueGrey,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
              for (final n in filtered.where(
                (n) => getGroup(n['created_at']) == group,
              ))
                notificationCard(n),
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }

  Widget notificationCard(Map<String, dynamic> n) {
    final type = getCategory(n);
    final color = getColor(type);
    final read = n['is_read'] == true;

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
                      child: Icon(getIcon(type), color: color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            n['title']?.toString() ?? 'Notifikasi',
                            style: const TextStyle(
                              color: navy,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            n['message']?.toString() ?? '-',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$type • ${formatTime(n['created_at'])}',
                            style: TextStyle(
                              fontSize: 10,
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!read)
                      const Icon(Icons.circle, size: 9, color: blue),
                    const Icon(
                      Icons.chevron_right,
                      color: Colors.grey,
                    ),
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
