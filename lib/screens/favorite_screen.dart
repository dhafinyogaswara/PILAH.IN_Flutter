import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'login_screen.dart';
import 'scan_result_screen.dart';

class FavoriteWasteItem {
  final String id;
  final String title;
  final String material;
  final String category;
  final String imagePath;
  final bool isRecyclable;

  const FavoriteWasteItem({
    required this.id,
    required this.title,
    required this.material,
    required this.category,
    required this.imagePath,
    this.isRecyclable = true,
  });
}

/// Store lokal & sinkronisasi dengan backend PHP + MySQL.
class FavoriteStore {
  static final ValueNotifier<List<FavoriteWasteItem>> items =
      ValueNotifier<List<FavoriteWasteItem>>([]);

  static bool isFavorite(String title) {
    final target = title.trim().toLowerCase();
    return items.value.any(
      (item) =>
          item.title.trim().toLowerCase() == target ||
          item.id.trim().toLowerCase() == target,
    );
  }

  static void setItems(List<FavoriteWasteItem> newItems) {
    items.value = List<FavoriteWasteItem>.from(newItems);
  }

  static void removeByTitle(String title) {
    final target = title.trim().toLowerCase();
    items.value = items.value
        .where((element) => element.title.trim().toLowerCase() != target)
        .toList();
  }

