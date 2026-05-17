// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../models/product_model.dart';

/// ── Exercise 2: Local Persistence (Favorites) ─────────────────────────────
///
/// Persists the user's favorite products to a JSON file on device storage.
///
/// Storage format (per the exercise requirement – minimal fields only):
/// ```json
/// [
///   {"id": "1", "name": "iPhone", "price": 999.99, "image": "https://..."},
///   ...
/// ]
/// ```
class FavoriteProvider extends ChangeNotifier {
  final List<Product> _favorites = [];

  // ── Public getters ──────────────────────────────────────────────────────────

  List<Product> get favorites => List.unmodifiable(_favorites);
  int get favoriteCount => _favorites.length;

  bool isFavorite(Product product) =>
      _favorites.any((item) => item.id == product.id);

  // ── File helpers ────────────────────────────────────────────────────────────

  /// Returns the [File] reference for the favorites JSON file.
  Future<File> get _favFile async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/favorites.json');
  }

  // ── App startup: load from file ────────────────────────────────────────────

  /// Reads the favorites file and populates [_favorites].
  ///
  /// Called once from [main()] before [runApp] so the first build already
  /// shows the correct heart-icon state (Exercise 2 – App Startup requirement).
  Future<void> loadFavorites() async {
    try {
      final file = await _favFile;

      // ── Exercise 2 error handling: file missing on first launch ───────────
      if (!await file.exists()) {
        print('[FavoriteProvider] favorites.json not found – first launch.');
        return;
      }

      final content = await file.readAsString();
      final List<dynamic> rawList = jsonDecode(content) as List<dynamic>;

      _favorites.clear();
      for (final item in rawList) {
        _favorites.add(
            Product.fromFavJson(item as Map<String, dynamic>));
      }

      print('[FavoriteProvider] Loaded ${_favorites.length} favorites.');
      notifyListeners();
    } on FileSystemException catch (e) {
      // ── Exercise 2 error handling: graceful FileSystemException ───────────
      print('[FavoriteProvider] FileSystemException loading favorites: $e');
    } catch (e) {
      print('[FavoriteProvider] Error loading favorites: $e');
    }
  }

  // ── Toggle favorite ────────────────────────────────────────────────────────

  /// Adds or removes [product] from favorites, then persists to disk.
  void toggleFavorite(Product product) {
    if (isFavorite(product)) {
      _favorites.removeWhere((item) => item.id == product.id);
    } else {
      _favorites.add(product);
    }
    notifyListeners();
    _saveFavorites(); // fire-and-forget
  }

  /// Removes the product with [productId] from favorites, then persists.
  void removeFromFavorites(String productId) {
    _favorites.removeWhere((item) => item.id == productId);
    notifyListeners();
    _saveFavorites(); // fire-and-forget
  }

  // ── Persist to file ────────────────────────────────────────────────────────

  /// Writes only {id, name, price, image} for each favorite to disk.
  ///
  /// Exercise 2 requirement: "Do not save the entire API response."
  Future<void> _saveFavorites() async {
    try {
      final file = await _favFile;

      // Serialize only the 4 required minimal fields.
      final data = _favorites.map((p) => p.toFavJson()).toList();
      await file.writeAsString(jsonEncode(data));

      print('[FavoriteProvider] Saved ${_favorites.length} favorites to disk.');
    } on FileSystemException catch (e) {
      print('[FavoriteProvider] FileSystemException saving favorites: $e');
    } catch (e) {
      print('[FavoriteProvider] Error saving favorites: $e');
    }
  }
}