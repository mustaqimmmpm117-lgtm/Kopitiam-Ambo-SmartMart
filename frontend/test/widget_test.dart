import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';

void main() {
  setUpAll(() {
    HttpOverrides.global = null;
  });

  testWidgets('Kopitiam Ambo AuthPage renders login and signup options', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartMartApp());
    expect(find.text('KOPITIAM AMBO'), findsOneWidget);
    expect(find.text('Log Masuk'), findsOneWidget);
    expect(find.text('Daftar Customer'), findsOneWidget);
  });
}
