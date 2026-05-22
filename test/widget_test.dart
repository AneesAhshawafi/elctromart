import 'package:flutter_test/flutter_test.dart';
import 'package:elctromart/main.dart';

void main() {
  testWidgets('App launches and shows bottom navigation bar',
      (WidgetTester tester) async {
    // Build the app.
    await tester.pumpWidget(
      const MyApp(),
    );

    // Verify the bottom nav bar items are present.
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Wishlist'), findsOneWidget);
    expect(find.text('Cart'), findsOneWidget);
  });
}
