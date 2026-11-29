// REQ-12 acceptance tests AC1 to AC5.
// Started from the Gemini draft (docs/ai_draft_booking_form_test.txt)
// and fixed by hand so that every test matches the real app.
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pumpBookingForm(WidgetTester tester) async {
  // Fix 5: a tall test screen, so the Reserve button is on screen.
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MaterialApp(home: BookingFormPage()));
}

void main() {
  // Fix 2: labels copied from the real form.
  Finder nameField() => find.widgetWithText(TextFormField, 'Guest name');
  Finder phoneField() => find.widgetWithText(TextFormField, 'Phone number');
  // Fix 3: the date is chosen with a button, not a TextFormField.
  Finder checkInButton() => find.text('Choose check-in date');
  Finder policyCheckbox() => find.byType(CheckboxListTile);
  // Fix 4: the Reserve button is a FilledButton, not an ElevatedButton.
  Finder reserveButton() => find.widgetWithText(FilledButton, 'Reserve');

  group('REQ-12 Reserve a room', () {
    testWidgets(
      'AC1: Given empty fields, tapping Reserve shows errors for name, phone, check-in date, and policy',
      (WidgetTester tester) async {
        await pumpBookingForm(tester);

        await tester.tap(reserveButton());
        await tester.pumpAndSettle();

        // Fix 6: the exact messages from validators.dart.
        expect(find.text('Please enter your name'), findsOneWidget);
        expect(find.text('Please enter your phone number'), findsOneWidget);
        expect(find.text('Choose a check-in date'), findsOneWidget);
        expect(find.text('Please accept the hotel policy'), findsOneWidget);
      },
    );

    testWidgets(
      'AC2: Given a phone number with fewer than 10 digits, tapping Reserve shows digit validation error',
      (WidgetTester tester) async {
        await pumpBookingForm(tester);

        await tester.enterText(phoneField(), '123456789');
        await tester.tap(reserveButton());
        await tester.pumpAndSettle();

        expect(
          find.text('Use 10 or 11 digits, numbers only'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'AC3: Given a name with fewer than 3 characters, tapping Reserve shows length validation error',
      (WidgetTester tester) async {
        await pumpBookingForm(tester);

        await tester.enterText(nameField(), 'Jo');
        await tester.tap(reserveButton());
        await tester.pumpAndSettle();

        expect(
          find.text('Name must have at least 3 characters'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'AC4: Given valid name, phone, check-in date, and accepted policy, tapping Reserve opens Choose Your Room',
      (WidgetTester tester) async {
        await pumpBookingForm(tester);

        await tester.enterText(nameField(), 'Alice Tan');
        await tester.enterText(phoneField(), '0123456789');

        // Select check-in date via the date picker dialog.
        await tester.tap(checkInButton());
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        // Accept policy.
        await tester.tap(policyCheckbox());
        await tester.pumpAndSettle();

        await tester.tap(reserveButton());
        await tester.pumpAndSettle();

        expect(find.text('Choose Your Room'), findsOneWidget);
      },
    );

    testWidgets(
      'AC5: Given an error under the name field, typing a valid name clears the error',
      (WidgetTester tester) async {
        await pumpBookingForm(tester);

        // Trigger the name validation error first.
        await tester.enterText(nameField(), 'Jo');
        await tester.tap(reserveButton());
        await tester.pumpAndSettle();

        expect(
          find.text('Name must have at least 3 characters'),
          findsOneWidget,
        );

        // Enter a valid name and verify the error disappears.
        await tester.enterText(nameField(), 'John Doe');
        await tester.pumpAndSettle();

        expect(
          find.text('Name must have at least 3 characters'),
          findsNothing,
        );
      },
    );
  });
}
