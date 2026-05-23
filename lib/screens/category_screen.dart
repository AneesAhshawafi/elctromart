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
  late Stream<List<Product>> _productsStream;

  // ── Lifecycle ───────────────────────────────────────────────────────────────
  
  @override
  void initState() {
    super.initState();
    _productsStream = _service.getProductsStream(_selectedKey);
  }

  void _onCategoryChanged(String key) {
    if (_selectedKey == key) return;
    setState(() {
      _selectedKey = key;
      _productsStream = _service.getProductsStream(key);
    });
  }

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

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final fav  = Provider.of<FavoriteProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ───────────────────────────────────────────────────────
          _buildHeader(context),

          // ── Exercise 1: Category tabs ────────────────────────────────────
          _buildCategoryTabs(context, isDark),

          // ── Product list / loading indicator ─────────────────────────────
          Expanded(
            child: StreamBuilder<List<Product>>(
              stream: _productsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator(color: kOrange));
                }
                
                final products = snapshot.data ?? [];
                return _buildProductList(cart, fav, products);
              }
            ),
          ),
        ],
      ),
    );
  }

  // ── Header ───────────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return Container(
      color: Theme.of(context).primaryColor,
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
  Widget _buildCategoryTabs(BuildContext context, bool isDark) {
    return Container(
      color: Theme.of(context).cardColor,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: _categories.map((cat) {
            final sel = _selectedKey == cat['key'];
            return GestureDetector(
              onTap: () => _onCategoryChanged(cat['key'] as String),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(
                  color: sel ? (isDark ? kOrange : kNavy) : Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: sel ? (isDark ? kOrange : kNavy) : (isDark ? Colors.white24 : kNavy.withValues(alpha: 0.15))),
                ),
                child: Row(children: [
                  Icon(cat['icon'] as IconData,
                    size: 16,
                    color: sel ? Colors.white : (isDark ? Colors.white54 : kNavy.withValues(alpha: 0.5))),
                  const SizedBox(width: 7),
                  Text(cat['short'] as String,
                    style: TextStyle(
                      color: sel ? Colors.white : (isDark ? Colors.white : kNavy),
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
  Widget _buildProductList(CartProvider cart, FavoriteProvider fav, List<Product> products) {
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
          _categoryTitle(catData, products.length),
          const SizedBox(height: 14),

          if (products.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('No products in this category.',
                  style: TextStyle(color: Colors.black38)),
              ),
            )
          else
            ...products.map((p) => _productCard(p, fav, cart)),
        ],
      ),
    );
  }

  // ── Category title ────────────────────────────────────────────────────────────
  Widget _categoryTitle(Map<String, dynamic> cat, int productCount) {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Row(children: [
          Icon(cat['icon'] as IconData, color: kOrange, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(cat['label'] as String,
                style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : kNavy)),
              Text(cat['sub'] as String,
                style: TextStyle(
                  color: isDark ? Colors.white60 : kNavy.withValues(alpha: 0.5), fontSize: 12)),
            ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: kOrange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12)),
            child: Text('$productCount items',
              style: const TextStyle(
                color: kOrange, fontSize: 12, fontWeight: FontWeight.w600))),
        ]);
      },
    );
  }

  // ── Product card ──────────────────────────────────────────────────────────────
  Widget _productCard(
      Product p, FavoriteProvider fav, CartProvider cart) {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return GestureDetector(
          onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p))),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: isDark ? Colors.black26 : kNavy.withValues(alpha: 0.07),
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
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : kNavy, fontSize: 14)),
                const SizedBox(height: 2),
                Text(p.category,
                  style: TextStyle(
                    color: isDark ? Colors.white60 : kNavy.withValues(alpha: 0.45), fontSize: 11)),
                const SizedBox(height: 5),
                Row(children: [
                  Text('\$${p.price.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : kNavy, fontSize: 14)),
                  if (p.oldPrice != null) ...[
                    const SizedBox(width: 6),
                    Text('\$${p.oldPrice!.toStringAsFixed(0)}',
                      style: TextStyle(
                        decoration: TextDecoration.lineThrough,
                        color: isDark ? Colors.white54 : kOrange.withValues(alpha: 0.55),
                        fontSize: 11)),
                  ],
                  if (p.discountPercent != null &&
                      p.discountPercent! > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: kOrange.withValues(alpha: 0.15),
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
                color: fav.isFavorite(p) ? kOrange : (isDark ? Colors.white70 : kNavy)),
              onPressed: () {
                final wasFav = fav.isFavorite(p);
                fav.toggleFavorite(p);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(!wasFav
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
      },
    );
  }
}