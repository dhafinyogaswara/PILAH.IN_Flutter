import 'package:flutter/material.dart';

import 'camera_screen.dart';
import 'quiz_screen.dart';
import 'search_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';
import 'category_detail_screen.dart';
import 'map_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  int _quizSessionKey = 0;

  void _onItemTapped(int index) {
    setState(() {
      if (index == 2) {
        _quizSessionKey++;
      }
      _selectedIndex = index;
    });
  }

  Widget _buildCurrentPage() {
    switch (_selectedIndex) {
      case 0:
        return _buildHomeContent();
      case 1:
        return const SearchScreen();
      case 2:
        return QuizScreen(
          key: ValueKey(_quizSessionKey),
          onExitQuiz: () => _onItemTapped(0),
        );
      case 3:
        return const HistoryScreen();
      case 4:
        return const ProfileScreen();
      default:
        return _buildHomeContent();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _buildCurrentPage(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF0D5C10),
        unselectedItemColor: const Color(0xFF1B5E20),
        showUnselectedLabels: true,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 11.5,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 11.5,
        ),
        items: [
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/icon_homenew.png',
              height: 28,
              width: 28,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.home, size: 28),
            ),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/icon_search.png',
              height: 30,
              width: 30,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.search, size: 28),
            ),
            label: 'Cari',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/icon_kuis.png',
              height: 30,
              width: 30,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.assignment_outlined, size: 28),
            ),
            label: 'Kuis',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/icon_historynew.png',
              height: 28,
              width: 28,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.access_time_filled, size: 28),
            ),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/icon_profilnew.png',
              height: 28,
              width: 28,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.person, size: 28),
            ),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header Pengguna & Avatar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, Dhafin',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Mau pilah apa hari ini?',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => _onItemTapped(4),
                  child: const CircleAvatar(
                    radius: 21,
                    backgroundColor: Color(0xFF137516),
                    child: Icon(Icons.person, color: Colors.white, size: 24),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // 2. Search Bar Ringkas
            GestureDetector(
              onTap: () => _onItemTapped(1),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF2E7D32), width: 1.8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search, color: Color(0xFF137516), size: 22),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Cari barang...',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(Icons.crop_free, color: Color(0xFF137516), size: 22),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            // 3. Banner Scanner Kamera Live
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CameraScreen()),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Color(0xFF137516),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kenali dengan kamera',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Temukan cara mengelola barang dengan mudah',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Judul Bagian Kategori
            const Text(
              'Pilih Kategori Sampah',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 6),

            // 4. Grid Kategori Sampah (2 Kolom x 3 Baris, Fleksibel Mengisi Ruang)
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF50),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildCategoryCard(
                              context,
                              title: 'Plastik',
                              iconPath: 'assets/images/asetpage_plastik.png',
                              description:
                                  'Sampah berbahan plastik dengan jenis material dan tingkat daur ulang yang berbeda',
                              definitionText:
                                  'Sampah plastik adalah limbah yang berasal dari bahan sintetis berbasis minyak bumi.',
                              managementSteps: [
                                'Bersihkan dan keringkan.',
                                'Pisahkan sesuai jenis.',
                                'Setorkan ke bank sampah.',
                              ],
                              examples: [
                                'Botol Plastik',
                                'Gelas Plastik',
                                'Kantong Plastik',
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildCategoryCard(
                              context,
                              title: 'Kertas',
                              iconPath: 'assets/images/asetpage_kertas.png',
                              description:
                                  'Sampah kertas merupakan limbah berbahan dasar serat selulosa',
                              definitionText:
                                  'Sampah kertas adalah barang bekas berbahan kertas atau karton.',
                              managementSteps: [
                                'Pastikan kering.',
                                'Lipat dengan rapi.',
                                'Setor ke fasilitas daur ulang.',
                              ],
                              examples: ['Koran', 'Kardus', 'Kertas HVS'],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildCategoryCard(
                              context,
                              title: 'Organik',
                              iconPath: 'assets/images/asetpage_organik.png',
                              description:
                                  'Sampah organik dapat terurai secara alami',
                              definitionText:
                                  'Sampah dari sisa makhluk hidup yang dapat dijadikan kompos.',
                              managementSteps: [
                                'Pisahkan dari sampah anorganik.',
                                'Olah menjadi kompos.',
                              ],
                              examples: [
                                'Sisa Makanan',
                                'Daun Kering',
                                'Kulit Buah',
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildCategoryCard(
                              context,
                              title: 'Kimia',
                              iconPath: 'assets/images/asetpage_kimia.png',
                              description:
                                  'Sampah kimia mengandung zat beracun',
                              definitionText:
                                  'Sisa bahan kimia berbahaya bagi lingkungan.',
                              managementSteps: [
                                'Jangan dicampur.',
                                'Simpan dalam wadah tertutup.',
                              ],
                              examples: ['Cat', 'Pestisida', 'Pembersih'],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildCategoryCard(
                              context,
                              title: 'Kaca',
                              iconPath: 'assets/images/asetpage_kaca.png',
                              description:
                                  'Sampah kaca dapat didaur ulang berulang kali',
                              definitionText:
                                  'Barang berbahan kaca bekas pakai.',
                              managementSteps: [
                                'Hati-hati pecah.',
                                'Bungkus jika ada pecahan.',
                              ],
                              examples: ['Botol Kaca', 'Cermin', 'Bohlam'],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildCategoryCard(
                              context,
                              title: 'Khusus',
                              iconPath:
                                  'assets/images/icon_sampahberbahaya.png',
                              description:
                                  'Limbah B3 memerlukan penanganan khusus',
                              definitionText:
                                  'Sampah elektronik dan B3.',
                              managementSteps: ['Bawa ke drop box B3.'],
                              examples: ['Baterai', 'Aki', 'Lampu TL'],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            // 5. Widget Tombol Peta
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MapScreen()),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF137516),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.map_outlined, color: Colors.white, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Buka Peta Bank Sampah',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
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

  // Helper Widget Kartu Kategori
  Widget _buildCategoryCard(
    BuildContext context, {
    required String title,
    required String iconPath,
    required String description,
    required String definitionText,
    required List<String> managementSteps,
    required List<String> examples,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CategoryDetailScreen(
              title: 'Sampah $title',
              description: description,
              imagePath: iconPath,
              definitionText: definitionText,
              managementSteps: managementSteps,
              examples: examples,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Image.asset(
                iconPath,
                height: 36,
                width: 36,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.recycling,
                  size: 32,
                  color: Color(0xFF137516),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0D5C10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}