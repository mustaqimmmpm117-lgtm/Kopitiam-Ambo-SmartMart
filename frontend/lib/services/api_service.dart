import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );

  Future<dynamic> login({
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode != 200) {
      throw Exception(body['error'] ?? 'Log masuk gagal');
    }
    return body;
  }

  Future<dynamic> registerCustomer({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'full_name': fullName,
        'email': email,
        'password': password,
      }),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode != 201) {
      throw Exception(body['error'] ?? 'Pendaftaran gagal');
    }
    return body;
  }

  Future<List<dynamic>> fetchProducts({
    String search = '',
    String category = 'All',
  }) async {
    final queryParams = <String, String>{};
    if (search.isNotEmpty) queryParams['search'] = search;
    if (category != 'All') queryParams['category'] = category;

    final uri = Uri.parse('$baseUrl/api/products').replace(
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Gagal memuatkan menu (${res.statusCode})');
    }
    return jsonDecode(res.body) as List<dynamic>;
  }

  Future<dynamic> addProduct({
    required String name,
    required String category,
    required double price,
    required int stock,
    String imageUrl = '',
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/products'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'category': category,
        'price': price,
        'stock': stock,
        'image_url': imageUrl,
      }),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode != 201) {
      throw Exception(body['error'] ?? 'Gagal menambah menu');
    }
    return body;
  }

  Future<void> updateProduct({
    required int productId,
    double? price,
    int? stock,
    bool? isAvailable,
    String? imageUrl,
  }) async {
    final payload = <String, dynamic>{};
    if (price != null) payload['price'] = price;
    if (stock != null) payload['stock'] = stock;
    if (isAvailable != null) payload['is_available'] = isAvailable;
    if (imageUrl != null) payload['image_url'] = imageUrl;

    final res = await http.patch(
      Uri.parse('$baseUrl/api/products/$productId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (res.statusCode != 200) {
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      throw Exception(body['error'] ?? 'Gagal mengemaskini produk');
    }
  }

  Future<dynamic> placeOrder({
    required String customerName,
    required String pickupTime,
    required List<dynamic> items,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/orders'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'customer_name': customerName,
        'pickup_time': pickupTime,
        'items': items,
      }),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode != 201) {
      throw Exception(body['error'] ?? 'Tempahan gagal');
    }
    return body;
  }

  Future<List<dynamic>> fetchOrders() async {
    final res = await http.get(Uri.parse('$baseUrl/api/orders'));
    if (res.statusCode != 200) {
      throw Exception('Gagal memuatkan pesanan');
    }
    return jsonDecode(res.body) as List<dynamic>;
  }

  Future<void> updateOrderStatus(int orderId, String status) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/api/orders/$orderId/status'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': status}),
    );
    if (res.statusCode != 200) {
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      throw Exception(body['error'] ?? 'Gagal mengemaskini status');
    }
  }
}
