import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import 'home_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
              const Icon(Icons.shopping_bag, color: kOrange, size: 20),
              const SizedBox(width: 6),
              const Text('My Cart',
                style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
            ]),
          ),

          Expanded(
            child: cart.items.isEmpty
              ? _emptyState(isDark)
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    ...cart.items.map((item) => _cartItem(item, cart, context, isDark)),
                    const SizedBox(height: 20),
                    _orderSummary(cart, isDark),
                    const SizedBox(height: 16),
                    _checkoutBtn(context, cart),
                    const SizedBox(height: 24),
                  ]),
                ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(bool isDark) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? Colors.white12 : kNavy.withValues(alpha: 0.06), shape: BoxShape.circle),
        child: const Icon(Icons.shopping_bag_outlined, size: 56, color: kOrange),
      ),
      const SizedBox(height: 20),
      Text('Your cart is empty',
        style: TextStyle(color: isDark ? Colors.white : kNavy, fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text('Browse our products and add\nyour favourites to the cart.',
        textAlign: TextAlign.center,
        style: TextStyle(color: isDark ? Colors.white60 : kNavy.withValues(alpha: 0.5), fontSize: 13)),
    ]),
  );

  Widget _cartItem(CartItem item, CartProvider cart, BuildContext ctx, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(ctx).cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: isDark ? Colors.black26 : kNavy.withValues(alpha: 0.07), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset(item.product.imageUrl, width: 80, height: 80, fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(width: 80, height: 80, color: kBg,
              child: const Icon(Icons.image, size: 40, color: kOrange)))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.product.name,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: isDark ? Colors.white : kNavy)),
          const SizedBox(height: 2),
          Text(item.product.category,
            style: TextStyle(color: isDark ? Colors.white60 : kNavy.withValues(alpha: 0.45), fontSize: 11)),
          const SizedBox(height: 8),
          Row(children: [
            _qtyBtn(Icons.remove_circle_outline, () => cart.decreaseQuantity(item.product.id)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(item.quantity.toString(),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : kNavy))),
            _qtyBtn(Icons.add_circle_outline, () => cart.increaseQuantity(item.product.id)),
          ]),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('\$${(item.product.price * item.quantity).toStringAsFixed(2)}',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: isDark ? Colors.white : kNavy)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => cart.removeFromCart(item.product.id),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.redAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18))),
        ]),
      ]),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: kOrange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kOrange.withValues(alpha: 0.3))),
      child: Icon(icon, color: kOrange, size: 18),
    ),
  );

  Widget _orderSummary(CartProvider cart, bool isDark) {
    final textColor = isDark ? Colors.white : kNavy;
    return Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: isDark ? Colors.white12 : kNavy.withValues(alpha: 0.1)),
      boxShadow: [BoxShadow(color: isDark ? Colors.black26 : kNavy.withValues(alpha: 0.07), blurRadius: 8)],
    ),
    child: Column(children: [
      Row(children: [
        const Icon(Icons.receipt_long_outlined, color: kOrange, size: 18),
        const SizedBox(width: 8),
        Text('Order Summary',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
      ]),
      const SizedBox(height: 14),
      _row('Total Items', '${cart.totalItems}', isDark),
      const SizedBox(height: 8),
      _row('Subtotal', '\$${cart.totalPrice.toStringAsFixed(2)}', isDark),
      const SizedBox(height: 8),
      _row('Shipping', 'Free', isDark),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Divider(color: isDark ? Colors.white24 : kNavy.withValues(alpha: 0.1), height: 1)),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Total',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
        Text('\$${cart.totalPrice.toStringAsFixed(2)}',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kOrange)),
      ]),
    ]),
  );
  }

  Widget _row(String label, String value, bool isDark) =>
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: TextStyle(color: isDark ? Colors.white60 : kNavy.withValues(alpha: 0.55), fontSize: 13)),
      Text(value, style: TextStyle(color: isDark ? Colors.white : kNavy, fontSize: 13, fontWeight: FontWeight.w500)),
    ]);

  Widget _checkoutBtn(BuildContext context, CartProvider cart) => SizedBox(
    width: double.infinity,
    child: ElevatedButton.icon(
      onPressed: () {
        cart.clearCart();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Order placed! Thank you for shopping at ElectroMart.'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 3)));
      },
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      label: const Text('PLACE ORDER',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
      style: ElevatedButton.styleFrom(
        backgroundColor: kOrange,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      ),
    ),
  );
}
