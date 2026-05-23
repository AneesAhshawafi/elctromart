// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';
import '../providers/theme_provider.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';
import '../services/auth_service.dart';
import 'product_detail_screen.dart';

// ── ElectroMart Palette ───────────────────────────────────────────────────────
const Color kBg     = Color(0xFFF4F5F7); // light page background
const Color kOrange = Color(0xFFF04E23); // orange accent (logo)
const Color kNavy   = Color(0xFF0C1E35); // dark navy (logo)
const Color kNavyL  = Color(0xFF1A3A5C); // lighter navy for gradients

// ── Exercise 1: Category switcher labels ─────────────────────────────────────
//
// Maps the chip label shown in the UI to the DummyJSON endpoint key
// defined in [productEndpoints].
const List<Map<String, dynamic>> _homeCategories = [
  {'label': 'All',         'icon': Icons.devices,     'key': 'All'},
  {'label': 'Phones',      'icon': Icons.smartphone,  'key': 'Smartphones'},
  {'label': 'Laptops',     'icon': Icons.laptop,      'key': 'Laptops'},
  {'label': 'Accessories', 'icon': Icons.headphones,  'key': 'Accessories'},
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ── State ───────────────────────────────────────────────────────────────────
  final ProductService _service = ProductService();

  /// Currently selected category key
  String _selectedCategory = 'All';
  late Stream<List<Product>> _productsStream;

  // ── Lifecycle ───────────────────────────────────────────────────────────────
  
  @override
  void initState() {
    super.initState();
    _productsStream = _service.getProductsStream(_selectedCategory);
  }

  void _onCategoryChanged(String key) {
    if (_selectedCategory == key) return;
    setState(() {
      _selectedCategory = key;
      _productsStream = _service.getProductsStream(key);
    });
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final fav  = Provider.of<FavoriteProvider>(context);
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: StreamBuilder<List<Product>>(
        stream: _productsStream,
        builder: (context, snapshot) {
          final isLoading = snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData;
          final products = snapshot.data ?? [];
          
          final featured = products.take(4).toList();
          final bestSellers = products.length > 4 ? products.skip(4).take(4).toList() : <Product>[];

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(context),
                      const SizedBox(height: 20),

                      // ── Exercise 1: Category switcher ──────────────────────
                      _categoryChips(context, isDark),
                      const SizedBox(height: 24),

                      if (isLoading)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 80),
                            child: CircularProgressIndicator(color: kOrange),
                          ),
                        )
                      else ...[
                        _sectionHeader(
                          context,
                          'Featured Deals',
                          'Curated picks just for you',
                          featured,
                          isDark,
                        ),
                        const SizedBox(height: 12),
                        _productRow(featured, fav, cart, isDark),
                        const SizedBox(height: 28),

                        if (bestSellers.isNotEmpty) ...[
                          _sectionHeader(
                            context,
                            'Best Sellers',
                            'What our customers love most',
                            bestSellers,
                            isDark,
                          ),
                          const SizedBox(height: 12),
                          _productRow(bestSellers, fav, cart, isDark),
                        ],
                        const SizedBox(height: 32),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        }
      ),
    );
  }

  // ── Header ──────────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final currentUser = Provider.of<AuthService>(context, listen: false).currentUser;

    return Container(
      color: Theme.of(context).primaryColor,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        left: 16, right: 16, bottom: 14,
      ),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: kOrange,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.bolt, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                RichText(
                  text: const TextSpan(
                    children: [
                      TextSpan(text: 'Electro',
                        style: TextStyle(color: Colors.white, fontSize: 18,
                          fontWeight: FontWeight.bold, letterSpacing: 0.3)),
                      TextSpan(text: 'Mart',
                        style: TextStyle(color: kOrange, fontSize: 18,
                          fontWeight: FontWeight.bold, letterSpacing: 0.3)),
                    ],
                  ),
                ),
                if (currentUser != null)
                  Text(
                    currentUser.displayName ?? currentUser.email ?? '',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white, size: 24),
            onPressed: () {},
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 12),
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode, color: Colors.white, size: 22),
            onPressed: () {
              themeProvider.toggleTheme();
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 12),
          // Logout — the _AuthGate stream listener handles navigation.
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white, size: 22),
            tooltip: 'Logout',
            onPressed: () async {
              await context.read<AuthService>().signOut();
              if (context.mounted) {
                // Pop all routes and return to _AuthGate ('/').
                // The StreamBuilder sees null user → shows WelcomeScreen.
                Navigator.of(context)
                    .pushNamedAndRemoveUntil('/', (_) => false);
              }
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  // ── Exercise 1: Category Chips ───────────────────────────────────────────────
  //
  // Each chip triggers an API call to the matching endpoint.
  Widget _categoryChips(BuildContext context, bool isDark) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _homeCategories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final cat  = _homeCategories[i];
          final key  = cat['key'] as String;
          final sel  = _selectedCategory == key;

          return GestureDetector(
            onTap: () => _onCategoryChanged(key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: sel ? (isDark ? kOrange : kNavy) : Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: sel ? (isDark ? kOrange : kNavy) : (isDark ? Colors.white24 : kNavy.withValues(alpha: 0.15))),
                boxShadow: [BoxShadow(color: isDark ? Colors.black26 : kNavy.withValues(alpha: 0.06), blurRadius: 4)],
              ),
              child: Row(children: [
                Icon(cat['icon'] as IconData,
                  size: 16,
                  color: sel ? Colors.white : (isDark ? Colors.white54 : kNavy.withValues(alpha: 0.6))),
                const SizedBox(width: 6),
                Text(cat['label'] as String,
                  style: TextStyle(
                    color: sel ? Colors.white : (isDark ? Colors.white : kNavy),
                    fontSize: 13,
                    fontWeight: sel ? FontWeight.bold : FontWeight.w500)),
              ]),
            ),
          );
        },
      ),
    );
  }

  // ── Section Header ──────────────────────────────────────────────────────────
  Widget _sectionHeader(BuildContext ctx, String title, String sub,
      List<Product> products, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : kNavy)),
          Text(sub,
            style: TextStyle(
                color: isDark ? Colors.white60 : kNavy.withValues(alpha: 0.5), fontSize: 12)),
        ]),
        TextButton(
          onPressed: () => _showSheet(ctx, title, products),
          child: const Text('See all',
            style: TextStyle(color: kOrange, fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }

  // ── Horizontal Product Row ──────────────────────────────────────────────────
  Widget _productRow(
      List<Product> products, FavoriteProvider fav, CartProvider cart, bool isDark) {
    if (products.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Text('No products available.',
          style: TextStyle(color: isDark ? Colors.white38 : Colors.black38)),
      );
    }
    return SizedBox(
      height: 300,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 16),
        itemCount: products.length,
        itemBuilder: (_, i) => _card(products[i], fav, cart, isDark),
      ),
    );
  }

  // ── Product Card ─────────────────────────────────────────────────────────────
  Widget _card(Product p, FavoriteProvider fav, CartProvider cart, bool isDark) {
    final isFav = fav.isFavorite(p);
    return GestureDetector(
      onTap: () => Navigator.push(context,
        MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p))),
      child: Container(
        width: 190,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: isDark ? Colors.black26 : kNavy.withValues(alpha: 0.08),
              blurRadius: 10, offset: const Offset(0, 4))
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            // ── Exercise 1: Network image with asset fallback ───────────────
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: p.isNetworkImage
                  ? Image.network(
                      p.imageUrl,
                      height: 140,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      loadingBuilder: (_, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          height: 140,
                          color: kBg,
                          child: const Center(
                            child: CircularProgressIndicator(
                                color: kOrange, strokeWidth: 2)),
                        );
                      },
                      errorBuilder: (_, _, _) => Container(
                        height: 140,
                        color: kBg,
                        child: const Icon(Icons.image, size: 50, color: kOrange),
                      ),
                    )
                  : Image.asset(
                      p.imageUrl,
                      height: 140,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        height: 140,
                        color: kBg,
                        child: const Icon(Icons.image, size: 50, color: kOrange),
                      ),
                    ),
            ),
            if (p.discountPercent != null && p.discountPercent! > 0)
              Positioned(
                top: 10, left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: kOrange,
                    borderRadius: BorderRadius.circular(8)),
                  child: Text('-${p.discountPercent}%',
                    style: const TextStyle(
                      color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)))),
            // ── Exercise 2: Favorite toggle ─────────────────────────────────
            Positioned(
              top: 8, right: 8,
              child: GestureDetector(
                onTap: () {
                  final wasFav = fav.isFavorite(p);
                  fav.toggleFavorite(p);
                  _favSnack(context, !wasFav);
                },
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle),
                  child: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? kOrange : kNavy,
                    size: 18)))),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name,
                style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.bold, color: isDark ? Colors.white : kNavy),
                maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              Text(p.category,
                style: TextStyle(
                  color: isDark ? Colors.white60 : kNavy.withValues(alpha: 0.45), fontSize: 11)),
              const SizedBox(height: 6),
              Row(children: [
                Text('\$${p.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 15, color: isDark ? Colors.white : kNavy)),
                if (p.oldPrice != null) ...[
                  const SizedBox(width: 6),
                  Text('\$${p.oldPrice!.toStringAsFixed(0)}',
                    style: TextStyle(
                      decoration: TextDecoration.lineThrough,
                      color: kOrange.withValues(alpha: 0.6),
                      fontSize: 11)),
                ],
              ]),
            ]),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  cart.addToCart(p);
                  _cartSnack(context);
                },
                icon: const Icon(Icons.add_shopping_cart,
                  size: 13, color: Colors.white),
                label: const Text('Add to Cart',
                  style: TextStyle(
                    fontSize: 11, fontWeight: FontWeight.bold,
                    color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kNavy,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  // ── Bottom Sheet ─────────────────────────────────────────────────────────────
  void _showSheet(
      BuildContext context, String title, List<Product> products) {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final fav  = Provider.of<FavoriteProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.92,
        expand: false,
        builder: (_, ctrl) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return Column(children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: kOrange, borderRadius: BorderRadius.circular(2))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(children: [
              Text(title,
                style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : kNavy)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white12 : kNavy.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12)),
                child: Text('${products.length} items',
                  style: TextStyle(
                    color: isDark ? Colors.white70 : kNavy.withValues(alpha: 0.7), fontSize: 12))),
            ]),
          ),
          Divider(color: isDark ? Colors.white24 : kNavy.withValues(alpha: 0.1), height: 1),
          Expanded(
            child: ListView.builder(
              controller: ctrl,
              itemCount: products.length,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemBuilder: (ctx, i) {
                final p = products[i];
                return GestureDetector(
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(context,
                      MaterialPageRoute(
                        builder: (_) => ProductDetailScreen(product: p)));
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 6),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: isDark ? Colors.black26 : kNavy.withValues(alpha: 0.06),
                          blurRadius: 6)
                      ]),
                    child: Row(children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: p.isNetworkImage
                            ? Image.network(p.imageUrl,
                                width: 64, height: 64, fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  width: 64, height: 64, color: kBg,
                                  child: const Icon(Icons.image, size: 28, color: kOrange)))
                            : Image.asset(p.imageUrl,
                                width: 64, height: 64, fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  width: 64, height: 64, color: kBg,
                                  child: const Icon(Icons.image, size: 28, color: kOrange))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold, color: isDark ? Colors.white : kNavy)),
                            Text(p.category,
                              style: TextStyle(
                                color: isDark ? Colors.white60 : kNavy.withValues(alpha: 0.5),
                                fontSize: 12)),
                            Text('\$${p.price.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : kNavy, fontSize: 13)),
                          ])),
                      // ── Exercise 2: favorite toggle in sheet ────────────
                      StatefulBuilder(
                        builder: (_, setS) => IconButton(
                          icon: Icon(
                            fav.isFavorite(p)
                              ? Icons.favorite
                              : Icons.favorite_border,
                            color: fav.isFavorite(p) ? kOrange : (isDark ? Colors.white70 : kNavy)),
                          onPressed: () {
                            fav.toggleFavorite(p);
                            setS(() {});
                          })),
                      IconButton(
                        icon: const Icon(Icons.add_circle, color: kOrange),
                        onPressed: () {
                          cart.addToCart(p);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text('Added to cart'),
                              duration: Duration(milliseconds: 800),
                              behavior: SnackBarBehavior.floating));
                        }),
                    ]),
                  ),
                );
              },
            ),
          ),
          ]);
        },
      ),
    );
  }

  void _favSnack(BuildContext ctx, bool added) =>
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
      content: Text(added ? 'Added to favorites' : 'Removed from favorites'),
      duration: const Duration(seconds: 1),
      behavior: SnackBarBehavior.floating));

  void _cartSnack(BuildContext ctx) =>
    ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
      content: Text('Added to cart'),
      duration: Duration(seconds: 1),
      behavior: SnackBarBehavior.floating));
}