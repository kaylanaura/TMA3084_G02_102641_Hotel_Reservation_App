import 'package:material_ui/material_ui.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'ai_page.dart';
import 'auth_page.dart';
import 'booking_form_page.dart';
import 'firebase_options.dart'; import 'package:firebase_app_check/firebase_app_check.dart';
import 'hotel_data.dart'; import 'map_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  const token = String.fromEnvironment('APP_CHECK_TOKEN'); await FirebaseAppCheck.instance.activate(providerWeb: WebDebugProvider(debugToken: token), providerAndroid: const AndroidDebugProvider(debugToken: token)); runApp(const HotelApp());
}

class HotelApp extends StatelessWidget {
  const HotelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel Reservation App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        scaffoldBackgroundColor: const Color(0xFFF1F8F7),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.data == null) return const AuthPage();
          return BookingFormPage(
            onReserve: saveReservation,
            actions: [ const MapButton(),
              IconButton(
                tooltip: 'Ask AI',
                icon: const Icon(Icons.smart_toy),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const AiPage()),
                ),
              ),
              IconButton(
                tooltip: 'Log out',
                icon: const Icon(Icons.logout),
                onPressed: FirebaseAuth.instance.signOut,
              ),
            ],
          );
        },
      ),
    );
  }
}


