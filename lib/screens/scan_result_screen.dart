import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'favorite_screen.dart';

class ScanResultScreen extends StatefulWidget {
  final String imagePath;
  final String wasteName;
  final String actionType;

  const ScanResultScreen({
    super.key,
    this.imagePath = 'assets/images/iconhasilpencarian_botolplastik.png',
    this.wasteName = 'Botol Air Mineral',
    this.actionType = 'Daur Ulang',
  });

  @override
  State<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends State<ScanResultScreen> {
  bool _isFavorite = false;
  bool _isTogglingFav = false;
  bool _isSubmittingSort = false;

  final List<String> _actionSteps = [
    'Kosongkan isi',
    'Lepaskan tutup dan label kemasan',
    'Bilas bila perlu',
    'Remas botol agar lebih hemat tempat',
  ];

  late final List<bool> _checkedSteps = List<bool>.filled(
    _actionSteps.length,
    false,
  );

  int get _completedCount => _checkedSteps.where((checked) => checked).length;

  @override
  void initState() {
    super.initState();
    _isFavorite = FavoriteStore.isFavorite(widget.wasteName);
    _syncFavoriteState();
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _syncFavoriteState() async {
    try {
      final res = await ApiService().getAllUserData();
      if (!mounted) return;
      if (res['status'] == 'success' && res['favorites'] is List) {
        final favs = (res['favorites'] as List)
            .map((e) => e.toString().trim().toLowerCase())
            .toList();
        final matched = favs.contains(widget.wasteName.trim().toLowerCase());
        setState(() => _isFavorite = matched);
      }
    } catch (_) {
      // Abaikan jika gagal sinkron awal
    }
  }

  Future<void> _toggleFavorite() async {
    if (_isTogglingFav) return;
    setState(() => _isTogglingFav = true);

    try {
      final res = await ApiService().toggleFavorite(widget.wasteName);
      if (!mounted) return;

      if (res['status'] == 'success') {
        final bool nowFavorited = res['favorited'] == true ||
            res['favorited'] == 1 ||
            res['favorited'] == 'true';

        setState(() => _isFavorite = nowFavorited);

        if (nowFavorited) {
          FavoriteStore.setItems([
            FavoriteWasteItem(
              id: widget.wasteName,
              title: widget.wasteName,
              material: 'Material PET',
              category: 'Plastik',
              imagePath: widget.imagePath,
              isRecyclable: true,
            ),
            ...FavoriteStore.items.value.where(
              (item) =>
                  item.title.trim().toLowerCase() !=
                  widget.wasteName.trim().toLowerCase(),
            ),
          ]);
          _showSnack('${widget.wasteName} ditambahkan ke koleksi favorit.');
        } else {
          FavoriteStore.removeByTitle(widget.wasteName);
          _showSnack('${widget.wasteName} dihapus dari koleksi favorit.');
        }
      } else {
        _showSnack(
          res['message']?.toString() ?? 'Gagal memperbarui status favorit.',
        );
      }
    } on DioException {
      _showSnack('Gagal terhubung ke server.');
    } catch (_) {
      _showSnack('Terjadi kesalahan saat menyimpan favorit.');
    } finally {
      if (mounted) {
        setState(() => _isTogglingFav = false);
      }
    }
  }

  Future<void> _handleDoneSorting() async {
    if (_isSubmittingSort) return;
    setState(() => _isSubmittingSort = true);

    try {
      await ApiService().addSorting(
        wasteName: widget.wasteName,
        actionType: widget.actionType,
      );
    } catch (_) {
      // Tetap izinkan kembali ke layar sebelumnya agar alur pengguna tidak tertahan
    } finally {
      if (mounted) {
        setState(() => _isSubmittingSort = false);
      }
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 50,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF137516)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: _isFavorite
                  ? const Color(0xFFFFEBEE)
                  : const Color(0xFFF1F8F1),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              tooltip: _isFavorite ? 'Hapus dari Favorit' : 'Simpan ke Favorit',
              onPressed: _isTogglingFav ? null : _toggleFavorite,
              icon: _isTogglingFav
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF137516),
                      ),
                    )
                  : Icon(
                      _isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: _isFavorite
                          ? const Color(0xFFE53935)
                          : const Color(0xFF137516),
                      size: 22,
                    ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Ilustrasi Hasil Scan
              Container(
                width: double.infinity,
                height: 142,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF59D),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Center(
                  child: Image.asset(
                    widget.imagePath,
                    height: 116,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Image.asset(
                      'assets/images/iconhasilpencarian_botolplastik.png',
                      height: 116,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.recycling,
                        size: 64,
                        color: Color(0xFF137516),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 2. Judul + Badge Material
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      widget.wasteName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF137516),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF66BB6A),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.recycling, color: Colors.white, size: 15),
                        SizedBox(width: 5),
                        Text(
                          'Material PET',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),

              // Penjelasan Singkat Material
              const Text(
                'Terbuat dari material PET (Polyethylene Terephthalate) yang umum dipakai pada botol minuman.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: Colors.black54,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 12),

              // 3. Banner Status Daur Ulang
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF50),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.recycling,
                      color: Colors.white,
                      size: 28,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bisa didaur ulang',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Dapat diolah kembali menjadi produk bermanfaat atau disetor ke bank sampah.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 4. Header Checkbox + Progress
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Yang perlu dilakukan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF137516),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$_completedCount/${_actionSteps.length} selesai',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF137516),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Daftar Checkbox Interaktif
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(_actionSteps.length, (index) {
                    final isChecked = _checkedSteps[index];
                    return Material(
                      color: isChecked
                          ? const Color(0xFFF4FBF4)
                          : const Color(0xFFFAFAFA),
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          setState(() {
                            _checkedSteps[index] = !isChecked;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isChecked
                                  ? const Color(0xFF81C784)
                                  : Colors.grey.shade200,
                            ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 24,
                                height: 24,
                                child: Checkbox(
                                  value: isChecked,
                                  activeColor: const Color(0xFF137516),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  onChanged: (val) {
                                    setState(() {
                                      _checkedSteps[index] = val ?? false;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _actionSteps[index],
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isChecked
                                        ? Colors.black45
                                        : Colors.black87,
                                    decoration: isChecked
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 12),

              // 5. Tombol Aksi Utama
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF137516),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _isSubmittingSort ? null : _handleDoneSorting,
                  child: _isSubmittingSort
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Sudah dilakukan',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}