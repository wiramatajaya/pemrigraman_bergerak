import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tokoku/models/product.dart';

class ProductStorage {
  static const String _productsKey = 'products_data';

  Future<List<Product>> loadProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? productsJson = prefs.getString(_productsKey);

    if (productsJson != null) {
      final List<dynamic> decodedList = jsonDecode(productsJson);
      return decodedList.map((item) => Product.fromJson(item)).toList();
    }

    // Data awal jika belum ada data tersimpan
    final initialProducts = [
      Product(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: 'Laptop Gaming',
        price: 15000000,
        description: 'Laptop spesifikasi tinggi untuk gaming dan kerja.',
        imageUrl:
            'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=500',
      ),
    ];

    await saveProducts(initialProducts);
    return initialProducts;
  }

  Future<void> saveProducts(List<Product> products) async {
    final prefs = await SharedPreferences.getInstance();
    final mapList = products.map((p) => p.toJson()).toList();
    await prefs.setString(_productsKey, jsonEncode(mapList));
  }
}