  static void removeById(String id) {
    items.value = items.value.where((element) => element.id != id).toList();
  }
}

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  final Set<String> _removingTitles = <String>{};

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  String _resolveAssetImage(String rawImage) {
    final trimmed = rawImage.trim();
    if (trimmed.isEmpty) {
      return 'assets/images/iconhasilpencarian_botolplastik.png';
    }
    if (trimmed.startsWith('assets/')) {
      return trimmed;
    }
    if (trimmed.startsWith('asset/')) {
      return 'assets/images/${trimmed.replaceFirst('asset/', '')}';
    }
    return 'assets/images/$trimmed';
  }

  String _inferCategory(String material, String statusTitle) {
    final combined = '${material.toLowerCase()} ${statusTitle.toLowerCase()}';
    if (combined.contains('plastik') || combined.contains('pet')) {
      return 'Plastik';
    }
    if (combined.contains('kertas') || combined.contains('selulosa') || combined.contains('kardus')) {
      return 'Kertas';
    }
    if (combined.contains('kaca')) {
      return 'Kaca';
    }
    if (combined.contains('logam') || combined.contains('kaleng') || combined.contains('aluminium')) {
      return 'Logam';
    }
    if (combined.contains('organik') || combined.contains('kompos')) {
      return 'Organik';
    }
    if (combined.contains('b3') || combined.contains('kimia')) {
      return 'B3 / Kimia';
    }
    return 'Sampah Terpilah';
  }

  bool _inferRecyclable(String statusTitle) {
    final lower = statusTitle.toLowerCase();
    if (lower.contains('tidak bisa') || lower.contains('b3') || lower.contains('bahaya')) {
      return false;
    }
    return true;
  }

  Future<void> _loadFavorites() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final userDataRes = await ApiService().getAllUserData();
      if (!mounted) return;

      if (userDataRes['status'] == 'error') {
        final msg = (userDataRes['message'] ?? '').toString().toLowerCase();
        if (msg.contains('unauthorized') || msg.contains('belum login')) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
            (route) => false,
          );
          return;
        }
        setState(() {
          _errorMessage = userDataRes['message']?.toString() ?? 'Gagal memuat favorit.';
          _isLoading = false;
        });
        return;
      }

      final rawFavs = userDataRes['favorites'] is List
          ? List<dynamic>.from(userDataRes['favorites'] as List)
          : <dynamic>[];

      final favNames = rawFavs
          .map((e) => e.toString().trim())
          .where((name) => name.isNotEmpty)
          .toList();

      // Ambil master data sampah untuk mencocokkan detail item favorit
      final Map<String, Map<String, dynamic>> masterByName = {};
      try {
        final masterRes = await ApiService().getWasteItems();
        if (masterRes['status'] == 'success' && masterRes['data'] is List) {
          for (final entry in (masterRes['data'] as List)) {
            if (entry is Map) {
              final mapEntry = Map<String, dynamic>.from(entry);
              final itemName = (mapEntry['name'] ?? '').toString().trim().toLowerCase();
              if (itemName.isNotEmpty) {
                masterByName[itemName] = mapEntry;
              }
            }
          }
        }
      } catch (_) {
        // Jika master data gagal dimuat, tetap tampilkan nama favorit dari get_all
      }

      final mappedItems = favNames.map((wasteName) {
        final matched = masterByName[wasteName.toLowerCase()];
        if (matched != null) {
          final material = (matched['material'] ?? 'Material Terpilah').toString();
          final statusTitle = (matched['status_title'] ?? '').toString();
          final rawImg = (matched['image_url'] ?? '').toString();
          return FavoriteWasteItem(
            id: (matched['id'] ?? wasteName).toString(),
            title: (matched['name'] ?? wasteName).toString(),
            material: material,
            category: _inferCategory(material, statusTitle),
            imagePath: _resolveAssetImage(rawImg),
            isRecyclable: _inferRecyclable(statusTitle),
          );
        }

        return FavoriteWasteItem(
          id: wasteName,
          title: wasteName,
          material: 'Tersimpan',
          category: 'Koleksi Saya',
          imagePath: 'assets/images/iconhasilpencarian_botolplastik.png',
          isRecyclable: true,
        );
      }).toList();

      FavoriteStore.setItems(mappedItems);
    } on DioException {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal terhubung ke server untuk memuat koleksi favorit.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Terjadi kesalahan saat membaca koleksi favorit.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _removeFavorite(FavoriteWasteItem item) async {
    if (_removingTitles.contains(item.title)) return;

    setState(() => _removingTitles.add(item.title));

    try {
      final res = await ApiService().toggleFavorite(item.title);
      if (!mounted) return;

      if (res['status'] == 'success') {
        FavoriteStore.removeByTitle(item.title);
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${item.title} dihapus dari favorit.'),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              res['message']?.toString() ?? 'Gagal menghapus dari favorit.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on DioException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Koneksi gagal saat menghapus favorit.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _removingTitles.remove(item.title));
      }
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
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF137516)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Koleksi Favorit',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0D5C10),
          ),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF137516)),
              )
            : _errorMessage != null
                ? _buildErrorState()
                : RefreshIndicator(
                    onRefresh: _loadFavorites,
                    color: const Color(0xFF137516),
                    child: ValueListenableBuilder<List<FavoriteWasteItem>>(
                      valueListenable: FavoriteStore.items,
                      builder: (context, favoriteList, _) {
                        if (favoriteList.isEmpty) {
                          return ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(
                                height: MediaQuery.of(context).size.height * 0.72,
                                child: _buildEmptyState(context),
                              ),
                            ],
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F5E9),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.favorite,
                                      color: Color(0xFF137516),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${favoriteList.length} barang tersimpan di koleksimu',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF0D5C10),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(
                              child: ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(20, 2, 20, 20),
                                itemCount: favoriteList.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final item = favoriteList[index];
                                  return _buildFavoriteCard(context, item);
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              size: 46,
              color: Color(0xFFD32F2F),
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage ?? 'Gagal memuat data.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF137516),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _loadFavorites,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoriteCard(BuildContext context, FavoriteWasteItem item) {
    final isRemoving = _removingTitles.contains(item.title);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ScanResultScreen(imagePath: item.imagePath),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFC8E6C9), width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                width: 66,
                height: 66,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF59D),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Image.asset(
                  item.imagePath,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.recycling,
                    size: 34,
                    color: Color(0xFF137516),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0D5C10),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF66BB6A),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            item.material,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          item.category,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Hapus dari Favorit',
                onPressed: isRemoving ? null : () => _removeFavorite(item),
                icon: isRemoving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFE53935),
                        ),
                      )
                    : const Icon(
                        Icons.favorite,
                        color: Color(0xFFE53935),
                        size: 24,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.favorite_border,
                size: 42,
                color: Color(0xFF137516),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum Ada Koleksi Favorit',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0D5C10),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Simpan barang hasil pemindaian atau pencarian agar mudah diakses kembali saat memilah sampah.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: Colors.black54,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF137516),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Kembali ke Profil',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}