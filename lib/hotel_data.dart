import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Sample hotels. Replace with real names and coordinates for Part B.
const sampleHotels = {
  'h1': {'name': 'Sample Hotel A', 'latitude': 1.4650, 'longitude': 110.4270},
  'h2': {'name': 'Sample Hotel B', 'latitude': 1.4580, 'longitude': 110.4200},
};

Future<void> saveReservation(Map<String, Object> booking) async {
  final db = FirebaseFirestore.instance;
  for (final hotel in sampleHotels.entries) {
    await db.collection('hotels').doc(hotel.key).set(hotel.value);
  }
  await db.collection('reservations').add({
    ...booking,
    'userId': FirebaseAuth.instance.currentUser!.uid,
    'createdAt': FieldValue.serverTimestamp(),
  });
}
