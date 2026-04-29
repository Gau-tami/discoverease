import 'package:cloud_firestore/cloud_firestore.dart';

class TripModel {
  final String id;
  final String userId;
  final String title;
  final String destination;
  final String currency;
  final DateTime startDate;
  final DateTime endDate;
  final String notes;
  final DateTime createdAt;

  TripModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.destination,
    required this.currency,
    required this.startDate,
    required this.endDate,
    required this.notes,
    required this.createdAt,
  });

  /// Convert Trip → Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'user_id': userId,
      'title': title,
      'destination': destination,
      'start_date': Timestamp.fromDate(startDate),
      'end_date': Timestamp.fromDate(endDate),
      'notes': notes,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }

  /// Convert Firestore → Trip
  factory TripModel.fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    return TripModel(
      id: id,
      userId: data['user_id'] ?? '',
      title: data['title'] ?? '',
      destination: data['destination'] ?? '',
       currency: data['currency'] ?? 'USD',
      startDate: (data['start_date'] as Timestamp).toDate(),
      endDate: (data['end_date'] as Timestamp).toDate(),
      notes: data['notes'] ?? '',
      createdAt: (data['created_at'] as Timestamp).toDate(),
    );
  }
}
