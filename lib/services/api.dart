import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_application_1/models/user.dart';
import 'package:flutter_application_1/models/product.dart';

class ApiService {
  static const String baseUrl = 'https://task.itprojects.web.id';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static Map<String, String> get _baseHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Future<Map<String, String>> _authHeaders() async {
    final token = await _storage.read(key: 'token');
    return {..._baseHeaders, 'Authorization': 'Bearer $token'};
  }

  static Future<void> saveToken(String token) async {
    await _storage.write(key: 'token', value: token);
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: 'token');
  }

  static Future<void> deleteToken() async {
    await _storage.delete(key: 'token');
  }

  static Future<UserModel> login(String nim) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: _baseHeaders,
      body: jsonEncode({'username': nim, 'password': nim}),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      final user = UserModel.fromJson(data);
      await saveToken(user.token);
      return user;
    }
    throw Exception(data['message'] ?? 'Login gagal');
  }

  static Future<List<ProductModel>> getProducts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/products'),
      headers: await _authHeaders(),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      final List products = data['data']['products'];
      return products.map((p) => ProductModel.fromJson(p)).toList();
    }
    throw Exception('Gagal mengambil produk');
  }

  static Future<bool> addProduct(String name, int price, String desc) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/products'),
      headers: await _authHeaders(),
      body: jsonEncode({'name': name, 'price': price, 'description': desc}),
    );
    final data = jsonDecode(response.body);
    return data['success'] == true;
  }

  static Future<bool> deleteProduct(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/products/$id'),
      headers: await _authHeaders(),
    );
    final data = jsonDecode(response.body);
    return data['success'] == true;
  }

  static Future<bool> submitTugas(
    String name,
    int price,
    String desc,
    String githubUrl,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/products/submit'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'name': name,
        'price': price,
        'description': desc,
        'github_url': githubUrl,
      }),
    );
    final data = jsonDecode(response.body);
    return response.statusCode == 201 || data['success'] == true;
  }
}
