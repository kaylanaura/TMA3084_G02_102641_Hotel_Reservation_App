import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pumpForm(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MaterialApp(home: BookingFormPage()));
}

void main() {
  testWidgets('header banner fades in and shows its title', (tester) async {
    await pumpForm(tester);
    await tester.pumpAndSettle();

    expect(find.text('Your perfect stay awaits'), findsOneWidget);
  });

  testWidgets('breakfast tile switches on when tapped', (tester) async {
    await pumpForm(tester);

    final tile = find.byType(SwitchListTile);
    expect(tester.widget<SwitchListTile>(tile).value, isFalse);

    await tester.tap(tile);
    await tester.pumpAndSettle();

    expect(tester.widget<SwitchListTile>(tile).value, isTrue);
  });
}
