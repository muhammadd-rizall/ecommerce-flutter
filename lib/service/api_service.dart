import 'dart:convert';
import 'package:ecomerce_flutter/model/model_product.dart';
import 'package:ecomerce_flutter/model/model_review.dart';
import 'package:ecomerce_flutter/model/model_user.dart';
import 'package:http/http.dart' as http;

class ProductService {
  static const String baseUrl = 'http://10.0.2.2:3000/products';

  Future<List<ModulProduct>> getProducts() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      return modulProductFromJson(response.body);
    } else {
      throw Exception('Gagal mengambil data produk. Status: ${response.statusCode}');
    }
  }

  Future<ModulProduct> getProductDetail(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));

    if (response.statusCode == 200) {
      return ModulProduct.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Gagal mengambil detail produk');
    }
  }

  /// Add to cart melalui product service
  Future<Map<String, dynamic>> addToCart(int productId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/$productId/add-to-cart'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal menambahkan ke cart. Status: ${response.statusCode}');
    }
  }
}

//////////////////////////////////////////////////////////
//                    CART SERVICE                      //
//////////////////////////////////////////////////////////

class CartService {
  static const String cartBaseUrl = 'http://10.0.2.2:8000/carts';
  static const String checkoutUrl = 'http://10.0.2.2:8000/checkout';

  /// GET semua item cart
  Future<Map<String, dynamic>> getCarts() async {
    final response = await http.get(Uri.parse(cartBaseUrl));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Gagal mengambil data cart. Status: ${response.statusCode}");
    }
  }

  /// GET detail cart berdasarkan ID
  Future<Map<String, dynamic>> getCartDetail(int id) async {
    final response = await http.get(Uri.parse('$cartBaseUrl/$id'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Gagal mengambil detail cart. Status: ${response.statusCode}");
    }
  }

  /// DELETE cart by ID
  Future<Map<String, dynamic>> deleteCart(int id) async {
    final response = await http.delete(Uri.parse('$cartBaseUrl/$id'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 204) {
      return {'message': 'Item berhasil dihapus'};
    } else {
      throw Exception("Gagal menghapus item dari cart. Status: ${response.statusCode}");
    }
  }

  /// Checkout
  Future<Map<String, dynamic>> checkout() async {
    final response = await http.post(Uri.parse(checkoutUrl));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Checkout gagal. Status: ${response.statusCode}');
    }
  }
}


////////////////////////////////////////////////////////////
//                  REVIEW SERVICE                      //
////////////////////////////////////////////////////////////
class ReviewService {
  static const String baseUrl = "http://10.0.2.2:5002/reviews";

  /// GET ALL REVIEWS
  Future<List<ModelReview>> getAllReviews() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      return modelReviewFromJson(response.body);
    } else {
      throw Exception("Gagal mengambil data review");
    }
  }

  /// GET REVIEW BY ID
  Future<ModelReview> getReviewById(int id) async {
    final response = await http.get(Uri.parse("$baseUrl/$id"));

    if (response.statusCode == 200) {
      return ModelReview.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Review tidak ditemukan");
    }
  }

  /// GET REVIEW BY PRODUCT ID
  Future<List<ModelReview>> getReviewByProductId(int productId) async {
    final response = await http.get(Uri.parse("$baseUrl/product/$productId"));

    if (response.statusCode == 200) {
      return modelReviewFromJson(response.body);
    } else {
      throw Exception("Gagal mengambil review berdasarkan product");
    }
  }

  /// CREATE REVIEW
  Future<bool> createReview(ModelReview review) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(review.toJson()),
    );

    return response.statusCode == 201;
  }
}


//////////////////////////////////////////////////////////////
//                  USER SERVICE                      //
//////////////////////////////////////////////////////////////
class UserService {
  // Ganti dengan base URL server kamu
  static const String baseUrl = 'http://10.0.2.2:4000/users';

  /// GET semua user
  Future<List<ModelUser>> getUsers() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final body = json.decode(response.body);

      // Jika API Anda return: { status: true, data: [] }
      final list = body is Map && body['data'] != null ? body['data'] : body;

      return List<ModelUser>.from(list.map((x) => ModelUser.fromJson(x)));
    } else {
      throw Exception("Gagal mengambil data: ${response.statusCode}");
    }
  }

  /// GET user by ID
  Future<ModelUser> getUserById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));

    if (response.statusCode == 200) {
      return ModelUser.fromJson(json.decode(response.body));
    } else {
      throw Exception("User tidak ditemukan");
    }
  }

  /// POST tambah user baru
  Future<bool> createUser(ModelUser user) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: json.encode(user.toJson()),
    );

    return response.statusCode == 201 || response.statusCode == 200;
  }

  /// PUT update user
  Future<bool> updateUser(ModelUser user) async {
    final response = await http.put(
      Uri.parse('$baseUrl/${user.id}'),
      headers: {"Content-Type": "application/json"},
      body: json.encode(user.toJson()),
    );

    return response.statusCode == 200;
  }

  /// DELETE user
  Future<bool> deleteUser(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));

    return response.statusCode == 200 || response.statusCode == 204;
  }
}