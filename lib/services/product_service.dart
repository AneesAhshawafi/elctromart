import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Service that handles Firestore products seeding.
/// All query operations are done directly in the widgets via snapshots().
class ProductService {
  // Simple console logger
  void debugLog(String message) {
    assert(() {
      // ignore: avoid_print
      print('[ProductService] $message');
      return true;
    }());
  }

  /// Seeds the database with high-quality electronic products if the collection is empty.
  Future<void> seedDatabaseIfEmpty() async {
    try {
      final firestore = FirebaseFirestore.instance;
      final productsCollection = firestore.collection('products');

      // Check if products already exist
      final snapshot = await productsCollection.limit(1).get();
      if (snapshot.docs.isNotEmpty) {
        debugLog('Products collection already has data. Skipping seeder.');
        return;
      }

      debugLog('Products collection is empty. Seeding premium products...');

      final List<Map<String, dynamic>> initialProducts = [
        {
          'name': 'iPhone 15 Pro Max',
          'category': 'smartphones',
          'description': 'Experience the power of titanium, the next-generation A17 Pro chip, and a versatile Pro camera system.',
          'price': 1199.00,
          'oldPrice': 1299.00,
          'imageUrl': 'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=500&auto=format&fit=crop',
          'discountPercent': 8,
          'timeLeft': '2d',
        },
        {
          'name': 'Samsung Galaxy S24 Ultra',
          'category': 'smartphones',
          'description': 'Galaxy AI is here. Welcome to the era of mobile AI. With S24 Ultra in your hands, you can unleash whole new levels of creativity.',
          'price': 1299.00,
          'oldPrice': 1399.00,
          'imageUrl': 'https://images.unsplash.com/photo-1610945265064-0e34e5519bbf?w=500&auto=format&fit=crop',
          'discountPercent': 7,
          'timeLeft': '3d',
        },
        {
          'name': 'Google Pixel 8 Pro',
          'category': 'smartphones',
          'description': 'The all-pro phone engineered by Google. It has the best of Google AI, the most advanced Pixel Camera ever, and a stunning design.',
          'price': 999.00,
          'oldPrice': 1099.00,
          'imageUrl': 'https://images.unsplash.com/photo-1598327105666-5b89351aff97?w=500&auto=format&fit=crop',
          'discountPercent': 9,
          'timeLeft': '1d',
        },
        {
          'name': 'OnePlus 12',
          'category': 'smartphones',
          'description': 'Redefined flagship specifications. Boasting Snapdragon 8 Gen 3, 4th Gen Hasselblad Camera System for Mobile, and ultra-fast 100W SUPERVOOC charging.',
          'price': 799.00,
          'oldPrice': 899.00,
          'imageUrl': 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=500&auto=format&fit=crop',
          'discountPercent': 11,
          'timeLeft': '4d',
        },
        {
          'name': 'MacBook Pro M3 Pro',
          'category': 'laptops',
          'description': 'The most advanced chips ever built for a personal computer. M3 Pro brings raw speed, incredible battery life, and a gorgeous Liquid Retina XDR display.',
          'price': 1999.00,
          'oldPrice': 2199.00,
          'imageUrl': 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=500&auto=format&fit=crop',
          'discountPercent': 9,
          'timeLeft': '5d',
        },
        {
          'name': 'Dell XPS 15 Touch',
          'category': 'laptops',
          'description': 'The perfect balance of power and portability. Features a stunning 15.6-inch OLED InfinityEdge display, 13th Gen Intel Core i9, and NVIDIA GeForce RTX graphics.',
          'price': 1799.00,
          'oldPrice': 1999.00,
          'imageUrl': 'https://images.unsplash.com/photo-1593642632823-8f785ba67e45?w=500&auto=format&fit=crop',
          'discountPercent': 10,
          'timeLeft': '2d',
        },
        {
          'name': 'ASUS ROG Zephyrus G14',
          'category': 'laptops',
          'description': 'Dynamic and ready to travel. The groundbreaking ROG Zephyrus G14 is the world\'s most powerful 14-inch Windows 11 gaming laptop.',
          'price': 1599.00,
          'oldPrice': 1699.00,
          'imageUrl': 'https://images.unsplash.com/photo-1603302576837-37561b2e2302?w=500&auto=format&fit=crop',
          'discountPercent': 6,
          'timeLeft': '6d',
        },
        {
          'name': 'HP Spectre x360 2-in-1',
          'category': 'laptops',
          'description': 'Crafted to turn heads. This convertible laptop features a 360-degree hinge, premium audio, and powerful processing to fit all your creative needs.',
          'price': 1399.00,
          'oldPrice': 1499.00,
          'imageUrl': 'https://images.unsplash.com/photo-1541807084-5c52b6b3adef?w=500&auto=format&fit=crop',
          'discountPercent': 7,
          'timeLeft': '12h',
        },
        {
          'name': 'AirPods Pro 2nd Gen',
          'category': 'mobile-accessories',
          'description': 'Featuring up to 2x more Active Noise Cancellation, Adaptive Audio, and Personalized Spatial Audio for a truly magical listening experience.',
          'price': 249.00,
          'oldPrice': 299.00,
          'imageUrl': 'https://images.unsplash.com/photo-1588449668365-d15e397f6787?w=500&auto=format&fit=crop',
          'discountPercent': 17,
          'timeLeft': '1d',
        },
        {
          'name': 'Sony WH-1000XM5 ANC',
          'category': 'mobile-accessories',
          'description': 'Industry-leading noise cancellation. Exceptional sound quality. Superior call quality. Sleek, comfortable design for up to 30 hours of battery life.',
          'price': 349.00,
          'oldPrice': 399.00,
          'imageUrl': 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500&auto=format&fit=crop',
          'discountPercent': 13,
          'timeLeft': '2d',
        },
        {
          'name': 'Anker 737 Power Bank (24K)',
          'category': 'mobile-accessories',
          'description': 'Ultra-high capacity power bank with 140W fast charging. Features a smart digital display to check real-time battery status and charging speeds.',
          'price': 129.00,
          'oldPrice': 149.00,
          'imageUrl': 'https://images.unsplash.com/photo-1609592424109-dd6e8640026e?w=500&auto=format&fit=crop',
          'discountPercent': 13,
          'timeLeft': '3d',
        },
        {
          'name': 'Samsung Galaxy Watch 6',
          'category': 'mobile-accessories',
          'description': 'Your personalized health coach. Advanced sleep coaching, heart rate monitoring, body composition analysis, and a larger, brighter display.',
          'price': 299.00,
          'oldPrice': 349.00,
          'imageUrl': 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=500&auto=format&fit=crop',
          'discountPercent': 14,
          'timeLeft': '4d',
        }
      ];

      for (var product in initialProducts) {
        await productsCollection.add(product);
      }

      debugLog('Database successfully seeded with ${initialProducts.length} items!');
    } catch (e) {
      debugLog('Error seeding database: $e');
    }
  }
}
