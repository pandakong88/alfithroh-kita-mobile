import 'package:flutter/material.dart';
import 'package:mobile_alfitroh_kita/modules/wali/screens/wali_list_screen.dart';
import '../../../core/services/auth_storage.dart';
import '../../auth/screens/login_screen.dart';
import '../../santri/screens/santri_list_screen.dart';

class DashboardScreen extends StatelessWidget {
  final String role;

  const DashboardScreen({super.key, required this.role});

  // Widget untuk Card Menu Modern
  Widget _buildMenuCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    Widget page,
  ) {
    return InkWell(
      onTap: () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // List menu berdasarkan role
    List<Widget> menuItems = [];

    if (role.contains("admin_pondok")) {
      menuItems = [
        _buildMenuCard(
          context,
          "Manajemen Santri",
          Icons.people_rounded,
          Colors.blue,
          const SantriListScreen(),
        ),
        _buildMenuCard(
          context,
          "Manajemen Wali",
          Icons.family_restroom_rounded,
          Colors.orange,
          // const Scaffold(body: Center(child: Text("Wali Page"))),
          const WaliListScreen(),
        ),
        _buildMenuCard(
          context,
          "Handbook",
          Icons.menu_book_rounded,
          Colors.green,
          const Scaffold(body: Center(child: Text("Handbook Page"))),
        ),
      ];
    } else if (role == "super_admin") {
      menuItems = [
        _buildMenuCard(
          context,
          "Semua Pondok",
          Icons.apartment_rounded,
          Colors.indigo,
          const Scaffold(body: Center(child: Text("Pondok Page"))),
        ),
        _buildMenuCard(
          context,
          "Manajemen User",
          Icons.admin_panel_settings_rounded,
          Colors.redAccent,
          const Scaffold(body: Center(child: Text("User Page"))),
        ),
      ];
    }

    return Scaffold(
      backgroundColor: const Color(
        0xFFF8F9FA,
      ), // Background abu-abu sangat muda
      body: CustomScrollView(
        slivers: [
          // AppBar Modern yang menyatu dengan header
          SliverAppBar(
            expandedHeight: 120.0,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: const Text(
                "Dashboard",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                onPressed: () async {
                  await AuthStorage.clearToken();
                  if (context.mounted) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => LoginScreen()),
                      (route) => false,
                    );
                  }
                },
              ),
            ],
          ),

          // Bagian Header Sapaan
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Halo, Selamat Datang!",
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                  const Text(
                    "Apa yang ingin Anda kerjakan hari ini?",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),

          // Menu Grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // 2 kolom
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.1, // Membuat card agak kotak
              ),
              delegate: SliverChildListDelegate(menuItems),
            ),
          ),

          // Jika role tidak ditemukan
          if (menuItems.isEmpty)
            const SliverFillRemaining(
              child: Center(child: Text("Akses Terbatas")),
            ),
        ],
      ),
    );
  }
}
