import 'package:cloud_firestore/cloud_firestore.dart';

/// Product model – supports both local (asset) and remote (network) images.
///
/// DummyJSON field mapping:
///   title              → name
///   thumbnail          → imageUrl
///   discountPercentage → discountPercent (rounded)
///   category           → category
class Product {
  final String id;
  final String name;
  final String category;
  final String description;
  final double price;
  final double? oldPrice;
  final String imageUrl;
  final int? discountPercent;
  final String? timeLeft;

  /// True when [imageUrl] is a network URL (starts with http/https).
  bool get isNetworkImage =>
      imageUrl.startsWith('http://') || imageUrl.startsWith('https://');

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    this.oldPrice,
    required this.imageUrl,
    this.discountPercent,
    this.timeLeft,
  });

  // ── Exercise 1: DummyJSON deserialization ──────────────────────────────────

  /// Creates a [Product] from a DummyJSON products response map.
  factory Product.fromJson(Map<String, dynamic> json) {
    // DummyJSON returns discountPercentage as a double; round it to an int.
    final rawDiscount = json['discountPercentage'];
    final discount = rawDiscount != null
        ? (rawDiscount as num).round()
        : null;

    return Product(
      id: json['id'].toString(),
      name: json['title'] as String? ?? 'Unknown',
      category: json['category'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      // DummyJSON doesn't expose an oldPrice field; derive it from discount.
      oldPrice: discount != null && discount > 0
          ? _deriveOldPrice((json['price'] as num).toDouble(), discount)
          : null,
      imageUrl: json['thumbnail'] as String? ?? '',
      discountPercent: discount,
    );
  }

  /// Derives what the original price would have been before the discount.
  static double _deriveOldPrice(double currentPrice, int discountPct) {
    if (discountPct <= 0 || discountPct >= 100) return currentPrice;
    return double.parse(
        (currentPrice / (1 - discountPct / 100)).toStringAsFixed(2));
  }

  // ── Exercise 2: Favorites file serialization ───────────────────────────────

  /// Serialises ONLY the 4 required fields for the favorites JSON file.
  /// Requirement: do not save the entire API response.
  Map<String, dynamic> toFavJson() => {
        'id': id,
        'name': name,
        'price': price,
        'image': imageUrl,
      };

  /// Recreates a [Product] from the minimal favorites JSON format.
  factory Product.fromFavJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        name: json['name'] as String,
        category: '',          // not stored in favorites file
        description: '',       // not stored in favorites file
        price: (json['price'] as num).toDouble(),
        imageUrl: json['image'] as String,
      );

  // ── Exercise 3: Full cache serialization ──────────────────────────────────

  /// Serialises all fields for the offline product cache file.
  Map<String, dynamic> toCacheJson() => {
        'id': id,
        'name': name,
        'category': category,
        'description': description,
        'price': price,
        'oldPrice': oldPrice,
        'imageUrl': imageUrl,
        'discountPercent': discountPercent,
        'timeLeft': timeLeft,
      };

  /// Recreates a [Product] from the full cache JSON format.
  factory Product.fromCacheJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        name: json['name'] as String,
        category: json['category'] as String? ?? '',
        description: json['description'] as String? ?? '',
        price: (json['price'] as num).toDouble(),
        oldPrice: json['oldPrice'] != null
            ? (json['oldPrice'] as num).toDouble()
            : null,
        imageUrl: json['imageUrl'] as String? ?? '',
        discountPercent: json['discountPercent'] as int?,
        timeLeft: json['timeLeft'] as String?,
      );

  // ── Cloud Firestore Serialization ──────────────────────────────────────────

  /// Recreates a [Product] from a Firestore [DocumentSnapshot].
  factory Product.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Product(
      id: doc.id,
      name: data['name'] as String? ?? 'Unknown',
      category: data['category'] as String? ?? '',
      description: data['description'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      oldPrice: data['oldPrice'] != null
          ? (data['oldPrice'] as num).toDouble()
          : null,
      imageUrl: data['imageUrl'] as String? ?? '',
      discountPercent: data['discountPercent'] as int?,
      timeLeft: data['timeLeft'] as String?,
    );
  }

  /// Serialises all fields for storing in Firestore.
  Map<String, dynamic> toMap() => {
        'name': name,
        'category': category,
        'description': description,
        'price': price,
        'oldPrice': oldPrice,
        'imageUrl': imageUrl,
        'discountPercent': discountPercent,
        'timeLeft': timeLeft,
      };

  // ── Computed helper ────────────────────────────────────────────────────────

  double get discountPercentage {
    if (oldPrice != null && oldPrice! > 0) {
      return ((oldPrice! - price) / oldPrice! * 100).roundToDouble();
    }
    return discountPercent?.toDouble() ?? 0;
  }
}