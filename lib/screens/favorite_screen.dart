import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/favorite_provider.dart';
import '../providers/cart_provider.dart';
import '../models/product_model.dart';
import 'product_detail_screen.dart';
import 'home_screen.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fav  = Provider.of<FavoriteProvider>(context);
    final cart = Provider.of<CartProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // Header
          Container(
            color: Theme.of(context).primaryColor,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 12,
              left: 16, right: 16, bottom: 14),
            child: Row(children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(color: kOrange, borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.bolt, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 10),
              RichText(text: const TextSpan(children: [
                TextSpan(text: 'Electro',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                TextSpan(text: 'Mart',
                  style: TextStyle(color: kOrange, fontSize: 20, fontWeight: FontWeight.bold)),
              ])),
              const Spacer(),
              const Icon(Icons.favorite, color: kOrange, size: 20),
              const SizedBox(width: 6),
              const Text('Favorates',
                style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
            ]),
          ),

          Expanded(
            child: fav.favorites.isEmpty
              ? _emptyState(context, isDark)
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: fav.favorites.length,
                  itemBuilder: (ctx, i) =>
                    _favCard(fav.favorites[i], fav, cart, ctx, isDark)),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context, bool isDark) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? Colors.white12 : kNavy.withValues(alpha: 0.06), shape: BoxShape.circle),
        child: const Icon(Icons.favorite_border, size: 56, color: kOrange),
      ),
      const SizedBox(height: 20),
      Text('No saved items yet',
        style: TextStyle(color: isDark ? Colors.white : kNavy, fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text('Browse our collection and tap the\nheart icon to save products here.',
        textAlign: TextAlign.center,
        style: TextStyle(color: isDark ? Colors.white60 : kNavy.withValues(alpha: 0.5), fontSize: 13)),
    ]),
  );

  Widget _favCard(Product p, FavoriteProvider fav, CartProvider cart, BuildContext ctx, bool isDark) {
    return GestureDetector(
      onTap: () => Navigator.push(ctx,
        MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(ctx).cardColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(
            color: isDark ? Colors.black26 : kNavy.withValues(alpha: 0.07), 
            blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: p.isNetworkImage
                ? Image.network(p.imageUrl, width: 80, height: 80, fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(width: 80, height: 80, color: kBg,
                      child: const Icon(Icons.image, size: 40, color: kOrange)))
                : Image.asset(p.imageUrl, width: 80, height: 80, fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(width: 80, height: 80, color: kBg,
                      child: const Icon(Icons.image, size: 40, color: kOrange)))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.name,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: isDark ? Colors.white : kNavy)),
            const SizedBox(height: 3),
            Text(p.category,
              style: TextStyle(color: isDark ? Colors.white60 : kNavy.withValues(alpha: 0.45), fontSize: 12)),
            const SizedBox(height: 5),
            Text('\$${p.price.toStringAsFixed(2)}',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: isDark ? Colors.white : kNavy)),
          ])),
          Column(children: [
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () {
                fav.removeFromFavorites(p.id);
                ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                  content: Text('Removed from favorites'),
                  behavior: SnackBarBehavior.floating,
                  duration: Duration(milliseconds: 700)));
              }),
            IconButton(
              icon: const Icon(Icons.add_shopping_cart_outlined, color: kOrange),
              onPressed: () {
                cart.addToCart(p);
                ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                  content: Text('Added to cart'),
                  behavior: SnackBarBehavior.floating,
                  duration: Duration(milliseconds: 700)));
              }),
          ]),
        ]),
      ),
    );
  }
}