import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';
import '../models/product_model.dart';
import 'product_detail_screen.dart';
import 'home_screen.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});
  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  String _selected = 'Audio & Accessories';
  late List<Product> _allProducts;
  List<Product> _filtered = [];

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Audio & Accessories', 'icon': Icons.headphones,        'short': 'Audio'},
    {'name': 'Cameras',             'icon': Icons.camera_alt_outlined,'short': 'Cameras'},
    {'name': 'Laptops & Computers', 'icon': Icons.laptop,            'short': 'Laptops'},
    {'name': 'SmartPhones',         'icon': Icons.smartphone,        'short': 'Phones'},
  ];

  @override
  void initState() {
    super.initState();
    _allProducts = [
      // Audio & Accessories
      Product(id:'A1', name:'JBL Charge 5 Speaker', category:'Audio & Accessories',
        description:'Portable Bluetooth speaker with powerful 30W sound, deep bass, and 20-hour battery. IP67 waterproof.',
        price:179.99, oldPrice:229.99,
        imageUrl:'assets/Audio & Accessories/JBL Charge 5 Portable Bluetooth Speaker/JBL Charge 5 Portable Bluetooth Speaker.jpg',
        discountPercent:22),
      Product(id:'A2', name:'Sony WH-1000XM5', category:'Audio & Accessories',
        description:'Industry-leading noise cancelling headphones with 30-hour battery and crystal-clear calling.',
        price:349.99, oldPrice:399.99,
        imageUrl:'assets/Audio & Accessories/Sony WH-1000XM5 – Pure Sound, Zero Noise/Sony WH-1000XM5 – Pure Sound, Zero Noise.jpg',
        discountPercent:12),
      Product(id:'A3', name:'JBL Charge 5 – Blue', category:'Audio & Accessories',
        description:'Bold blue colourway of the JBL Charge 5. PartyBoost enabled for multi-speaker pairing.',
        price:174.99,
        imageUrl:'assets/Audio & Accessories/JBL Charge 5 Portable Bluetooth Speaker/JBL Charge 5 Portable Bluetooth Speaker0.jpg'),
      Product(id:'A4', name:'Sony XM5 – Midnight Black', category:'Audio & Accessories',
        description:'Premium over-ear headphones with 8 microphones and Speak-to-Chat technology.',
        price:329.99, oldPrice:379.99,
        imageUrl:'assets/Audio & Accessories/Sony WH-1000XM5 – Pure Sound, Zero Noise/7Sony WH-1000XM5 – Pure Sound, Zero Noise.jpg',
        discountPercent:13),

      // Cameras
      Product(id:'C1', name:'Canon EOS R6 Mark II', category:'Cameras',
        description:'Full-frame mirrorless camera with 40fps burst, 4K 60p video, and advanced subject tracking AF.',
        price:2499.99, oldPrice:2999.99,
        imageUrl:'assets/Cameras/Canon EOS R6 Mark II.jpg',
        discountPercent:17),
      Product(id:'C2', name:'Canon R6 II – Front View', category:'Cameras',
        description:'The Canon EOS R6 Mark II body only. Compact full-frame mirrorless powerhouse.',
        price:2299.99,
        imageUrl:'assets/Cameras/1Canon EOS R6 Mark II.jpg'),
      Product(id:'C3', name:'Canon R6 II – Kit', category:'Cameras',
        description:'Complete kit with RF 24-105mm f/4L lens. Versatile and ready to shoot.',
        price:3199.99, oldPrice:3799.99,
        imageUrl:'assets/Cameras/2Canon EOS R6 Mark II.jpg',
        discountPercent:16),

      // Laptops & Computers
      Product(id:'L1', name:'Dell XPS 13 Plus', category:'Laptops & Computers',
        description:'Ultra-slim 13" laptop with Intel Core i7, OLED touch display, and all-day battery.',
        price:1399.99, oldPrice:1799.99,
        imageUrl:'assets/Labtops & computers/Dell XPS 13 Plus.jpg',
        discountPercent:22),
      Product(id:'L2', name:'Dell XPS 13 Plus – Silver', category:'Laptops & Computers',
        description:'Sleek silver edition with touch-sensitive function row and InfinityEdge OLED display.',
        price:1299.99,
        imageUrl:'assets/Labtops & computers/Dell XPS 13 Plus1.jpg'),
      Product(id:'L3', name:'Dell XPS 13 Plus – Lifestyle', category:'Laptops & Computers',
        description:'The lightest XPS ever. Perfect for creators and professionals on the go.',
        price:1249.99, oldPrice:1599.99,
        imageUrl:'assets/Labtops & computers/Dell XPS 13 Plus2.jpg',
        discountPercent:22),

      // SmartPhones
      Product(id:'S1', name:'iPhone 15 Pro Max', category:'SmartPhones',
        description:'Apple\'s most powerful iPhone. A17 Pro chip, titanium design, 5x telephoto zoom.',
        price:1199.99, oldPrice:1399.99,
        imageUrl:'assets/SmartPhones/iphone 15 Pro Max.png',
        discountPercent:14),
      Product(id:'S2', name:'iPhone 15 Pro Max – Graphite', category:'SmartPhones',
        description:'Natural Graphite titanium finish with ProMotion display and always-on screen.',
        price:1149.99,
        imageUrl:'assets/SmartPhones/iphone 15 Pro Max1.png'),
    ];
    _filter();
  }

  void _filter() => setState(() {
    _filtered = _allProducts.where((p) => p.category == _selected).toList();
  });

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final fav  = Provider.of<FavoriteProvider>(context);

    return Scaffold(
      backgroundColor: kBg,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            color: kNavy,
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
              const Icon(Icons.grid_view, color: kOrange, size: 20),
              const SizedBox(width: 6),
              const Text('Categories',
                style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
            ]),
          ),

          // Category tab bar
          Container(
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(children: _categories.map((cat) {
                final sel = _selected == cat['name'];
                return GestureDetector(
                  onTap: () { setState(() => _selected = cat['name'] as String); _filter(); },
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
                        size: 16, color: sel ? kOrange : kNavy.withValues(alpha: 0.5)),
                      const SizedBox(width: 7),
                      Text(cat['short'] as String,
                        style: TextStyle(
                          color: sel ? Colors.white : kNavy,
                          fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                          fontSize: 13)),
                    ]),
                  ),
                );
              }).toList()),
            ),
          ),

          // Product list
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _categoryTitle(),
                const SizedBox(height: 14),
                ..._filtered.map((p) => _productCard(p, fav, cart)),
                if (_filtered.isEmpty)
                  const Center(child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text('No products in this category',
                      style: TextStyle(color: Colors.black45)))),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryTitle() {
    final info = {
      'Audio & Accessories': ('Headphones, Speakers & More', Icons.headphones),
      'Cameras':             ('Mirrorless, DSLR & Accessories', Icons.camera_alt_outlined),
      'Laptops & Computers': ('Ultrabooks & Desktop Powerhouses', Icons.laptop),
      'SmartPhones':         ('Latest Flagship Smartphones', Icons.smartphone),
    };
    final data = info[_selected];
    return Row(children: [
      Icon(data?.$2 ?? Icons.devices, color: kOrange, size: 20),
      const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_selected,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kNavy)),
        Text(data?.$1 ?? '',
          style: TextStyle(color: kNavy.withValues(alpha: 0.5), fontSize: 12)),
      ])),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: kOrange.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12)),
        child: Text('${_filtered.length} items',
          style: const TextStyle(color: kOrange, fontSize: 12, fontWeight: FontWeight.w600))),
    ]);
  }

  Widget _productCard(Product p, FavoriteProvider fav, CartProvider cart) {
    return GestureDetector(
      onTap: () => Navigator.push(context,
        MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: kNavy.withValues(alpha: 0.07), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(p.imageUrl, width: 78, height: 78, fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(width: 78, height: 78, color: kBg,
                child: const Icon(Icons.image, color: kOrange)))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.name,
              style: const TextStyle(fontWeight: FontWeight.bold, color: kNavy, fontSize: 14)),
            const SizedBox(height: 2),
            Text(p.category,
              style: TextStyle(color: kNavy.withValues(alpha: 0.45), fontSize: 11)),
            const SizedBox(height: 5),
            Row(children: [
              Text('\$${p.price.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: kNavy, fontSize: 14)),
              if (p.oldPrice != null) ...[
                const SizedBox(width: 6),
                Text('\$${p.oldPrice!.toStringAsFixed(0)}',
                  style: TextStyle(decoration: TextDecoration.lineThrough,
                    color: kOrange.withValues(alpha: 0.55), fontSize: 11)),
              ],
              if (p.discountPercent != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: kOrange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(5)),
                  child: Text('-${p.discountPercent}%',
                    style: const TextStyle(color: kOrange, fontSize: 10, fontWeight: FontWeight.bold))),
              ],
            ]),
          ])),
          Column(children: [
            IconButton(
              icon: Icon(fav.isFavorite(p) ? Icons.favorite : Icons.favorite_border,
                color: fav.isFavorite(p) ? kOrange : kNavy),
              onPressed: () {
                fav.toggleFavorite(p);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(fav.isFavorite(p) ? 'Added to favorites' : 'Removed from favorites'),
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