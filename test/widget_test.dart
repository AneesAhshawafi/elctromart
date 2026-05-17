import 'package:flutter_test/flutter_test.dart';
import 'package:elctromart/main.dart';
import 'package:elctromart/providers/favorite_provider.dart';

void main() {
  testWidgets('App launches and shows bottom navigation bar',
      (WidgetTester tester) async {
    // Build the app with a fresh (empty) FavoriteProvider.
    await tester.pumpWidget(
      MyApp(favoriteProvider: FavoriteProvider()),
    );

    // Verify the bottom nav bar items are present.
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Wishlist'), findsOneWidget);
    expect(find.text('Cart'), findsOneWidget);
  });
}
