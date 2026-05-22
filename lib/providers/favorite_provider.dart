import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

/// ── Exercise 3: Personal Favorites with Firebase ──────────────────────────
///
/// Persists the user's favorite products to Cloud Firestore.
/// Each user has their own favorites subcollection: `users/{userId}/favorites`
class FavoriteProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<Product> _favorites = [];
  StreamSubscription? _subscription;
  String? _userId;

  // ── Public getters ──────────────────────────────────────────────────────────

  List<Product> get favorites => List.unmodifiable(_favorites);
  int get favoriteCount => _favorites.length;

  bool isFavorite(Product product) =>
      _favorites.any((item) => item.id == product.id);

  // ── Auth integration ────────────────────────────────────────────────────────
  
  /// Called when the Auth State changes.
  /// If the user logs in, we listen to their Firestore favorites.
  /// If they log out, we clear the list and cancel the subscription.
  void updateUserId(String? userId) {
    if (_userId == userId) return;
    
    _userId = userId;
    _subscription?.cancel();
    
    if (userId == null) {
      _favorites = [];
      notifyListeners();
    } else {
      // Start listening to Firestore real-time updates
      _subscription = _firestore
          .collection('users')
          .doc(userId)
          .collection('favorites')
          .snapshots()
          .listen((snapshot) {
        _favorites = snapshot.docs.map((doc) => Product.fromDoc(doc)).toList();
        notifyListeners();
      }, onError: (e) {
        debugPrint('[FavoriteProvider] Error loading favorites stream: $e');
      });
    }
  }

  // ── Toggle favorite ────────────────────────────────────────────────────────

  /// Adds or removes [product] from favorites in Firestore.
  Future<void> toggleFavorite(Product product) async {
    if (_userId == null) {
      debugPrint('[FavoriteProvider] Cannot toggle favorite: No user logged in.');
      return;
    }

    final docRef = _firestore
        .collection('users')
        .doc(_userId)
        .collection('favorites')
        .doc(product.id);

    try {
      if (isFavorite(product)) {
        await docRef.delete();
      } else {
        // We save the entire product object to favorites, 
        // or just the necessary fields by calling toMap().
        await docRef.set(product.toMap());
      }
    } catch (e) {
      debugPrint('[FavoriteProvider] Error toggling favorite: $e');
    }
  }

  /// Removes the product with [productId] from favorites in Firestore.
  Future<void> removeFromFavorites(String productId) async {
    if (_userId == null) return;
    
    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('favorites')
          .doc(productId)
          .delete();
    } catch (e) {
      debugPrint('[FavoriteProvider] Error removing favorite: $e');
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}