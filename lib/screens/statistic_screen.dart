import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../services/api_service.dart';

class StatisticScreen extends StatefulWidget {
  const StatisticScreen({super.key});

  @override
  State<StatisticScreen> createState() => _StatisticScreenState();
}

class _StatisticScreenState extends State<StatisticScreen> {
  final ApiService _apiService = ApiService();

  bool _isLoading = true;
  String? _errorMessage;

  int _totalPilah = 0;
  int _daurUlang = 0;
  int _pemanfaatanKembali = 0;
  int _peningkatanNilai = 0;
  int _pengomposan = 0;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  Future<void> _loadStatistics() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiService.getAllUserData();
      if (!mounted) return;

      if (response['status'] == 'success') {
        final data = response['data'];
        final stats = (data is Map ? data['stats'] : null) as Map? ?? {};

        setState(() {
          _totalPilah = _toInt(stats['total_pilah']);
          _daurUlang = _toInt(stats['daur_ulang']);
          _pemanfaatanKembali = _toInt(stats['pemanfaatan_kembali']);
          _peningkatanNilai = _toInt(stats['peningkatan_nilai']);
          _pengomposan = _toInt(stats['pengomposan']);
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = response['message']?.toString() ??
              'Gagal memuat data statistik';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Terjadi kesalahan saat mengambil statistik: $e';
        _isLoading = false;
      });
    }
  }

  // Fungsi untuk memicu Share ke Media Sosial
  void _shareStatistics(BuildContext context) {
    final String textToShare =
        '🌱 Saya sudah memilah $_totalPilah barang bekas di aplikasi PILAH.IN! '
        'Yuk, ikutan jaga lingkungan dan kelola sampahmu dengan lebih pintar. ♻️\n\n'
        '#PILAHIN #KelolaSampah #PeduliLingkungan';

    Share.share(textToShare, subject: 'Pencapaian Pemilahan Sampah PILAH.IN');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF137516)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Statistik Saya',
          style: TextStyle(
            color: Color(0xFF137516),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF137516)),
            onPressed: _loadStatistics,
            tooltip: 'Muat Ulang',
          ),
          IconButton(
            icon: const Icon(Icons.share, color: Color(0xFF137516)),
            onPressed: () => _shareStatistics(context),
            tooltip: 'Bagikan',
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF137516)),
              )
            : _errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF137516),
                            ),
                            onPressed: _loadStatistics,
                            child: const Text(
                              'Coba Lagi',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    color: const Color(0xFF137516),
                    onRefresh: _loadStatistics,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20.0,
                        vertical: 16.0,
                      ),
                      children: [
                        const SizedBox(height: 10),
                        // Total barang dipilah
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '$_totalPilah',
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF137516),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'barang sudah dipilah',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Rincian Kategori Statistik
                        _buildStatItem('$_daurUlang', 'Daur Ulang'),
                        _buildStatItem(
                          '$_pemanfaatanKembali',
                          'Pemanfaatan Kembali',
                        ),
                        _buildStatItem(
                          '$_peningkatanNilai',
                          'Peningkatan Nilai',
                        ),
                        _buildStatItem('$_pengomposan', 'Pengomposan'),

                        const SizedBox(height: 28),

                        // Tombol Bagikan Pencapaian di Bawah
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF137516),
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () => _shareStatistics(context),
                          icon: const Icon(
                            Icons.share_outlined,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Bagikan Pencapaian ke Media Sosial',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildStatItem(String count, String label) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF59D),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Text(
            count,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF137516),
            ),
          ),
          const SizedBox(width: 20),
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF137516),
            ),
          ),
        ],
      ),
    );
  }
}