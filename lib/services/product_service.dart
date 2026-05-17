import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../models/product_model.dart';

// ── Exercise 1: API endpoint constants ────────────────────────────────────────
//
// Categories map directly to the four DummyJSON endpoints required.

const String _baseUrl = 'https://dummyjson.com/products';

/// Named endpoint map used by the Home and Category screens.
///
/// Key  = human-readable category label shown in the UI.
/// Value = full URL to query.
const Map<String, String> productEndpoints = {
  'All': '$_baseUrl?limit=20',
  'Smartphones': '$_baseUrl/category/smartphones',
  'Laptops': '$_baseUrl/category/laptops',
  'Accessories': '$_baseUrl/category/mobile-accessories',
};

// ── Result wrapper ─────────────────────────────────────────────────────────────

/// Encapsulates the result of a product fetch so callers can react to
/// offline mode without throwing exceptions up the widget tree.
class ProductFetchResult {
  final List<Product> products;

  /// True when the data was loaded from local cache (no internet).
  final bool isOffline;

  const ProductFetchResult({required this.products, this.isOffline = false});
}

// ── Service ────────────────────────────────────────────────────────────────────

/// Handles all product-related network requests and local caching.
///
/// Exercise 1 – Fetches products from DummyJSON API.
/// Exercise 3 – Caches successful responses; falls back to cache on failure.
class ProductService {
  // Duration after which an HTTP request is considered timed out.
  static const _timeout = Duration(seconds: 10);

  // ── Public API ──────────────────────────────────────────────────────────────

  /// Fetches products from [url].
  ///
  /// On success  → saves to cache and returns [ProductFetchResult.isOffline]=false.
  /// On failure  → reads the matching cache file; [ProductFetchResult.isOffline]=true.
  Future<ProductFetchResult> fetchProducts(String url) async {
    // Derive a safe filename from the URL so each endpoint has its own cache.
    final cacheKey = _urlToCacheKey(url);

    try {
      // ── Exercise 1: HTTP GET with timeout ────────────────────────────────
      final response = await http.get(Uri.parse(url)).timeout(_timeout);

      if (response.statusCode != 200) {
        // Treat non-200 as a failure → fall back to cache.
        throw HttpException('HTTP ${response.statusCode}', uri: Uri.parse(url));
      }

      final Map<String, dynamic> body =
          jsonDecode(response.body) as Map<String, dynamic>;

      // DummyJSON wraps the list in a "products" key.
      final rawList = body['products'] as List<dynamic>;
      final products = rawList
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList();

      // ── Exercise 3: Save to cache on success ─────────────────────────────
      await _saveToCache(cacheKey, products);

      return ProductFetchResult(products: products, isOffline: false);
    } on SocketException catch (e) {
      // No internet connection.
      debugLog('SocketException: $e – falling back to cache ($cacheKey)');
      return _loadFromCache(cacheKey);
    } on TimeoutException catch (e) {
      // Request timed out.
      debugLog('TimeoutException: $e – falling back to cache ($cacheKey)');
      return _loadFromCache(cacheKey);
    } on HttpException catch (e) {
      // Non-200 HTTP status.
      debugLog('HttpException: $e – falling back to cache ($cacheKey)');
      return _loadFromCache(cacheKey);
    } catch (e) {
      // Any other unexpected error.
      debugLog('Unknown error: $e – falling back to cache ($cacheKey)');
      return _loadFromCache(cacheKey);
    }
  }

  // ── Private helpers ─────────────────────────────────────────────────────────

  /// Converts a URL into a valid filename for the cache, e.g.:
  ///   https://dummyjson.com/products/category/smartphones  →  cached_smartphones.json
  String _urlToCacheKey(String url) {
    // Use the last path segment (or 'all' for the root endpoint).
    final uri = Uri.parse(url);
    final segments = uri.pathSegments;
    final last = segments.isNotEmpty ? segments.last : 'all';
    // 'products' with no further path = the 'all' endpoint.
    final name = last == 'products' ? 'all' : last;
    return 'cached_$name.json';
  }

  /// Returns the app's documents directory [File] for [filename].
  Future<File> _cacheFile(String filename) async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$filename');
  }

  /// ── Exercise 3: Save products list to local JSON file ─────────────────────
  Future<void> _saveToCache(String cacheKey, List<Product> products) async {
    try {
      final file = await _cacheFile(cacheKey);
      final json = jsonEncode(products.map((p) => p.toCacheJson()).toList());
      await file.writeAsString(json);
      debugLog('Cache saved → $cacheKey (${products.length} items)');
    } catch (e) {
      // Cache write failure is non-fatal; log and continue.
      debugLog('Cache write failed: $e');
    }
  }

  /// ── Exercise 3: Load products from cache file ─────────────────────────────
  Future<ProductFetchResult> _loadFromCache(String cacheKey) async {
    try {
      final file = await _cacheFile(cacheKey);

      if (!await file.exists()) {
        debugLog('No cache found for $cacheKey – returning empty list');
        return const ProductFetchResult(products: [], isOffline: true);
      }

      final content = await file.readAsString();
      final List<dynamic> rawList = jsonDecode(content) as List<dynamic>;
      final products = rawList
          .map((e) => Product.fromCacheJson(e as Map<String, dynamic>))
          .toList();

      debugLog('Loaded ${products.length} products from cache ($cacheKey)');
      return ProductFetchResult(products: products, isOffline: true);
    } on FileSystemException catch (e) {
      // ── Exercise 2 & 3: Handle missing file gracefully ────────────────────
      debugLog('FileSystemException reading cache $cacheKey: $e');
      return const ProductFetchResult(products: [], isOffline: true);
    } catch (e) {
      debugLog('Error reading cache $cacheKey: $e');
      return const ProductFetchResult(products: [], isOffline: true);
    }
  }

  /// Simple console logger (replaces [print] so it can be conditionally
  /// stripped in release builds).
  void debugLog(String message) {
    assert(() {
      // ignore: avoid_print
      print('[ProductService] $message');
      return true;
    }());
  }
}
