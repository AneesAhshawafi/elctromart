import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../models/product_model.dart';

// ── Exercise 1: API endpoint constants ────────────────────────────────────────

const String _baseUrl = 'https://dummyjson.com/products';

/// The three strictly-electronics category endpoints fetched in parallel
/// when the user selects "All". This avoids the base /products endpoint
/// which returns unrelated categories (beauty, groceries, etc.).
const List<String> _electronicsUrls = [
  '$_baseUrl/category/smartphones',
  '$_baseUrl/category/laptops',
  '$_baseUrl/category/mobile-accessories',
];

/// Internal sentinel value stored in [productEndpoints] for the "All" key.
/// [fetchProducts] detects this value and branches to [_fetchAllElectronics].
const String _allSentinel = '__all__';

/// Named endpoint map used by the Home and Category screens.
///
/// Key   = human-readable category label shown in the UI.
/// Value = URL to query, or [_allSentinel] for the parallel-fetch path.
const Map<String, String> productEndpoints = {
  'All':         _allSentinel,                           // → parallel fetch
  'Smartphones': '$_baseUrl/category/smartphones',
  'Laptops':     '$_baseUrl/category/laptops',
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

  /// Fetches products from [url] (or all electronics in parallel if [url]
  /// equals [_allSentinel]).
  ///
  /// On success  → saves to cache; returns [ProductFetchResult.isOffline]=false.
  /// On failure  → reads the matching cache file; isOffline=true.
  Future<ProductFetchResult> fetchProducts(String url) async {
    // ── Branch: "All" uses parallel fetch instead of a single URL ────────────
    if (url == _allSentinel) {
      return _fetchAllElectronics();
    }

    // ── Single-category fetch ─────────────────────────────────────────────────
    final cacheKey = _urlToCacheKey(url);

    try {
      // ── Exercise 1: HTTP GET with timeout ────────────────────────────────
      final response = await http.get(Uri.parse(url)).timeout(_timeout);

      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}', uri: Uri.parse(url));
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final rawList = body['products'] as List<dynamic>;
      final products = rawList
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList();

      // ── Exercise 3: Save to cache on success ─────────────────────────────
      await _saveToCache(cacheKey, products);

      return ProductFetchResult(products: products, isOffline: false);
    } on SocketException catch (e) {
      debugLog('SocketException: $e – falling back to cache ($cacheKey)');
      return _loadFromCache(cacheKey);
    } on TimeoutException catch (e) {
      debugLog('TimeoutException: $e – falling back to cache ($cacheKey)');
      return _loadFromCache(cacheKey);
    } on HttpException catch (e) {
      debugLog('HttpException: $e – falling back to cache ($cacheKey)');
      return _loadFromCache(cacheKey);
    } catch (e) {
      debugLog('Unknown error: $e – falling back to cache ($cacheKey)');
      return _loadFromCache(cacheKey);
    }
  }

  // ── Parallel "All Electronics" fetch ──────────────────────────────────────

  /// Fires GET requests for all 3 electronics categories **simultaneously**
  /// using [Future.wait], then merges and shuffles the results.
  ///
  /// If any / all requests fail, falls back to `cached_all.json`.
  Future<ProductFetchResult> _fetchAllElectronics() async {
    const cacheKey = 'cached_all.json';

    try {
      debugLog('Parallel fetch: firing ${_electronicsUrls.length} requests...');

      // ── Future.wait fires all 3 HTTP calls at the same time ───────────────
      final responses = await Future.wait(
        _electronicsUrls.map(
          (url) => http.get(Uri.parse(url)).timeout(_timeout),
        ),
      );

      // ── Validate & parse each response ───────────────────────────────────
      final merged = <Product>[];

      for (int i = 0; i < responses.length; i++) {
        final res = responses[i];
        if (res.statusCode != 200) {
          debugLog('Warning: ${_electronicsUrls[i]} returned ${res.statusCode}');
          continue; // skip this category, still use the others
        }

        final body = jsonDecode(res.body) as Map<String, dynamic>;
        final rawList = body['products'] as List<dynamic>;
        merged.addAll(
          rawList.map((e) => Product.fromJson(e as Map<String, dynamic>)),
        );
      }

      if (merged.isEmpty) {
        // All 3 responses were non-200 – fall back to cache.
        debugLog('All parallel responses failed – falling back to cache.');
        return _loadFromCache(cacheKey);
      }

      // ── Shuffle so the Home Screen looks mixed & dynamic ─────────────────
      merged.shuffle();

      debugLog(
          'Parallel fetch complete: ${merged.length} products merged & shuffled.');

      // ── Exercise 3: Save merged list to cache ────────────────────────────
      await _saveToCache(cacheKey, merged);

      return ProductFetchResult(products: merged, isOffline: false);
    } on SocketException catch (e) {
      debugLog('SocketException (parallel): $e – falling back to cache.');
      return _loadFromCache(cacheKey);
    } on TimeoutException catch (e) {
      debugLog('TimeoutException (parallel): $e – falling back to cache.');
      return _loadFromCache(cacheKey);
    } catch (e) {
      debugLog('Error in parallel fetch: $e – falling back to cache.');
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
