import 'dart:convert';
import 'package:http/http.dart' as http;

class ProductService {
  // Alamat URL API Laravel kamu (sesuaikan IP/Localhost jika dites di HP fisik)
  static const String baseUrl = 'http://127.0.0.1:8000/api';

Future<List<dynamic>> fetchProducts({
  int? brandId,
  int? categoryId,
}) async {
  try {
    final uri = Uri.parse('$baseUrl/products').replace(
      queryParameters: {
        if (brandId != null) 'brand_id': brandId.toString(),
        if (categoryId != null) 'category_id': categoryId.toString(),
      },
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData =
          json.decode(response.body);

      if (responseData['success'] == true) {
        return responseData['data'];
      }
    }

    throw Exception('Gagal memuat data produk');
  } catch (e) {
    throw Exception('Kesalahan koneksi: $e');
  }
}
}
