import 'package:flutter/material.dart';
import 'presentation/main_screen.dart';
import 'presentation/auth/splash_screen.dart';
import 'presentation/auth/auth_controller.dart';

// Variabel global untuk mengatur tema
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

void main() {
  runApp(const FootFlareApp());
}

class FootFlareApp extends StatelessWidget {
  const FootFlareApp({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = AuthController();

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, _) {
        return MaterialApp(
          title: 'FootFlare',
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,

          // --- PENGATURAN MODE SIANG ---
          theme: ThemeData(
            fontFamily: 'Jost',
            scaffoldBackgroundColor: Colors.white,
            colorScheme: const ColorScheme.light(
              primary: Colors.black,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              elevation: 0,
              iconTheme: IconThemeData(color: Colors.black),
              titleTextStyle: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Jost',
              ),
            ),
            drawerTheme: const DrawerThemeData(backgroundColor: Colors.white),
          ),

          // --- PENGATURAN MODE MALAM ---
          darkTheme: ThemeData(
            fontFamily: 'Jost',
            scaffoldBackgroundColor: const Color(0xFF1B1D27),
            colorScheme: const ColorScheme.dark(
              primary: Colors.white,
              surface: Color(0xFF1B1D27),
              onSurface: Colors.white,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1B1D27),
              elevation: 0,
              iconTheme: IconThemeData(color: Colors.white),
              titleTextStyle: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Jost',
              ),
            ),
            drawerTheme: const DrawerThemeData(
              backgroundColor: Color(0xFF1B1D27),
            ),
          ),

          // MENGGUNAKAN FUTUREBUILDER UNTUK DETEKSI AUTO-LOGIN VIA TOKEN
          home: FutureBuilder<String?>(
            future: authController.getToken(),
            builder: (context, snapshot) {
              // Jika proses loading membaca storage belum selesai, tampilkan Splash
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SplashScreen();
              }

              // Jika token ditemukan dan tidak null, bypass langsung ke MainScreen
              if (snapshot.hasData &&
                  snapshot.data != null &&
                  snapshot.data!.isNotEmpty) {
                return const MainScreen();
              }

              // Jika tidak ada token (belum login), arahkan ke SplashScreen / LoginScreen awal
              return const SplashScreen();
            },
          ),
        );
      },
    );
  }
}
