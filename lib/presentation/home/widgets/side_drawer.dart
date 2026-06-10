import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:footflare/main.dart';
import 'package:footflare/presentation/auth/splash_screen.dart';
import 'package:footflare/presentation/main_screen.dart';
import 'package:footflare/presentation/auth/auth_controller.dart'; // Jalur impor disesuaikan ke AuthController Anda

class SideDrawer extends StatelessWidget {
  const SideDrawer({super.key});

  // Fungsi penanganan logout yang sudah aman, bersih, dan menggunakan AuthController
  void _handleLogout(BuildContext context) async {
    // 1. Tampilkan dialog loading terlebih dahulu
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
    );

    try {
      AuthController authController = AuthController();
      
      // Menghapus token autentikasi dan data user dari penyimpanan SharedPreferences lokal
      await authController.removeToken(); 
    } catch (e) {
      debugPrint("Gagal membersihkan token sesi lokal: $e");
    } finally {
      // 2. Tutup dialog loading secara aman menggunakan rootNavigator
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      // 3. NAVIGASI UTAMA: Hapus semua riwayat halaman terdahulu, lalu lempar ke SplashScreen
      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const SplashScreen()),
          (route) => false, // Parameter false memastikan user tidak bisa menekan tombol 'Back' kembali ke Beranda
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
      child: Theme(
        data: Theme.of(context).copyWith(canvasColor: Colors.transparent),
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.72,
          child: Drawer(
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1B1D27) : Colors.white,
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(20),
                ),
              ),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () => _navigateToPage(context, 4),
                      child: _buildProfileHeader(context, isDark),
                    ),
                    Divider(
                      color: isDark ? Colors.white10 : Colors.grey.shade200,
                      thickness: 1,
                      height: 1,
                    ),
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          const SizedBox(height: 10),
                          _buildMenuItem(context, Icons.home_outlined, 'Home', 0),
                          _buildMenuItem(context, Icons.shopping_bag_outlined, 'Products', 0),
                          _buildMenuItem(context, Icons.grid_view_outlined, 'Components', 0),
                          _buildMenuItem(context, Icons.diamond_outlined, 'Pages', 0),
                          _buildMenuItem(context, Icons.star_border_outlined, 'Featured', 0),
                          _buildMenuItem(context, Icons.favorite_border, 'Wishlist', 1),
                          _buildMenuItem(context, Icons.receipt_long_outlined, 'Orders', 0),
                          _buildMenuItem(context, Icons.chat_bubble_outline, 'Chat List', 0),
                          _buildMenuItem(context, Icons.shopping_cart_outlined, 'My Cart', 2),
                          _buildMenuItem(context, Icons.person_outline, 'Profile', 4),
                          _buildMenuItem(context, Icons.logout, 'Logout', -1),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        'FootFlare Shoe Store\nApp Version 1.0',
                        style: TextStyle(
                          color: isDark ? Colors.grey.shade500 : Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToPage(BuildContext context, int index) {
    // JIKA MENU ADALAH LOGOUT (-1)
    if (index == -1) {
      _handleLogout(context); // Langsung jalankan fungsi penanganan logout tanpa pop context awal
      return;
    }

    // JIKA NAVIGASI BIASA
    Navigator.pop(context); // Tutup drawer terlebih dahulu
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => MainScreen(initialIndex: index)),
      (route) => false,
    );
  }

  // Menggunakan FutureBuilder agar data profil selalu dinamis memuat cache lokal SharedPreferences terbaru
  Widget _buildProfileHeader(BuildContext context, bool isDark) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: AuthController().getUserLocal(),
      builder: (context, snapshot) {
        String displayName = "Loading...";
        String displayEmail = "Please wait...";
        String? avatarUrl;

        if (snapshot.hasData && snapshot.data != null) {
          displayName = snapshot.data!['name'] ?? 'User';
          displayEmail = snapshot.data!['email'] ?? 'No Email';
          avatarUrl = snapshot.data!['avatar'];
        }

        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: Colors.grey.shade300,
                backgroundImage: avatarUrl != null && avatarUrl.isNotEmpty
                    ? NetworkImage(avatarUrl)
                    : const AssetImage('assets/images/profil.png') as ImageProvider,
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            displayName,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ValueListenableBuilder<ThemeMode>(
                          valueListenable: themeNotifier,
                          builder: (context, currentMode, child) {
                            return GestureDetector(
                              onTap: () => themeNotifier.value = isDark
                                  ? ThemeMode.light
                                  : ThemeMode.dark,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF2A2D3A)
                                      : const Color(0xFFE4EDE7),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.wb_sunny_outlined,
                                      size: 18,
                                      color: isDark ? Colors.grey : Colors.black,
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.nightlight_round,
                                      size: 18,
                                      color: isDark ? Colors.white : Colors.grey,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      displayEmail,
                      style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    IconData icon,
    String title,
    int targetIndex,
  ) {
    return ListTile(
      leading: Icon(
        icon,
        color: Theme.of(context).colorScheme.onSurface,
        size: 24,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
      onTap: () => _navigateToPage(context, targetIndex),
      dense: true,
      visualDensity: const VisualDensity(vertical: -2),
    );
  }
}