// ignore_for_file: avoid_print

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/product_model.dart';

/// ── Exercise 3: Personal Favorites with Firebase ─────────────────────────────
///
/// Persists the user's favorite products to Firestore under `users/{userId}/favorites`.
/// Real-time updates are synchronized via Firestore snapshots().
class FavoriteProvider extends ChangeNotifier {
  final List<Product> _favorites = [];
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<QuerySnapshot>? _favoritesSubscription;

  // ── Public getters ──────────────────────────────────────────────────────────

  List<Product> get favorites => List.unmodifiable(_favorites);
  int get favoriteCount => _favorites.length;

  bool isFavorite(Product product) =>
      _favorites.any((item) => item.id == product.id);

  // ── Constructor: Setup Auth listener ───────────────────────────────────────

  FavoriteProvider() {
    // When the app starts and whenever auth state changes, automatically load/sync favorites
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user != null && user.emailVerified) {
        _listenToFavorites(user.uid);
      } else {
        _cancelFavoritesSubscription();
        _favorites.clear();
        notifyListeners();
      }
    });
  }

  // ── App startup: load from Firebase ────────────────────────────────────────

  /// Backward compatibility with main.dart startup wait logic.
  /// Firestore real-time sync is handled reactively by the auth listener above.
  Future<void> loadFavorites() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.emailVerified) {
      // Fetch once immediately to ensure the first frame is seeded if possible
      try {
        final snap = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('favorites')
            .get();
        
        _favorites.clear();
        for (var doc in snap.docs) {
          _favorites.add(Product.fromFavJson(doc.data()));
        }
        notifyListeners();
        print('[FavoriteProvider] Pre-loaded ${snap.docs.length} favorites at startup.');
      } catch (e) {
        print('[FavoriteProvider] Error pre-loading favorites: $e');
      }
    }
  }

  // ── Real-time snapshots syncing ────────────────────────────────────────────

  void _listenToFavorites(String userId) {
    _cancelFavoritesSubscription();

    _favoritesSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .snapshots()
        .listen(
      (snapshot) {
        _favorites.clear();
        for (var doc in snapshot.docs) {
          _favorites.add(Product.fromFavJson(doc.data()));
        }
        print('[FavoriteProvider] Real-time sync: ${_favorites.length} favorites loaded.');
        notifyListeners();
      },
      onError: (error) {
        print('[FavoriteProvider] Real-time sync error: $error');
      },
    );
  }

  void _cancelFavoritesSubscription() {
    _favoritesSubscription?.cancel();
    _favoritesSubscription = null;
  }

  // ── Toggle favorite ────────────────────────────────────────────────────────

  /// Adds or removes [product] from Firestore, utilizing set(), update(), and delete().
  Future<void> toggleFavorite(Product product) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      print('[FavoriteProvider] Warning: Toggle favorite called while not logged in.');
      return;
    }

    final favDocRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(product.id);

    final userDocRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid);

    try {
      if (isFavorite(product)) {
        // Remove from favorites collection
        await favDocRef.delete();

        // Update user metadata using update()
        await userDocRef.update({
          'lastUpdated': FieldValue.serverTimestamp(),
          'favoritesCount': FieldValue.increment(-1),
        });
        print('[FavoriteProvider] Removed product ${product.id} from Firestore.');
      } else {
        // Add to favorites collection using set() with minimal favorites JSON format
        await favDocRef.set(product.toFavJson());

        // Ensure user document exists using set(merge: true)
        await userDocRef.set({
          'userId': user.uid,
          'email': user.email,
        }, SetOptions(merge: true));

        // Update user metadata using update()
        await userDocRef.update({
          'lastUpdated': FieldValue.serverTimestamp(),
          'favoritesCount': FieldValue.increment(1),
        });
        print('[FavoriteProvider] Saved product ${product.id} to Firestore.');
      }
    } catch (e) {
      print('[FavoriteProvider] Error toggling favorite in Firestore: $e');
    }
  }

  /// Removes the product with [productId] from Firestore favorites.
  Future<void> removeFromFavorites(String productId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final favDocRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(productId);

    final userDocRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid);

    try {
      await favDocRef.delete();
      await userDocRef.update({
        'lastUpdated': FieldValue.serverTimestamp(),
        'favoritesCount': FieldValue.increment(-1),
      });
      print('[FavoriteProvider] Removed product $productId from Firestore via remove.');
    } catch (e) {
      print('[FavoriteProvider] Error removing favorite from Firestore: $e');
    }
  }

  // ── Clean up ───────────────────────────────────────────────────────────────

  @override
  void dispose() {
    _authSubscription?.cancel();
    _cancelFavoritesSubscription();
    super.dispose();
  }
}