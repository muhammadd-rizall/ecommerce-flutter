import 'dart:convert';

import 'package:ecomerce_flutter/model/model_cart.dart';
import 'package:ecomerce_flutter/model/model_product.dart';
import 'package:ecomerce_flutter/model/model_review.dart';
import 'package:ecomerce_flutter/model/model_user.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';


class ProductService {
  static const String baseUrl = 'http://10.0.2.2:3000/products';

  /// =========================
  /// GET LIST PRODUCT
  /// =========================
  Future<List<ModulProduct>> getProducts() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = jsonDecode(response.body);
      final List list = jsonData['data'];

      return list.map((e) => ModulProduct.fromJson(e)).toList();
    } else {
      throw Exception('Gagal mengambil data produk');
    }
  }

  /// =========================
  /// GET DETAIL PRODUCT
  /// =========================
  Future<ModulProduct> getProductDetail(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);

      // ✅ Ambil object di dalam "data"
      return ModulProduct.fromJson(jsonResponse['data']);
    } else {
      throw Exception('Gagal mengambil detail produk');
    }
  }

  /// =========================
  /// CREATE PRODUCT
  /// =========================
  Future<void> createProduct(ModulProduct product) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(product.toJson()),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Gagal menambahkan produk');
    }
  }

  /// =========================
  /// UPDATE PRODUCT
  /// =========================
  Future<void> updateProduct(int id, ModulProduct product) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(product.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal mengupdate produk');
    }
  }

  /// =========================
  /// DELETE PRODUCT
  /// =========================
  Future<void> deleteProduct(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));

    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus produk');
    }
  }

  /// =========================
  /// ADD TO CART (OPTIONAL)
  /// =========================
  Future<Map<String, dynamic>> addToCart(int productId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/$productId/add-to-cart'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal menambahkan ke cart');
    }
  }
}

//////////////////////////////////////////////////////////
//                    CART SERVICE                      //
//////////////////////////////////////////////////////////

class CartService {
  // URL base sesuai Docker + Android Emulator
  static const String baseUrl = "http://10.0.2.2:5000";

  /// GET all cart items for a user
  Future<ModelCart> getCart(int userId) async {
    final url = Uri.parse('$baseUrl/carts/$userId');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return ModelCart.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 404) {
      throw Exception('Cart tidak ditemukan');
    } else {
      throw Exception(
          'Gagal mengambil cart: ${response.statusCode} ${response.body}');
    }
  }

  /// ADD item to cart
  Future<ModelCart> addToCart(int userId, ModelCartItem item) async {
    final url = Uri.parse('$baseUrl/carts/$userId');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()), // pastikan field: id, name, price, quantity
    );

    if (response.statusCode == 200) {
      return ModelCart.fromJson(jsonDecode(response.body));
    } else {
      throw Exception(
          'Gagal menambah item ke cart: ${response.statusCode} ${response.body}');
    }
  }

  /// DELETE item from cart
  Future<ModelCart> deleteCartItem(int userId, int itemId) async {
    final url = Uri.parse('$baseUrl/carts/$userId/$itemId');
    final response = await http.delete(url);

    if (response.statusCode == 200) {
      final jsonBody = jsonDecode(response.body);
      return ModelCart.fromJson(jsonBody['cart']);
    } else if (response.statusCode == 404) {
      final jsonBody = jsonDecode(response.body);
      throw Exception(jsonBody['message'] ?? 'Item tidak ditemukan');
    } else {
      throw Exception(
          'Gagal menghapus item: ${response.statusCode} ${response.body}');
    }
  }
}

////////////////////////////////////////////////////////////
//                  REVIEW SERVICE                      //
////////////////////////////////////////////////////////////
class ReviewService {
  // Hanya root URL FastAPI
  static const String baseUrl = "http://10.0.2.2:5002";

  // GET semua review
  Future<List<ModelReview>> getAllReviews() async {
    final response = await http.get(Uri.parse('$baseUrl/reviews')); // /reviews
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      List reviews = data['data'] ?? [];
      return reviews.map((e) => ModelReview.fromJson(e)).toList();
    } else {
      throw Exception(
        "Gagal mengambil data review: ${response.statusCode} - ${response.body}",
      );
    }
  }

  // GET review berdasarkan productId
  Future<List<ModelReview>> getReviewsByProduct(int productId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/reviews/$productId'),
    ); // /reviews/{productId}
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      List reviews = data['data'] ?? [];
      return reviews.map((e) => ModelReview.fromJson(e)).toList();
    } else {
      throw Exception(
        "Gagal mengambil review untuk product $productId: ${response.statusCode} - ${response.body}",
      );
    }
  }

  // POST review
  Future<ModelReview> createReview({
    required int productId,
    required String review,
    required int rating,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/review'), // /review sesuai FastAPI
      headers: {"Content-Type": "application/x-www-form-urlencoded"},
      body: {
        "product_id": productId.toString(),
        "review": review,
        "rating": rating.toString(),
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return ModelReview.fromJson(data['data']);
    } else {
      throw Exception(
        "Gagal membuat review: ${response.statusCode} - ${response.body}",
      );
    }
  }
}

//////////////////////////////////////////////////////////////
//                  USER SERVICE                      //
//////////////////////////////////////////////////////////////
class UserService {
  static const String baseUrl = "http://10.0.2.2:4000";

  /// GET ALL USERS
  Future<List<ModelUser>> getAllUsers() async {
    final response = await http.get(Uri.parse('$baseUrl/users'));

    if (response.statusCode == 200) {
      return ModelUser.listFromJson(response.body);
    } else {
      throw Exception('Gagal mengambil data users: ${response.statusCode}');
    }
  }

  /// GET USER BY ID
  Future<ModelUser> getUserById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/users/$id'));

    if (response.statusCode == 200) {
      return ModelUser.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 404) {
      throw Exception('User tidak ditemukan');
    } else {
      throw Exception('Gagal mengambil data user: ${response.statusCode}');
    }
  }

  /// CREATE USER
 Future<ModelUser> createUser(ModelUser user, {required String password}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(user.toJson(password: password)),
    );

    if (response.statusCode == 201) {
      return ModelUser.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 409) {
      throw Exception('Email sudah terdaftar');
    } else {
      throw Exception('Gagal membuat user: ${response.statusCode}');
    }
  }

  /// DELETE USER
  Future<void> deleteUser(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/users/$id'));

    if (response.statusCode == 200) {
      return;
    } else if (response.statusCode == 404) {
      throw Exception('User tidak ditemukan');
    } else {
      throw Exception('Gagal menghapus user: ${response.statusCode}');
    }
  }
}

class AuthService {
  static const String baseUrl = "http://10.0.2.2:4000";

  /// REGISTER
  Future<ModelUser> register({
    required String name,
    required String email,
    required String password,
    String role = "customer",
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'role': role,
      }),
    );

    if (response.statusCode == 201) {
      return ModelUser.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 409) {
      throw Exception('Email sudah terdaftar');
    } else {
      throw Exception('Gagal register: ${response.statusCode}');
    }
  }

  /// LOGIN
  Future<ModelUser> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', data['token']); // simpan token

      // return user info
      return ModelUser.fromJson(data['user']);
    } else if (response.statusCode == 401) {
      throw Exception('Email atau password salah');
    } else {
      throw Exception('Gagal login: ${response.statusCode}');
    }
  }

  /// LOGOUT
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  /// CEK TOKEN LOGIN
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') != null;
  }
}
