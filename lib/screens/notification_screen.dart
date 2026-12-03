import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/local_notification_service.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  bool _dailyReminder = true;
  bool _quizReminder = true;
  bool _isLoading = true;
  String? _errorMessage;
  List<dynamic> _notifications = [];

  @override
  void initState() {
    super.initState();
    _initLocalAndLoadNotifications();
  }

  Future<void> _initLocalAndLoadNotifications() async {
    try {
      await LocalNotificationService.instance.init();
      await LocalNotificationService.instance.setDailyReminder(_dailyReminder);
      await LocalNotificationService.instance.setQuizReminder(_quizReminder);
    } catch (_) {
      // Tetap lanjut memuat notifikasi dari server meskipun setup lokal gagal
    }
    await _loadNotifications();
  }

  Future<void> _onToggleDailyReminder(bool value) async {
    setState(() => _dailyReminder = value);
    try {
      await LocalNotificationService.instance.setDailyReminder(value);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value
                ? 'Pengingat Pilah Harian diaktifkan (18:00 WIB).'
                : 'Pengingat Pilah Harian dimatikan.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memperbarui jadwal Pengingat Pilah Harian.'),
        ),
      );
    }
  }

  Future<void> _onToggleQuizReminder(bool value) async {
    setState(() => _quizReminder = value);
    try {
      await LocalNotificationService.instance.setQuizReminder(value);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value
                ? 'Notifikasi Kuis & Tantangan diaktifkan (20:00 WIB).'
                : 'Notifikasi Kuis & Tantangan dimatikan.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memperbarui jadwal Notifikasi Kuis.'),
        ),
      );
    }
  }

  Future<void> _triggerTestPopup() async {
    try {
      await LocalNotificationService.instance.showTestNotification();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Notifikasi uji coba dikirim. Coba tekan Home / keluar aplikasi untuk melihat pop-up.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menampilkan notifikasi uji coba.'),
        ),
      );
    }
  }

  Future<void> _loadNotifications() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await ApiService().getNotifications();
      if (!mounted) return;

      if (res['status'] == 'success' && res['data'] is List) {
        setState(() {
          _notifications = List<dynamic>.from(res['data'] as List);
        });
      } else {
        setState(() {
          _errorMessage =
              res['message']?.toString() ?? 'Gagal memuat notifikasi.';
        });
      }
    } on DioException {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal terhubung ke server untuk memuat notifikasi.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Terjadi kesalahan saat membaca notifikasi.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _formatTypeLabel(String rawType) {
    switch (rawType.trim().toLowerCase()) {
      case 'tips':
        return 'Tips Pilah';
      case 'event':
        return 'Event';
      case 'info':
      default:
        return 'Info';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0D5C10)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0D5C10),
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadNotifications,
          color: const Color(0xFF137516),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4FBF4),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFC8E6C9)),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: const Color(0xFF137516),
                        title: const Text(
                          'Pengingat Pilah Harian',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.black87,
                          ),
                        ),
                        subtitle: const Text(
                          'Pengingat rutin untuk memilah sampah & cek bank sampah',
                          style: TextStyle(fontSize: 12.5, color: Colors.black54),
                        ),
                        value: _dailyReminder,
                        onChanged: _onToggleDailyReminder,
                      ),
                      const Divider(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: const Color(0xFF137516),
                        title: const Text(
                          'Notifikasi Kuis & Tantangan',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.black87,
                          ),
                        ),
                        subtitle: const Text(
                          'Info latihan kuis untuk mengasah pemahaman pemilahan',
                          style: TextStyle(fontSize: 12.5, color: Colors.black54),
                        ),
                        value: _quizReminder,
                        onChanged: _onToggleQuizReminder,
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF0D5C10),
                            side: const BorderSide(color: Color(0xFF2E7D32)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _triggerTestPopup,
                          icon: const Icon(
                            Icons.notifications_active_outlined,
                            size: 18,
                          ),
                          label: const Text(
                            'Tes Notifikasi Pop-up di HP',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Pesan Terbaru',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87,
                      ),
                    ),
                    if (!_isLoading && _errorMessage == null)
                      Text(
                        '${_notifications.length} pesan',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF137516),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF137516),
                      ),
                    ),
                  )
                else if (_errorMessage != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF5F5),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFFFCDD2)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF137516),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _loadNotifications,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  )
                else if (_notifications.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FBF9),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFC8E6C9)),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.notifications_none_rounded,
                          size: 38,
                          color: Color(0xFF137516),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Belum ada notifikasi baru',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0D5C10),
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Pesan pengumuman atau tips dari admin akan tampil di sini.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12.5, color: Colors.black54),
                        ),
                      ],
                    ),
                  )
                else
                  ..._notifications.map((rawItem) {
                    final item = rawItem is Map
                        ? Map<String, dynamic>.from(rawItem)
                        : <String, dynamic>{};
                    final title = (item['title'] ?? 'Notifikasi').toString();
                    final body = (item['message'] ?? '').toString();
                    final time = (item['created_at'] ?? '').toString();
                    final typeLabel = _formatTypeLabel(
                      (item['type'] ?? 'info').toString(),
                    );

                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF2E7D32),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F5E9),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  typeLabel,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0D5C10),
                                  ),
                                ),
                              ),
                              if (time.isNotEmpty)
                                Flexible(
                                  child: Text(
                                    time,
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Colors.black87,
                            ),
                          ),
                          if (body.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              body,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}