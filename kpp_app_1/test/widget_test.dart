import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kpp_app_1/screens/register_screen.dart';
import 'package:kpp_app_1/screens/profile_screen.dart';

void main() {
  testWidgets('Registration screen displays expected title', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: RegisterScreen()),
    );
    expect(find.text('Створіть акаунт'), findsOneWidget);
    expect(find.text('Job Tracker'), findsOneWidget);
  });

  testWidgets('Profile screen displays user details', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: ProfileScreen()),
    );

    expect(find.text('Христина Гречко'), findsOneWidget);
    expect(find.text('Product Designer · Київ'), findsOneWidget);
  });
}
