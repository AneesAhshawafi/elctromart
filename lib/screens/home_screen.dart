import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';
import '../models/product_model.dart';
import 'product_detail_screen.dart';

// ── ElectroMart Palette ───────────────────────────────────────────────────────
const Color kBg     = Color(0xFFF4F5F7); // light page background
const Color kOrange = Color(0xFFF04E23); // orange accent (logo)
const Color kNavy   = Color(0xFF0C1E35); // dark navy (logo)
const Color kNavyL  = Color(0xFF1A3A5C); // lighter navy for gradients

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late List<Product> _featured;
  late List<Product> _bestSellers;

  @override
  void initState() {
    super.initState();
    _featured = [
      Product(
        id: 'A1', name: 'JBL Charge 5 Speaker', category: 'Audio & Accessories',
        description: 'Portable Bluetooth speaker with powerful 30W sound, deep bass, and 20-hour battery. IP67 waterproof.',
        price: 179.99, oldPrice: 229.99,
        imageUrl: 'assets/Audio & Accessories/JBL Charge 5 Portable Bluetooth Speaker/JBL Charge 5 Portable Bluetooth Speaker.jpg',
        discountPercent: 22),
      Product(
        id: 'C1', name: 'Canon EOS R6 Mark II', category: 'Cameras',
        description: 'Full-frame mirrorless camera with 40fps burst, 4K 60p video, and advanced subject tracking AF.',
        price: 2499.99, oldPrice: 2999.99,
        imageUrl: 'assets/Cameras/Canon EOS R6 Mark II.jpg',
        discountPercent: 17),
      Product(
        id: 'S1', name: 'iPhone 15 Pro Max', category: 'SmartPhones',
        description: 'Apple\'s most powerful iPhone with A17 Pro chip, titanium design, and a pro camera system.',
        price: 1199.99, oldPrice: 1399.99,
        imageUrl: 'assets/SmartPhones/iphone 15 Pro Max.png',
        discountPercent: 14),
      Product(
        id: 'L1', name: 'Dell XPS 13 Plus', category: 'Laptops & Computers',
        description: 'Ultra-slim 13" laptop with Intel Core i7, OLED touch display, and all-day battery life.',
        price: 1399.99, oldPrice: 1799.99,
        imageUrl: 'assets/Labtops & computers/Dell XPS 13 Plus.jpg',
        discountPercent: 22),
    ];
    _bestSellers = [
      Product(
        id: 'A2', name: 'Sony WH-1000XM5', category: 'Audio & Accessories',
        description: 'Industry-leading noise cancelling headphones with 30-hour battery and crystal-clear calling.',
        price: 349.99, oldPrice: 399.99,
        imageUrl: 'assets/Audio & Accessories/Sony WH-1000XM5 – Pure Sound, Zero Noise/Sony WH-1000XM5 – Pure Sound, Zero Noise.jpg',
        discountPercent: 12),
      Product(
        id: 'L2', name: 'Dell XPS 13 Plus – Silver', category: 'Laptops & Computers',
        description: 'Sleek silver edition with touch-sensitive function row and InfinityEdge OLED display.',
        price: 1299.99,
        imageUrl: 'assets/Labtops & computers/Dell XPS 13 Plus1.jpg'),
      Product(
        id: 'C2', name: 'Canon R6 II – Kit', category: 'Cameras',
        description: 'Complete mirrorless kit with RF 24-105mm f/4L lens. Versatile and ready to shoot.',
        price: 3199.99, oldPrice: 3799.99,
        imageUrl: 'assets/Cameras/1Canon EOS R6 Mark II.jpg',
        discountPercent: 16),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final fav  = Provider.of<FavoriteProvider>(context);
    return Scaffold(
      backgroundColor: kBg,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 20),
            _categoryChips(),
            const SizedBox(height: 24),
            _sectionHeader(context, 'Featured Deals', 'Curated picks just for you', _featured),
            const SizedBox(height: 12),
            _productRow(_featured, fav, cart),
            const SizedBox(height: 28),
            _sectionHeader(context, 'Best Sellers', 'What our customers love most', _bestSellers),
            const SizedBox(height: 12),
            _productRow(_bestSellers, fav, cart),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ── Simple Header ──────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return Container(
      color: kNavy,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        left: 16, right: 16, bottom: 14,
      ),
      child: Row(
        children: [
          // Logo icon
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: kOrange,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.bolt, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 10),
          // Brand name
          RichText(
            text: const TextSpan(
              children: [
                TextSpan(text: 'Electro',
                  style: TextStyle(color: Colors.white, fontSize: 20,
                    fontWeight: FontWeight.bold, letterSpacing: 0.3)),
                TextSpan(text: 'Mart',
                  style: TextStyle(color: kOrange, fontSize: 20,
                    fontWeight: FontWeight.bold, letterSpacing: 0.3)),
              ],
            ),
          ),
          const Spacer(),
          // Search icon
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white, size: 24),
            onPressed: () {},
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 16),
          // Notifications
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.white, size: 24),
            onPressed: () {},
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  // ── Category Quick-Access Chips ────────────────────────────────────────────
  Widget _categoryChips() {
    final cats = [
      {'label': 'Phones',  'icon': Icons.smartphone},
      {'label': 'Laptops', 'icon': Icons.laptop},
      {'label': 'Cameras', 'icon': Icons.camera_alt_outlined},
      {'label': 'Audio',   'icon': Icons.headphones},
    ];
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: cats.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final cat = cats[i];
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: kNavy.withValues(alpha: 0.15)),
              boxShadow: [BoxShadow(color: kNavy.withValues(alpha: 0.06), blurRadius: 4)],
            ),
            child: Row(children: [
              Icon(cat['icon'] as IconData, size: 16, color: kOrange),
              const SizedBox(width: 6),
              Text(cat['label'] as String,
                style: const TextStyle(color: kNavy, fontSize: 13, fontWeight: FontWeight.w500)),
            ]),
          );
        },
      ),
    );
  }

  // ── Section Header ─────────────────────────────────────────────────────────
  Widget _sectionHeader(BuildContext ctx, String title, String sub, List<Product> products) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kNavy)),
          Text(sub, style: TextStyle(color: kNavy.withValues(alpha: 0.5), fontSize: 12)),
        ]),
        TextButton(
          onPressed: () => _showSheet(ctx, title, products),
          child: const Text('See all', style: TextStyle(color: kOrange, fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }

  // ── Horizontal Product Row ─────────────────────────────────────────────────
  Widget _productRow(List<Product> products, FavoriteProvider fav, CartProvider cart) {
    return SizedBox(
      height: 300,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 16),
        itemCount: products.length,
        itemBuilder: (_, i) => _card(products[i], fav, cart),
      ),
    );
  }

  // ── Product Card ────────────────────────────────────────────────────────────
  Widget _card(Product p, FavoriteProvider fav, CartProvider cart) {
    final isFav = fav.isFavorite(p);
    return GestureDetector(
      onTap: () => Navigator.push(context,
        MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p))),
      child: Container(
        width: 190,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: kNavy.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.asset(p.imageUrl, height: 140, width: double.infinity, fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(height: 140, color: kBg,
                  child: const Icon(Icons.image, size: 50, color: kOrange)))),
            if (p.discountPercent != null)
              Positioned(top: 10, left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: kOrange, borderRadius: BorderRadius.circular(8)),
                  child: Text('-${p.discountPercent}%',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)))),
            Positioned(top: 8, right: 8,
              child: GestureDetector(
                onTap: () { fav.toggleFavorite(p); _favSnack(context, fav.isFavorite(p)); },
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle),
                  child: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? kOrange : kNavy, size: 18)))),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: kNavy),
                maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              Text(p.category,
                style: TextStyle(color: kNavy.withValues(alpha: 0.45), fontSize: 11)),
              const SizedBox(height: 6),
              Row(children: [
                Text('\$${p.price.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: kNavy)),
                if (p.oldPrice != null) ...[
                  const SizedBox(width: 6),
                  Text('\$${p.oldPrice!.toStringAsFixed(0)}',
                    style: TextStyle(
                      decoration: TextDecoration.lineThrough,
                      color: kOrange.withValues(alpha: 0.6), fontSize: 11)),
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
                onPressed: () { cart.addToCart(p); _cartSnack(context); },
                icon: const Icon(Icons.add_shopping_cart, size: 13, color: Colors.white),
                label: const Text('Add to Cart',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kNavy,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  // ── Bottom Sheet ────────────────────────────────────────────────────────────
  void _showSheet(BuildContext context, String title, List<Product> products) {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final fav  = Provider.of<FavoriteProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7, minChildSize: 0.5, maxChildSize: 0.92, expand: false,
        builder: (_, ctrl) => Column(children: [
          Container(margin: const EdgeInsets.symmetric(vertical: 12), width: 40, height: 4,
            decoration: BoxDecoration(color: kOrange, borderRadius: BorderRadius.circular(2))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(children: [
              Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kNavy)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: kNavy.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12)),
                child: Text('${products.length} items',
                  style: TextStyle(color: kNavy.withValues(alpha: 0.7), fontSize: 12))),
            ]),
          ),
          Divider(color: kNavy.withValues(alpha: 0.1), height: 1),
          Expanded(
            child: ListView.builder(
              controller: ctrl, itemCount: products.length,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemBuilder: (ctx, i) {
                final p = products[i];
                return GestureDetector(
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(context,
                      MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p)));
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: kNavy.withValues(alpha: 0.06), blurRadius: 6)]),
                    child: Row(children: [
                      ClipRRect(borderRadius: BorderRadius.circular(10),
                        child: Image.asset(p.imageUrl, width: 64, height: 64, fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(width: 64, height: 64,
                            color: kBg, child: const Icon(Icons.image, size: 28, color: kOrange)))),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, color: kNavy)),
                        Text(p.category,
                          style: TextStyle(color: kNavy.withValues(alpha: 0.5), fontSize: 12)),
                        Text('\$${p.price.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: kNavy, fontSize: 13)),
                      ])),
                      IconButton(
                        icon: Icon(fav.isFavorite(p) ? Icons.favorite : Icons.favorite_border,
                          color: fav.isFavorite(p) ? kOrange : kNavy),
                        onPressed: () => fav.toggleFavorite(p)),
                      IconButton(
                        icon: const Icon(Icons.add_circle, color: kOrange),
                        onPressed: () {
                          cart.addToCart(p);
                          ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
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
        ]),
      ),
    );
  }

  void _favSnack(BuildContext ctx, bool added) =>
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
      content: Text(added ? 'Added to favorites' : 'Removed from favorites'),
      duration: const Duration(seconds: 1), behavior: SnackBarBehavior.floating));

  void _cartSnack(BuildContext ctx) =>
    ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
      content: Text('Added to cart'),
      duration: Duration(seconds: 1), behavior: SnackBarBehavior.floating));
}