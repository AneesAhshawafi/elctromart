import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/cart_provider.dart';
import 'providers/favorite_provider.dart';
import 'screens/home_screen.dart';
import 'screens/category_screen.dart';
import 'screens/favorite_screen.dart';
import 'screens/cart_screen.dart';

/// ── Exercise 2: App Startup ─────────────────────────────────────────────────
///
/// [main] is made async so we can await [FavoriteProvider.loadFavorites()]
/// before the first frame is rendered. This ensures previously favourited
/// items already show the active heart icon when the app opens.
Future<void> main() async {
  // Required before any async work in main().
  WidgetsFlutterBinding.ensureInitialized();

  // Pre-load favorites from disk so the UI is in sync on first build.
  final favoriteProvider = FavoriteProvider();
  await favoriteProvider.loadFavorites();

  runApp(MyApp(favoriteProvider: favoriteProvider));
}

class MyApp extends StatelessWidget {
  final FavoriteProvider favoriteProvider;
  const MyApp({super.key, required this.favoriteProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        // Reuse the pre-loaded provider instance instead of creating a new one.
        ChangeNotifierProvider.value(value: favoriteProvider),
      ],
      child: MaterialApp(
        title: 'ElectroMart',
        theme: ThemeData(
          brightness: Brightness.light,
          scaffoldBackgroundColor: const Color(0xFFF4F5F7),
          primaryColor: const Color(0xFF0C1E35),
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF0C1E35),
            secondary: Color(0xFFF04E23),
            surface: Color(0xFFF4F5F7),
          ),
        ),
        debugShowCheckedModeBanner: false,
        home: const MainScreen(),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const CategoryScreen(),
    const FavoriteScreen(),
    const CartScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final cartProvider     = Provider.of<CartProvider>(context);
    final favoriteProvider = Provider.of<FavoriteProvider>(context);

    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0C1E35),
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, -3))],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: const Color(0xFFF04E23),
          unselectedItemColor: Colors.white54,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home'),
            const BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_outlined),
              activeIcon: Icon(Icons.grid_view),
              label: 'Categories'),
            BottomNavigationBarItem(
              icon: _badge(Icons.favorite_border, favoriteProvider.favoriteCount),
              activeIcon: _badge(Icons.favorite, favoriteProvider.favoriteCount),
              label: 'Wishlist'),
            BottomNavigationBarItem(
              icon: _badge(Icons.shopping_bag_outlined, cartProvider.totalItems),
              activeIcon: _badge(Icons.shopping_bag, cartProvider.totalItems),
              label: 'Cart'),
          ],
        ),
      ),
    );
  }

  Widget _badge(IconData icon, int count) {
    return Stack(clipBehavior: Clip.none, children: [
      Icon(icon),
      if (count > 0)
        Positioned(
          right: -8, top: -8,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: Color(0xFFF04E23), shape: BoxShape.circle),
            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
            child: Text(count.toString(),
              style: const TextStyle(
                color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center),
          )),
    ]);
  }
}