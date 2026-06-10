import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthController {
  // Untuk Flutter Web
  static const String baseUrl = "http://localhost:8000/api";

  // ======================================================
  // LOGIN
  // ======================================================

  Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Simpan token
        if (data['token'] != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', data['token']);
        }

        // Simpan data user lokal
        if (data['user'] != null) {
          await saveUserLocal(data['user']);
        }

        return {
          'success': true,
          'message': data['message'] ?? 'Login berhasil',
          'token': data['token'],
          'user': data['user'],
        };
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Email atau password salah',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal terhubung ke server backend: $e',
      };
    }
  }

  // ======================================================
  // REGISTER
  // ======================================================

  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        return {
          'success': true,
          'message': data['message'] ?? 'Registrasi berhasil',
        };
      }

      return {
        'success': false,
        'message':
            data['message'] ??
            'Registrasi gagal, periksa data kembali',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal terhubung ke server backend: $e',
      };
    }
  }

  // ======================================================
  // TOKEN
  // ======================================================

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('auth_token');
    await prefs.remove('user_data');
  }

  // ======================================================
  // LOCAL USER STORAGE
  // ======================================================

  Future<void> saveUserLocal(
    Map<String, dynamic> userData,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      String jsonString = jsonEncode(userData);

      await prefs.setString(
        'user_data',
        jsonString,
      );
    } catch (e) {
      print("Error saveUserLocal: $e");
    }
  }

  Future<Map<String, dynamic>?> getUserLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      String? userString =
          prefs.getString('user_data');

      if (userString != null &&
          userString.isNotEmpty) {
        return jsonDecode(userString)
            as Map<String, dynamic>;
      }
    } catch (e) {
      print("Error getUserLocal: $e");
    }

    return null;
  }

  // ======================================================
  // GET PROFILE
  // ======================================================

  Future<Map<String, dynamic>> getProfile() async {
    try {
      String? token = await getToken();

      if (token == null) {
        return {
          'success': false,
          'message':
              'Token tidak ditemukan. Silakan login kembali.',
        };
      }

      final response = await http.get(
        Uri.parse('$baseUrl/user'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'user': data,
        };
      }

      return {
        'success': false,
        'message':
            data['message'] ??
            'Gagal mengambil data profil',
      };
    } catch (e) {
      return {
        'success': false,
        'message':
            'Gagal terhubung ke server backend: $e',
      };
    }
  }

  // ======================================================
  // UPDATE PROFILE
  // ======================================================

  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    String? phone,
    String? location,
    dynamic pickedFile,
  }) async {
    try {
      String? token = await getToken();

      if (token == null) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan',
        };
      }

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/user/update'),
      );

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      request.fields['name'] = name;
      request.fields['email'] = email;
      request.fields['phone'] = phone ?? '';
      request.fields['location'] = location ?? '';

      if (pickedFile != null) {
        var bytes =
            await pickedFile.readAsBytes();

        var multipartFile =
            http.MultipartFile.fromBytes(
              'avatar',
              bytes,
              filename: pickedFile.name,
            );

        request.files.add(multipartFile);
      }

      var streamedResponse =
          await request.send();

      var response =
          await http.Response.fromStream(
            streamedResponse,
          );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (data['user'] != null) {
          await saveUserLocal(data['user']);
        }

        return {
          'success': true,
          'message':
              data['message'] ??
              'Profil berhasil diperbarui',
          'user': data['user'],
        };
      }

      return {
        'success': false,
        'message':
            data['message'] ??
            'Gagal memperbarui profil',
      };
    } catch (e) {
      return {
        'success': false,
        'message':
            'Gagal terhubung ke server backend: $e',
      };
    }
  }
}