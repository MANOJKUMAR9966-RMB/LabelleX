import 'package:flutter_test/flutter_test.dart';

import 'package:customer_app/main.dart';

void main() {
  testWidgets(
    'Metrify customer application loads correctly',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MetrifyApp(
          isLoggedIn: false,
        ),
      );

      expect(
        find.text('METRIFY'),
        findsOneWidget,
      );

      expect(
        find.text('Verify with confidence.'),
        findsOneWidget,
      );

      expect(
        find.text('Customer login'),
        findsOneWidget,
      );

      expect(
        find.text('Email address'),
        findsOneWidget,
      );

      expect(
        find.text('Password'),
        findsOneWidget,
      );

      expect(
        find.text('SIGN IN'),
        findsOneWidget,
      );

      expect(
        find.text('CREATE CUSTOMER ACCOUNT'),
        findsOneWidget,
      );
    },
  );
}