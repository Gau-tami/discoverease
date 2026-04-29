import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/destination.dart';

class DestinationsStore {
  Stream<List<Destination>> streamDestinations() {
    return FirebaseFirestore.instance
        .collection('destinations')
        .orderBy('rating', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => Destination.fromFirestore(d.id, d.data()))
              .toList(),
        );
  }
}
