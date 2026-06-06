import 'dart:convert';
import 'package:http/http.dart' as http;

class ProductService {
  // Alamat URL API Laravel kamu (sesuaikan IP/Localhost jika dites di HP fisik)
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  Future<List<dynamic>> fetchProducts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/products'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          return responseData['data']; // Mengembalikan array [] list produk dari DB
        }
      }
      throw Exception('Gagal memuat data produk dari server');
    } catch (e) {
      throw Exception('Kesalahan Koneksi: $e');
    }
  }
}
