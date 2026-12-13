import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows the maximum number of guests', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: BookingFormPage()));
    await tester.pumpAndSettle();

    expect(find.text('Maximum 6 guests'), findsOneWidget);
  });
}
