import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:elctromart/main.dart';
import 'package:elctromart/repositories/theme_repository.dart';
import 'package:elctromart/providers/theme_provider.dart';
import 'package:elctromart/providers/cart_provider.dart';
import 'package:elctromart/providers/favorite_provider.dart';
import 'package:elctromart/services/auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await Firebase.initializeApp();
  });

  testWidgets('App launches and shows bottom navigation bar',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final themeRepository = ThemeRepository(prefs);

    // Build the app with MainScreen directly to test the navigation bar.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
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
              themeMode: themeProvider.themeMode,
              home: const MainScreen(),
            );
          },
        ),
      ),
    );

    // Verify the bottom nav bar items are present.
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Wishlist'), findsOneWidget);
    expect(find.text('Cart'), findsOneWidget);
  });
}
