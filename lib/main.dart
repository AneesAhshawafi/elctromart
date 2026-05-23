import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/cart_provider.dart';
import 'providers/favorite_provider.dart';
import 'services/auth_service.dart';
import 'services/product_service.dart';
import 'screens/home_screen.dart';
import 'screens/category_screen.dart';
import 'screens/favorite_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/auth/verify_email_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'repositories/theme_repository.dart';
import 'providers/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  final themeRepository = ThemeRepository(prefs);

  // ── Firebase initialization ────────────────────────────────────────────────
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // ── Seed Firestore (Exercise 2) ───────────────────────────────────────────
  await ProductService().seedProductsToFirestore();

  runApp(MyApp(themeRepository: themeRepository));
}

class MyApp extends StatelessWidget {
  final ThemeRepository themeRepository;
  const MyApp({super.key, required this.themeRepository});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Auth service — available to every screen in the tree.
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProxyProvider<AuthService, CartProvider>(
          create: (_) => CartProvider(),
          update: (_, auth, cart) {
            cart?.updateUserId(auth.currentUser?.uid);
            return cart!;
          },
        ),
        ChangeNotifierProxyProvider<AuthService, FavoriteProvider>(
          create: (_) => FavoriteProvider(),
          update: (_, auth, favorite) {
            favorite?.updateUserId(auth.currentUser?.uid);
            return favorite!;
          },
        ),
        ChangeNotifierProvider(create: (_) => ThemeProvider(themeRepository)),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'ElectroMart',
            themeMode: themeProvider.themeMode,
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
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: const Color(0xFF121212), // Dark gray/black
              primaryColor: const Color(0xFF1E2A38), // Slightly lighter navy for components
              colorScheme: const ColorScheme.dark(
                primary: Color(0xFF1A3A5C), // Lighter navy
                secondary: Color(0xFFF04E23), // Keep orange accent
                surface: Color(0xFF1E1E1E), // Component surfaces
              ),
              bottomNavigationBarTheme: const BottomNavigationBarThemeData(
                backgroundColor: Color(0xFF1E2A38),
                selectedItemColor: Color(0xFFF04E23),
                unselectedItemColor: Colors.white54,
              ),
            ),
            debugShowCheckedModeBanner: false,
            // Named route used by VerifyEmailScreen's "Back to Login" button.
            initialRoute: '/',
            routes: {'/': (_) => const _AuthGate()},
          );
        },
      ),
    );
  }
}

// ── Auth Gate ──────────────────────────────────────────────────────────────────

/// Listens to [FirebaseAuth.authStateChanges] and renders the correct
/// screen without any manual navigation from main().
///
/// State machine:
///   null user          → [WelcomeScreen]
///   user, not verified → [VerifyEmailScreen]
///   user, verified     → [MainScreen]
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // ── Still connecting to Firebase ────────────────────────────────────
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFFF04E23)),
            ),
          );
        }

        final user = snapshot.data;

        // ── Not signed in → Welcome ─────────────────────────────────────────
        if (user == null) {
          return const WelcomeScreen();
        }

        // ── Signed in but email not verified → Verify gate ──────────────────
        // Google Sign-In users have emailVerified = true by default.
        if (!user.emailVerified) {
          return const VerifyEmailScreen();
        }

        // ── Signed in AND verified → Main app ───────────────────────────────
        return const MainScreen();
      },
    );
  }
}

// ── Main Screen (bottom nav shell) ────────────────────────────────────────────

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
          boxShadow: [
            BoxShadow(color: Colors.black26, blurRadius: 12,
              offset: Offset(0, -3))
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: const Color(0xFFF04E23),
          unselectedItemColor: Colors.white54,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold, fontSize: 11),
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
              icon: _badge(Icons.favorite_border,
                favoriteProvider.favoriteCount),
              activeIcon: _badge(Icons.favorite,
                favoriteProvider.favoriteCount),
              label: 'Wishlist'),
            BottomNavigationBarItem(
              icon: _badge(Icons.shopping_bag_outlined,
                cartProvider.totalItems),
              activeIcon: _badge(Icons.shopping_bag,
                cartProvider.totalItems),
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
                color: Colors.white, fontSize: 10,
                fontWeight: FontWeight.bold),
              textAlign: TextAlign.center),
          )),
    ]);
  }
}