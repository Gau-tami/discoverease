import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// ------------------------------------------------------------

/// ------------------------------------------------------------
/// Represents a single expense inside a trip
/// Stored at:
/// users/{uid}/trips/{tripId}/expenses/{expenseId}
///
class ExpenseModel {
  final String id;
  final String title;
  final String category;
  final double amount;
  final DateTime date;
  final String note;

  ExpenseModel({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    required this.note,
  });

  /// Create a modified copy of this expense
  ExpenseModel copyWith({
    String? id,
    String? title,
    String? category,
    double? amount,
    DateTime? date,
    String? note,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  /// Convert Expense → Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'category': category,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'note': note,
      'created_at': Timestamp.now(),
    };
  }

  /// Convert Firestore → Expense
  static ExpenseModel fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    return ExpenseModel(
      id: id,
      title: data['title'] ?? '',
      category: data['category'] ?? '',
      amount: (data['amount'] as num?)?.toDouble() ?? 0,
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      note: data['note'] ?? '',
    );
  }
}

/// ------------------------------------------------------------
/// EXPENSES STORE (Firestore-backed)
/// ------------------------------------------------------------
/// Handles CRUD for expenses inside a trip
///
class ExpensesStore {
  static final ExpensesStore _instance = ExpensesStore._internal();
  factory ExpensesStore() => _instance;
  ExpensesStore._internal();

  /// ------------------ Helpers ------------------

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> _expenseRef(String tripId) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .collection('trips')
        .doc(tripId)
        .collection('expenses');
  }

  /// ------------------ CREATE ------------------
  Future<void> addExpense({
    required String tripId,
    required ExpenseModel expense,
  }) async {
    await _expenseRef(tripId).doc(expense.id).set(
          expense.toFirestore(),
        );
  }

  /// ------------------ READ (STREAM) ------------------
  Stream<List<ExpenseModel>> streamExpenses(String tripId) {
    return _expenseRef(tripId)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(
                (d) => ExpenseModel.fromFirestore(d.id, d.data()),
              )
              .toList(),
        );
  }

  /// ------------------ UPDATE ------------------
  Future<void> updateExpense({
    required String tripId,
    required ExpenseModel expense,
  }) async {
    await _expenseRef(tripId).doc(expense.id).update(
          expense.toFirestore(),
        );
  }

  /// ------------------ DELETE ------------------
  Future<void> deleteExpense({
    required String tripId,
    required String expenseId,
  }) async {
    await _expenseRef(tripId).doc(expenseId).delete();
  }
}
