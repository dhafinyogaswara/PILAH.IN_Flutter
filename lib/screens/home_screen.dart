import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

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

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      _buildHomeContent(),
      const SearchScreen(),
      const QuizScreen(),
      const HistoryScreen(),
      const ProfileScreen(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF137516),
        unselectedItemColor: const Color(0xFF137516),
        showUnselectedLabels: true,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home, size: 28),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/icon_search.png',
              height: 26,
              width: 26,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.search, size: 28),
            ),
            label: 'Cari',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/icon_kuis.png',
              height: 26,
              width: 26,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.assignment_outlined, size: 28),
            ),
            label: 'Kuis',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.access_time_filled, size: 28),
            label: 'History',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person, size: 28),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Mau pilah apa hari ini ?',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedIndex = 4;
                    });
                  },
                  child: const CircleAvatar(
                    radius: 22,
                    backgroundColor: Color(0xFF137516),
                    child: Icon(Icons.person, color: Colors.white, size: 26),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 2. Search Bar Ringkas
            GestureDetector(
              onTap: () {
                setState(() {
                  _selectedIndex = 1;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF4CAF50), width: 1.5),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search, color: Color(0xFF4CAF50), size: 22),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Cari barang...',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ),
                    Icon(Icons.crop_free, color: Color(0xFF4CAF50), size: 22),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 3. Banner Scanner Kamera Live
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CameraScreen()),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF50),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Color(0xFF137516),
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kenali dengan kamera',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Temukan cara mengelola barang ddengan mudah',
                            style: TextStyle(fontSize: 11, color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 4. Grid Kategori Sampah
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF66BB6A),
                borderRadius: BorderRadius.circular(24),
              ),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.95,
                children: [
                  _buildCategoryCard(
                    context,
                    title: 'Plastik',
                    iconPath: 'assets/images/asetpage_plastik.png',
                    description: 'Sampah berbahan plastik dengan jenis material dan tingkat daur ulang yang berbeda',
                    definitionText: 'Sampah plastik adalah limbah yang berasal dari bahan sintetis berbasis minyak bumi.',
                    managementSteps: ['Bersihkan dan keringkan.', 'Pisahkan sesuai jenis.', 'Setorkan ke bank sampah.'],
                    examples: ['Botol Plastik', 'Gelas Plastik', 'Kantong Plastik'],
                  ),
                  _buildCategoryCard(
                    context,
                    title: 'Kertas',
                    iconPath: 'assets/images/asetpage_kertas.png',
                    description: 'Sampah kertas merupakan limbah berbahan dasar serat selulosa',
                    definitionText: 'Sampah kertas adalah barang bekas berbahan kertas atau karton.',
                    managementSteps: ['Pastikan kering.', 'Lipat dengan rapi.', 'Setor ke fasilitas daur ulang.'],
                    examples: ['Koran', 'Kardus', 'Kertas HVS'],
                  ),
                  _buildCategoryCard(
                    context,
                    title: 'Organik',
                    iconPath: 'assets/images/asetpage_organik.png',
                    description: 'Sampah organik dapat terurai secara alami',
                    definitionText: 'Sampah dari sisa makhluk hidup yang dapat dijadikan kompos.',
                    managementSteps: ['Pisahkan dari sampah anorganik.', 'Olah menjadi kompos.'],
                    examples: ['Sisa Makanan', 'Daun Kering', 'Kulit Buah'],
                  ),
                  _buildCategoryCard(
                    context,
                    title: 'Kimia',
                    iconPath: 'assets/images/asetpage_kimia.png',
                    description: 'Sampah kimia mengandung zat beracun',
                    definitionText: 'Sisa bahan kimia berbahaya bagi lingkungan.',
                    managementSteps: ['Jangan dicampur.', 'Simpan dalam wadah tertutup.'],
                    examples: ['Cat', 'Pestisida', 'Pembersih'],
                  ),
                  _buildCategoryCard(
                    context,
                    title: 'Kaca',
                    iconPath: 'assets/images/asetpage_kaca.png',
                    description: 'Sampah kaca dapat didaur ulang berulang kali',
                    definitionText: 'Barang berbahan kaca bekas pakai.',
                    managementSteps: ['Hati-hati pecah.', 'Bungkus jika ada pecahan.'],
                    examples: ['Botol Kaca', 'Cermin', 'Bohlam'],
                  ),
                  _buildCategoryCard(
                    context,
                    title: 'Khusus',
                    iconPath: 'assets/images/icon_sampahberbahaya.png',
                    description: 'Limbah B3 memerlukan penanganan khusus',
                    definitionText: 'Sampah elektronik dan B3.',
                    managementSteps: ['Bawa ke drop box B3.'],
                    examples: ['Baterai', 'Aki', 'Lampu TL'],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 5. Widget Peta Mini (Visual Peta Langsung)
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MapScreen()),
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SizedBox(
                  height: 220,
                  width: double.infinity,
                  child: Stack(
                    children: [
                      FlutterMap(
                        options: const MapOptions(
                          initialCenter: LatLng(-6.9380, 107.7400), // Cileunyi / Gerbang Tol Cileunyi
                          initialZoom: 13.5,
                          interactionOptions: InteractionOptions(flags: InteractiveFlag.none),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.example.flutter_application_1',
                          ),
                          const MarkerLayer(
                            markers: [
                              Marker(
                                point: LatLng(-6.9380, 107.7400),
                                width: 40,
                                height: 40,
                                child: Icon(
                                  Icons.location_on,
                                  color: Colors.redAccent,
                                  size: 36,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF137516),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            children: [
                              Text(
                                'Buka Peta Full',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(Icons.arrow_forward_ios, color: Colors.white, size: 10),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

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
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              iconPath,
              height: 40,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.recycling, size: 34, color: Color(0xFF137516)),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF137516),
              ),
            ),
          ],
        ),
      ),
    );
  }
}