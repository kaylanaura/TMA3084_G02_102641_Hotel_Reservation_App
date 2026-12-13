import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/ai_page.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';
import 'package:hotel_reservation_app/room_type.dart';
import 'package:hotel_reservation_app/validators.dart';
import 'package:material_ui/material_ui.dart';

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> book(
  WidgetTester tester,
  Future<void> Function(Map<String, Object>) onReserve,
) async {
  await tester.pumpWidget(
    MaterialApp(home: BookingFormPage(onReserve: onReserve)),
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Guest name'),
    'Aina',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Phone number'),
    '0123456789',
  );
  await tapText(tester, 'Choose check-in date');
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
  await tapText(tester, 'I accept the hotel policy');
  await tapText(tester, 'Reserve');
}

Future<void> ask(
  WidgetTester tester,
  Future<String> Function(String) reply,
  String question,
) async {
  await tester.pumpWidget(MaterialApp(home: AiPage(ask: reply)));
  await tester.enterText(find.byType(TextField), question);
  await tester.tap(find.text('Ask'));
  await tester.pumpAndSettle();
}

void main() {
  for (final name in ['', '  ', 'A', 'Al']) {
    test('rejects name "$name"', () => expect(validateName(name), isNotNull));
  }
  for (final name in ['Ali', 'Siti Aminah']) {
    test('accepts name "$name"', () => expect(validateName(name), isNull));
  }
  for (final phone in ['', '12345', '012345678901', '01234abcde']) {
    test(
      'rejects phone "$phone"',
      () => expect(validatePhone(phone), isNotNull),
    );
  }
  for (final phone in ['0123456789', '01123456789']) {
    test('accepts phone "$phone"', () => expect(validatePhone(phone), isNull));
  }
  for (final email in ['', 'ali', 'ali@', 'ali@mail']) {
    test(
      'rejects email "$email"',
      () => expect(validateEmail(email), isNotNull),
    );
  }
  test('accepts a valid email', () {
    expect(validateEmail('ali@mail.com'), isNull);
  });
  for (final preference in RoomPreference.values) {
    test('expands only the ${preference.name} room', () {
      final open = buildRooms(preference).where((r) => r.isExpanded);
      expect(open.single.preference, preference);
    });
  }

  testWidgets('sends the booking to be saved', (tester) async {
    Map<String, Object>? saved;
    await book(tester, (booking) async => saved = booking);
    expect(saved?['guest'], 'Aina');
    expect(saved?['guests'], 2);
  });

  testWidgets('shows a message when saving fails', (tester) async {
    await book(tester, (_) async => throw Exception('offline'));
    expect(find.text('Could not save. Please try again.'), findsOneWidget);
  });

  testWidgets('assistant shows the answer', (tester) async {
    await ask(tester, (_) async => 'Bring a charger', 'What to pack?');
    expect(find.text('Bring a charger'), findsOneWidget);
  });

  testWidgets('assistant shows a friendly error', (tester) async {
    await ask(tester, (_) async => throw Exception('down'), 'Hello');
    expect(
      find.text('The assistant is unavailable. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('assistant ignores an empty question', (tester) async {
    var calls = 0;
    await ask(tester, (_) async => '${calls++}', '   ');
    expect(calls, 0);
  });
}
