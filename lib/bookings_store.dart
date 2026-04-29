import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String id;
  final String airline;
  final String timeFrom;
  final String timeTo;
  final String price;
  final String stops;
  final String cabin;
  final String from;
  final String to;
  final String departDate;
  final String returnDate;
  final int adults;
  final int children;
  final DateTime createdAt;
  final bool paid;
  final String? paymentId; // payment id or null if not paid

  BookingModel({
    required this.id,
    required this.airline,
    required this.timeFrom,
    required this.timeTo,
    required this.price,
    required this.stops,
    required this.cabin,
    required this.from,
    required this.to,
    required this.departDate,
    required this.returnDate,
    required this.adults,
    required this.children,
    DateTime? createdAt,
    this.paid = false,
    this.paymentId,
  }) : createdAt = createdAt ?? DateTime.now();

  int get totalPassengers => adults + children;

  BookingModel copyWithPayment({required bool paid, String? paymentId}) {
    return BookingModel(
      id: id,
      airline: airline,
      timeFrom: timeFrom,
      timeTo: timeTo,
      price: price,
      stops: stops,
      cabin: cabin,
      from: from,
      to: to,
      departDate: departDate,
      returnDate: returnDate,
      adults: adults,
      children: children,
      createdAt: createdAt,
      paid: paid,
      paymentId: paymentId ?? this.paymentId,
    );
  }

  // ---------- Firestore helpers ----------

  Map<String, dynamic> toFirestore(String uid) {
    return {
      'user_id': uid,
      'airline': airline,
      'time_from': timeFrom,
      'time_to': timeTo,
      'price': price,
      'stops': stops,
      'cabin': cabin,
      'from': from,
      'to': to,
      'depart_date': departDate,
      'return_date': returnDate,
      'adults': adults,
      'children': children,
      'paid': paid,
      'payment_id': paymentId,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }

  static BookingModel fromFirestore(String id, Map<String, dynamic> data) {
    final createdRaw = data['created_at'];
    DateTime created;
    if (createdRaw is Timestamp) {
      created = createdRaw.toDate();
    } else if (createdRaw is String) {
      created = DateTime.tryParse(createdRaw) ?? DateTime.now();
    } else {
      created = DateTime.now();
    }

    return BookingModel(
      id: id,
      airline: data['airline'] as String? ?? '',
      timeFrom: data['time_from'] as String? ?? '',
      timeTo: data['time_to'] as String? ?? '',
      price: data['price'] as String? ?? '0',
      stops: data['stops'] as String? ?? '',
      cabin: data['cabin'] as String? ?? '',
      from: data['from'] as String? ?? '',
      to: data['to'] as String? ?? '',
      departDate: data['depart_date'] as String? ?? '',
      returnDate: data['return_date'] as String? ?? '',
      adults: (data['adults'] ?? 1) as int,
      children: (data['children'] ?? 0) as int,
      createdAt: created,
      paid: (data['paid'] as bool?) ?? false,
      paymentId: data['payment_id'] as String?,
    );
  }
}

class BookingsStore {
  static final BookingsStore _instance = BookingsStore._internal();
  factory BookingsStore() => _instance;
  BookingsStore._internal();

  final List<BookingModel> _bookings = [];
  final ValueNotifier<int> refreshTrigger = ValueNotifier<int>(0);

  List<BookingModel> get bookings => List.unmodifiable(_bookings);

  // ------------- ADD BOOKING (local + Firestore) -------------
  Future<void> addBooking(BookingModel b) async {
    _bookings.insert(0, b);
    refreshTrigger.value++;

    try {
      await saveToFirestore(b);
    } catch (e, st) {
      if (kDebugMode) {
        print('❌ saveToFirestore error: $e');
        print(st);
      }
    }
  }

  // ---------- SAVE ONE BOOKING ----------
  Future<void> saveToFirestore(BookingModel b) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (kDebugMode) {
        print("⚠️ User not logged in — skipping Firestore save");
      }
      return;
    }

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('bookings')
        .doc(b.id);

    await docRef.set(b.toFirestore(user.uid), SetOptions(merge: true));
  }

  // ---------- LOAD ALL BOOKINGS ----------
  Future<void> loadFromFirestore() async {
    try {
      if (kDebugMode) {
        print('⬇️ Loading bookings from Firestore...');
      }

      // no user filter for now, just load everything
      final uid = FirebaseAuth.instance.currentUser!.uid;

      final snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('bookings')
          .orderBy('created_at', descending: true)
          .get();

      if (kDebugMode) {
        print('⬇️  Firestore returned ${snap.docs.length} docs');
      }

      final loaded = snap.docs
          .map((d) => BookingModel.fromFirestore(d.id, d.data()))
          .toList();

      _bookings
        ..clear()
        ..addAll(loaded);

      if (kDebugMode) {
        print('✅ Local bookings length: ${_bookings.length}');
      }
    } catch (e, st) {
      if (kDebugMode) {
        print('❌ loadFromFirestore error: $e');
        print(st);
      }
    }

    refreshTrigger.value++;
  }

  // ---------- DELETE ----------
  Future<void> deleteBooking(BookingModel b) async {
    _bookings.removeWhere((x) => x.id == b.id);
    refreshTrigger.value++;

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('bookings')
          .doc(b.id)
          .delete();
    } catch (e, st) {
      if (kDebugMode) {
        print('❌ deleteBooking error: $e');
        print(st);
      }
    }
  }

  void clearLocal() {
    _bookings.clear();
    refreshTrigger.value++;
  }
}

Stream<List<BookingModel>> streamBookings() {
  final uid = FirebaseAuth.instance.currentUser!.uid;

  return FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('bookings')
      .orderBy('created_at', descending: true)
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => BookingModel.fromFirestore(d.id, d.data()))
          .toList());
}
