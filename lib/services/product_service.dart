import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

/// Handles all product-related data fetching from Cloud Firestore.
///
/// Exercise 2 – Reads from Firestore using snapshots() (real-time updates).
class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── Public API ──────────────────────────────────────────────────────────────

  /// Returns a stream of products filtered by the given [categoryKey].
  /// Real-time updates via Firestore snapshots().
  Stream<List<Product>> getProductsStream(String categoryKey) {
    Query query = _firestore.collection('products');

    if (categoryKey != 'All') {
      // Map the UI category key to the actual category string in the dummy API data
      String actualCategory = '';
      if (categoryKey == 'Smartphones') {
        actualCategory = 'smartphones';
      } else if (categoryKey == 'Laptops') {
        actualCategory = 'laptops';
      } else if (categoryKey == 'Accessories') {
        actualCategory = 'mobile-accessories';
      }

      if (actualCategory.isNotEmpty) {
        query = query.where('category', isEqualTo: actualCategory);
      }
    }

    return query.snapshots().map((snapshot) {
      final products = snapshot.docs.map((doc) => Product.fromDoc(doc)).toList();
      
      // Shuffle if it's 'All' to match the previous dynamic UI experience
      // Note: In a production app, random sorting is better done differently, 
      // but this keeps the home screen looking varied for Exercise 1 & 2.
      if (categoryKey == 'All') {
        products.shuffle();
      }
      
      return products;
    });
  }

  // ── One-time Data Migration (Exercise 2) ────────────────────────────────────

  /// Seeds the products collection from the dummy JSON API if it is empty.
  Future<void> seedProductsToFirestore() async {
    try {
      final productsRef = _firestore.collection('products');
      final snapshot = await productsRef.limit(1).get();

      if (snapshot.docs.isNotEmpty) {
        debugLog('Firestore already seeded with products.');
        return;
      }

      debugLog('Firestore products collection is empty. Seeding from DummyJSON...');
      
      final List<String> urls = [
        'https://dummyjson.com/products/category/smartphones',
        'https://dummyjson.com/products/category/laptops',
        'https://dummyjson.com/products/category/mobile-accessories',
      ];

      for (String url in urls) {
        final res = await http.get(Uri.parse(url));
        if (res.statusCode == 200) {
          final body = jsonDecode(res.body) as Map<String, dynamic>;
          final rawList = body['products'] as List<dynamic>;

          for (var item in rawList) {
            final product = Product.fromJson(item as Map<String, dynamic>);
            // Use the product ID as the document ID
            await productsRef.doc(product.id).set(product.toMap());
          }
        } else {
          debugLog('Failed to fetch from $url: ${res.statusCode}');
        }
      }
      
      debugLog('Seeding complete.');
    } catch (e) {
      debugLog('Error during seeding: $e');
    }
  }

  // ── Private helpers ─────────────────────────────────────────────────────────

  void debugLog(String message) {
    assert(() {
      // ignore: avoid_print
      print('[ProductService] $message');
      return true;
    }());
  }
}
