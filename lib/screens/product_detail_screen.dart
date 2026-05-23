import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';
import 'home_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final cart  = Provider.of<CartProvider>(context);
    final fav   = Provider.of<FavoriteProvider>(context);
    final isFav = fav.isFavorite(product);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: bgColor,
      body: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // ── Hero Image ───────────────────────────────────────────────────
          Stack(children: [
            // Supports both network (API) and local asset images.
            product.isNetworkImage
                ? Image.network(
                    product.imageUrl,
                    height: 340, width: double.infinity, fit: BoxFit.cover,
                    loadingBuilder: (_, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        height: 340, width: double.infinity, color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                        child: const Center(
                          child: CircularProgressIndicator(color: kOrange)));
                    },
                    errorBuilder: (_, _, _) => Container(
                      height: 340, width: double.infinity, color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      child: const Icon(Icons.image, size: 80, color: kOrange)),
                  )
                : Image.asset(
                    product.imageUrl,
                    height: 340, width: double.infinity, fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      height: 340, width: double.infinity, color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      child: const Icon(Icons.image, size: 80, color: kOrange)),
                  ),
            // gradient fade bottom
            Positioned(bottom: 0, left: 0, right: 0,
              child: Container(height: 90,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter, end: Alignment.topCenter,
                    colors: [bgColor, bgColor.withValues(alpha: 0)])))),
            // Back button
            Positioned(top: 44, left: 12,
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? Colors.black54 : Colors.white.withValues(alpha: 0.9), shape: BoxShape.circle),
                child: IconButton(
                  icon: Icon(Icons.arrow_back, color: isDark ? Colors.white : kNavy),
                  onPressed: () => Navigator.pop(context)))),
            // Favourite
            Positioned(top: 44, right: 12,
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? Colors.black54 : Colors.white.withValues(alpha: 0.9), shape: BoxShape.circle),
                child: IconButton(
                  icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? kOrange : (isDark ? Colors.white : kNavy), size: 24),
                  onPressed: () {
                    fav.toggleFavorite(product);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(fav.isFavorite(product)
                        ? 'Added to favorites' : 'Removed from favorites'),
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 1)));
                  }))),
            // Category badge
            Positioned(bottom: 14, left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: kNavy.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(20)),
                child: Text(product.category,
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)))),
          ]),

          // ── Details ──────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(product.name,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : kNavy, height: 1.2)),
              const SizedBox(height: 12),

              // Price row
              Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                Text('\$${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: kOrange)),
                if (product.oldPrice != null) ...[
                  const SizedBox(width: 10),
                  Text('\$${product.oldPrice!.toStringAsFixed(2)}',
                    style: TextStyle(
                      decoration: TextDecoration.lineThrough,
                      color: isDark ? Colors.white54 : kNavy.withValues(alpha: 0.35), fontSize: 16)),
                ],
                if (product.discountPercent != null) ...[
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: kOrange.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: kOrange.withValues(alpha: 0.35))),
                    child: Text('-${product.discountPercent}% OFF',
                      style: const TextStyle(color: kOrange, fontSize: 12, fontWeight: FontWeight.bold))),
                ],
              ]),

              const SizedBox(height: 20),
              Divider(color: isDark ? Colors.white24 : kNavy.withValues(alpha: 0.08), height: 1),
              const SizedBox(height: 16),

              Text('Description',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : kNavy)),
              const SizedBox(height: 8),
              Text(product.description,
                style: TextStyle(fontSize: 14, color: isDark ? Colors.white70 : kNavy.withValues(alpha: 0.65), height: 1.65)),

              const SizedBox(height: 20),

              // Info chips
              Wrap(spacing: 8, runSpacing: 8, children: [
                _chip(Icons.local_shipping_outlined, 'Free Delivery', context, isDark),
                _chip(Icons.verified_outlined, 'Genuine Product', context, isDark),
                _chip(Icons.refresh_outlined, '30-Day Returns', context, isDark),
                _chip(Icons.support_agent_outlined, '24/7 Support', context, isDark),
              ]),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    cart.addToCart(product);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Added to cart'),
                      duration: Duration(seconds: 1),
                      behavior: SnackBarBehavior.floating));
                  },
                  icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
                  label: const Text('ADD TO CART',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kNavy,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    fav.toggleFavorite(product);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(fav.isFavorite(product)
                        ? 'Added to favorites' : 'Removed from favorites'),
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 1)));
                  },
                  icon: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: kOrange),
                  label: Text(isFav ? 'SAVED TO FAVORITES' : 'ADD TO FAVORITES',
                    style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold, color: kOrange)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: kOrange, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _chip(IconData icon, String label, BuildContext context, bool isDark) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: isDark ? Colors.white12 : kNavy.withValues(alpha: 0.12)),
      boxShadow: [BoxShadow(color: isDark ? Colors.black26 : kNavy.withValues(alpha: 0.05), blurRadius: 4)],
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: kOrange, size: 14),
      const SizedBox(width: 6),
      Text(label, style: TextStyle(color: isDark ? Colors.white : kNavy, fontSize: 12)),
    ]),
  );
}