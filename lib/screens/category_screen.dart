// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';
import 'product_detail_screen.dart';
import 'home_screen.dart'; // kBg, kOrange, kNavy, kNavyL

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});
  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  // ── Service ─────────────────────────────────────────────────────────────────
  final ProductService _service = ProductService();

  // ── State ───────────────────────────────────────────────────────────────────
  String _selectedKey  = 'Smartphones'; // matches productEndpoints keys
  List<Product> _products = [];
  bool _isLoading = true;

  /// Exercise 3: true when data came from cache.
  bool _isOffline = false;

  // ── Category tab configuration ───────────────────────────────────────────────
  //
  // Each entry pairs a UI label/icon with a [productEndpoints] key so the
  // correct DummyJSON endpoint is called on tab switch.
  static const List<Map<String, dynamic>> _categories = [
    {
      'label': 'Smartphones',
      'key':   'Smartphones',
      'icon':  Icons.smartphone,
      'short': 'Phones',
      'sub':   'Latest Flagship Smartphones',
    },
    {
      'label': 'Laptops',
      'key':   'Laptops',
      'icon':  Icons.laptop,
      'short': 'Laptops',
      'sub':   'Ultrabooks & Desktop Powerhouses',
    },
    {
      'label': 'Accessories',
      'key':   'Accessories',
      'icon':  Icons.headphones,
      'short': 'Accessories',
      'sub':   'Mobile Accessories & More',
    },
  ];

  // ── Lifecycle ───────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _loadCategory(_selectedKey);
  }

  /// ── Exercise 1 + 3: Fetch category products (with offline fallback) ─────────
  Future<void> _loadCategory(String key) async {
    setState(() {
      _isLoading = true;
      _isOffline = false;
    });

    final url = productEndpoints[key] ?? productEndpoints['Smartphones']!;
    final result = await _service.fetchProducts(url);

    if (!mounted) return;

    setState(() {
      _products     = result.products;
      _isLoading    = false;
      _isOffline    = result.isOffline;
      _selectedKey  = key;
    });

    // Exercise 3: show offline indicator if loaded from cache.
    if (result.isOffline && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(children: [
            Icon(Icons.wifi_off, color: Colors.white, size: 16),
            SizedBox(width: 8),
            Text('Offline mode – loaded from cache'),
          ]),
          backgroundColor: Color(0xFF7B3A00),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final fav  = Provider.of<FavoriteProvider>(context);

    return Scaffold(
      backgroundColor: kBg,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Exercise 3: Offline banner ───────────────────────────────────
          if (_isOffline) _offlineBanner(),

          // ── Header ───────────────────────────────────────────────────────
          _buildHeader(context),

          // ── Exercise 1: Category tabs ────────────────────────────────────
          _buildCategoryTabs(),

          // ── Product list / loading indicator ─────────────────────────────
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: kOrange))
                : _buildProductList(cart, fav),
          ),
        ],
      ),
    );
  }

  // ── Exercise 3: Offline banner widget ────────────────────────────────────────
  Widget _offlineBanner() {
    return MaterialBanner(
      backgroundColor: const Color(0xFF7B3A00),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      content: const Row(
        children: [
          Icon(Icons.wifi_off, color: Colors.white, size: 18),
          SizedBox(width: 8),
          Text(
            'Offline mode – showing cached data',
            style: TextStyle(color: Colors.white, fontSize: 13),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => _loadCategory(_selectedKey),
          child: const Text('Retry',
            style: TextStyle(color: kOrange, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  // ── Header ───────────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return Container(
      color: kNavy,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        left: 16, right: 16, bottom: 14),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: kOrange, borderRadius: BorderRadius.circular(8)),
          child: const Icon(Icons.bolt, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 10),
        RichText(text: const TextSpan(children: [
          TextSpan(text: 'Electro',
            style: TextStyle(color: Colors.white, fontSize: 20,
              fontWeight: FontWeight.bold)),
          TextSpan(text: 'Mart',
            style: TextStyle(color: kOrange, fontSize: 20,
              fontWeight: FontWeight.bold)),
        ])),
        const Spacer(),
        const Icon(Icons.grid_view, color: kOrange, size: 20),
        const SizedBox(width: 6),
        const Text('Categories',
          style: TextStyle(
            color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
      ]),
    );
  }

  // ── Exercise 1: Category tab bar ─────────────────────────────────────────────
  //
  // Tapping a tab calls [_loadCategory] with the corresponding endpoint key.
  Widget _buildCategoryTabs() {
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: _categories.map((cat) {
            final sel = _selectedKey == cat['key'];
            return GestureDetector(
              onTap: () {
                if (!sel) _loadCategory(cat['key'] as String);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(
                  color: sel ? kNavy : kBg,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: sel ? kNavy : kNavy.withValues(alpha: 0.15)),
                ),
                child: Row(children: [
                  Icon(cat['icon'] as IconData,
                    size: 16,
                    color: sel ? kOrange : kNavy.withValues(alpha: 0.5)),
                  const SizedBox(width: 7),
                  Text(cat['short'] as String,
                    style: TextStyle(
                      color: sel ? Colors.white : kNavy,
                      fontWeight:
                          sel ? FontWeight.bold : FontWeight.normal,
                      fontSize: 13)),
                ]),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ── Product list ─────────────────────────────────────────────────────────────
  Widget _buildProductList(CartProvider cart, FavoriteProvider fav) {
    // Find the selected category metadata for the title section.
    final catData = _categories.firstWhere(
      (c) => c['key'] == _selectedKey,
      orElse: () => _categories.first,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category title row
          _categoryTitle(catData),
          const SizedBox(height: 14),

          if (_products.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('No products in this category.',
                  style: TextStyle(color: Colors.black38)),
              ),
            )
          else
            ..._products.map((p) => _productCard(p, fav, cart)),
        ],
      ),
    );
  }

  // ── Category title ────────────────────────────────────────────────────────────
  Widget _categoryTitle(Map<String, dynamic> cat) {
    return Row(children: [
      Icon(cat['icon'] as IconData, color: kOrange, size: 20),
      const SizedBox(width: 8),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(cat['label'] as String,
            style: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: kNavy)),
          Text(cat['sub'] as String,
            style: TextStyle(
              color: kNavy.withValues(alpha: 0.5), fontSize: 12)),
        ])),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: kOrange.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12)),
        child: Text('${_products.length} items',
          style: const TextStyle(
            color: kOrange, fontSize: 12, fontWeight: FontWeight.w600))),
    ]);
  }

  // ── Product card ──────────────────────────────────────────────────────────────
  Widget _productCard(
      Product p, FavoriteProvider fav, CartProvider cart) {
    return GestureDetector(
      onTap: () => Navigator.push(context,
        MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: kNavy.withValues(alpha: 0.07),
              blurRadius: 8, offset: const Offset(0, 2))
          ],
        ),
        child: Row(children: [
          // ── Exercise 1: Network image ──────────────────────────────────────
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: p.isNetworkImage
                ? Image.network(
                    p.imageUrl,
                    width: 78, height: 78, fit: BoxFit.cover,
                    loadingBuilder: (_, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        width: 78, height: 78, color: kBg,
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: kOrange, strokeWidth: 2)));
                    },
                    errorBuilder: (_, _, _) => Container(
                      width: 78, height: 78, color: kBg,
                      child: const Icon(Icons.image, color: kOrange)),
                  )
                : Image.asset(
                    p.imageUrl,
                    width: 78, height: 78, fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 78, height: 78, color: kBg,
                      child: const Icon(Icons.image, color: kOrange)),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: kNavy, fontSize: 14)),
                const SizedBox(height: 2),
                Text(p.category,
                  style: TextStyle(
                    color: kNavy.withValues(alpha: 0.45), fontSize: 11)),
                const SizedBox(height: 5),
                Row(children: [
                  Text('\$${p.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: kNavy, fontSize: 14)),
                  if (p.oldPrice != null) ...[
                    const SizedBox(width: 6),
                    Text('\$${p.oldPrice!.toStringAsFixed(0)}',
                      style: TextStyle(
                        decoration: TextDecoration.lineThrough,
                        color: kOrange.withValues(alpha: 0.55),
                        fontSize: 11)),
                  ],
                  if (p.discountPercent != null &&
                      p.discountPercent! > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: kOrange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(5)),
                      child: Text('-${p.discountPercent}%',
                        style: const TextStyle(
                          color: kOrange,
                          fontSize: 10,
                          fontWeight: FontWeight.bold))),
                  ],
                ]),
              ])),
          Column(children: [
            // ── Exercise 2: Favorite toggle ────────────────────────────────
            IconButton(
              icon: Icon(
                fav.isFavorite(p)
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: fav.isFavorite(p) ? kOrange : kNavy),
              onPressed: () {
                fav.toggleFavorite(p);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(fav.isFavorite(p)
                      ? 'Added to favorites'
                      : 'Removed from favorites'),
                  duration: const Duration(milliseconds: 700),
                  behavior: SnackBarBehavior.floating));
              }),
            IconButton(
              icon: const Icon(Icons.add_circle, color: kOrange, size: 28),
              onPressed: () {
                cart.addToCart(p);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Added to cart'),
                  duration: Duration(milliseconds: 700),
                  behavior: SnackBarBehavior.floating));
              }),
          ]),
        ]),
      ),
    );
  }
}