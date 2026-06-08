import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CartService {
static const String baseUrl = "http://localhost:8000/api";

// =========================
// ADD TO CART
// =========================
Future<Map<String, dynamic>> addToCart({
required int productId,
required String size,
required int quantity,
}) async {
try {
final prefs = await SharedPreferences.getInstance();
final token = prefs.getString('auth_token');

  final response = await http.post(
    Uri.parse('$baseUrl/cart/add'),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: jsonEncode({
      'product_id': productId,
      'size': size,
      'quantity': quantity,
    }),
  );

  final data = jsonDecode(response.body);

  if (response.statusCode == 200) {
    return {
      'success': true,
      'data': data,
    };
  }

  return {
    'success': false,
    'message': data['message'] ?? 'Gagal menambah ke keranjang',
  };
} catch (e) {
  return {
    'success': false,
    'message': e.toString(),
  };
}

}

// =========================
// GET CART
// =========================
Future<List<dynamic>> getCart() async {
try {
final prefs = await SharedPreferences.getInstance();
final token = prefs.getString('auth_token');


  final response = await http.get(
    Uri.parse('$baseUrl/cart'),
    headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    },
  );

  final data = jsonDecode(response.body);

  if (response.statusCode == 200) {
    return data['data'];
  }

  throw Exception(
    data['message'] ?? 'Gagal mengambil data keranjang',
  );
} catch (e) {
  throw Exception('Error Cart: $e');
}


}

// =========================
// DELETE CART ITEM
// =========================
Future<bool> deleteCartItem(int cartId) async {
try {
final prefs = await SharedPreferences.getInstance();
final token = prefs.getString('auth_token');


  final response = await http.delete(
    Uri.parse('$baseUrl/cart/remove/$cartId'),
    headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    },
  );

  return response.statusCode == 200;
} catch (e) {
  return false;
}

}

Future<bool> updateQuantity({
  required int cartId,
  required int quantity,
}) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    final response = await http.put(
      Uri.parse('$baseUrl/cart/update/$cartId'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'quantity': quantity,
      }),
    );

    return response.statusCode == 200;
  } catch (e) {
    return false;
  }
}

}
