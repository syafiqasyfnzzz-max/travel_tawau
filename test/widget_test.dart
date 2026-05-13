import 'package:flutter_test/flutter_test.dart';
import 'package:travel_tawau/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const TravelTawauApp());
    await tester.pump();

    // Verify the splash screen shows the app name
    expect(find.text('TravelTawau'), findsOneWidget);
  });
}
