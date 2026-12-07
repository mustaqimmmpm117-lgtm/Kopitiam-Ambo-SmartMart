import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';

void main() {
  testWidgets('SmartMartApp renders main title', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartMartApp());
    expect(find.text('KOPITIAM AMBO'), findsOneWidget);
  });
}

