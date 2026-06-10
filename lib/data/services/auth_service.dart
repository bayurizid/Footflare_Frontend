import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }


  Future<bool> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('auth_token');

      // PERBAIKAN UTAMA: Jika token kosong/null di lokal, langsung anggap sukses logout lokal
      if (token == null || token.isEmpty) {
        print('Token tidak ditemukan di lokal, langsung membersihkan data...');
        await prefs.clear(); // Bersihkan seluruh session lokal
        return true;
      }

      print('Token ditemukan, mencoba menghapus token di server Laravel...');
      final response = await http
          .post(
            Uri.parse('$baseUrl/logout'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(
            const Duration(seconds: 5),
          ); // Batasi waktu tunggu maksimal 5 detik agar tidak stuck selamanya

      // Baik server merespon sukses (200) atau token di server sudah hangus (401/404),
      // Kita harus tetap mengizinkan user keluar dari aplikasi lokal
      await prefs.remove('auth_token');
      return true;
    } catch (e) {
      print('Error Logout (Tetap mengeluarkan user): $e');
      // Jika terjadi kesalahan koneksi/timeout, paksa logout lokal agar tidak stuck di UI
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      return true;
    }
  }
}
