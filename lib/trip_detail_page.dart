import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'theme.dart';
import 'models/trip_model.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class TripDetailPage extends StatefulWidget {
  final TripModel trip;

  const TripDetailPage({
    super.key,
    required this.trip,
  });

  @override
  State<TripDetailPage> createState() => _TripDetailPageState();
}

class _TripDetailPageState extends State<TripDetailPage> {
  String _formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

  String _getTripStatus(DateTime start, DateTime end) {
    final now = DateTime.now();

    if (now.isBefore(start)) return 'Upcoming';
    if (now.isAfter(end)) return 'Completed';
    return 'Ongoing';
  }

  int _durationDays(DateTime start, DateTime end) {
    return end.difference(start).inDays + 1;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.trip.title),
          actions: [
            IconButton(
              icon: const Icon(Icons.picture_as_pdf_outlined),
              onPressed: _exportTripPdf,
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _showEditTripDialog(context),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmDeleteTrip(context),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: "Activities"),
              Tab(text: "Expenses"),
            ],
          ),
        ),
        body: Column(
          children: [
            _tripHeaderCard(), // NEW header
            Expanded(
              child: TabBarView(
                children: [
                  _activitiesTab(),
                  _expensesTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // HEADER CARD
  // =========================================================

  Widget _tripHeaderCard() {
    final dateRange =
        '${_formatDate(widget.trip.startDate)} - ${_formatDate(widget.trip.endDate)}';

    final status = _getTripStatus(widget.trip.startDate, widget.trip.endDate);

    final duration = _durationDays(widget.trip.startDate, widget.trip.endDate);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.smallCard),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.trip.title, style: AppTextStyles.headingM),
          const SizedBox(height: 6),
          Text(widget.trip.destination, style: AppTextStyles.bodyM),
          const SizedBox(height: 8),
          Row(
            children: [
              _StatusBadge(status: status),
              const SizedBox(width: 8),
              _DurationBadge(days: duration),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '📅 $dateRange',
            style: AppTextStyles.bodyM.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // ACTIVITIES TAB
  // =========================================================

  Widget _activitiesTab() {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          //add activity button
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text("Add Activity"),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textOnDark,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.smallCard),
                ),
              ),
              onPressed: _showAddActivityDialog,
            ),
          ),

          const SizedBox(height: 20),

          //activities list
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .collection('trips')
                  .doc(widget.trip.id)
                  .collection('activities')
                  .orderBy('order')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadii.smallCard),
                      border: Border.all(color: AppColors.borderSoft),
                    ),
                    child: Text(
                      "No activities yet. Add your first activity!",
                      style: AppTextStyles.bodyM,
                    ),
                  );
                }

                final docs = snapshot.data!.docs;

                return ReorderableListView.builder(
                  itemCount: docs.length,
                  onReorder: (oldIndex, newIndex) async {
                    if (newIndex > oldIndex) newIndex--;

                    // Update local list order
                    final updatedDocs = List.from(docs);
                    final item = updatedDocs.removeAt(oldIndex);
                    updatedDocs.insert(newIndex, item);

                    // Update Firestore order field
                    for (int i = 0; i < updatedDocs.length; i++) {
                      await updatedDocs[i].reference.update({
                        'order': i,
                      });
                    }
                  },
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;

                    return _activityCard(
                      key: ValueKey(doc.id),
                      docId: doc.id,
                      title: data['title'] ?? '',
                      description: data['description'] ?? '',
                      time: data['time'] ?? '',
                      cost: (data['cost'] ?? 0).toDouble(),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
  // =========================================================
  // EXPENSES TAB
  // =========================================================

  Widget _expensesTab() {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('trips')
            .doc(widget.trip.id)
            .collection('expenses')
            .orderBy("createdAt", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          double total = 0;
          final Map<String, double> categoryTotals = {};

          final docs = snapshot.data?.docs ?? [];

          for (final doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            final amount = (data['amount'] ?? 0).toDouble();
            final category = (data['category'] ?? "Other").toString();

            total += amount;

            categoryTotals.update(
              category,
              (value) => value + amount,
              ifAbsent: () => amount,
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// HEADER ROW
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Expenses", style: AppTextStyles.headingL),
                      const SizedBox(height: 4),
                      Text(
                        "Total: \$ ${total.toStringAsFixed(2)}",
                        style: AppTextStyles.bodyM,
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text("Add Expense"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.textOnDark,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.smallCard),
                      ),
                    ),
                    onPressed: _showAddExpenseDialog,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              /// EXPENSE LIST
              if (docs.isNotEmpty)
                Expanded(
                  child: ListView(
                    children: [
                      ...docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;

                        return _expenseItemCard(
                          docId: doc.id,
                          category: data['category'] ?? "Other",
                          description: data['description'] ?? "",
                          amount: (data['amount'] ?? 0).toDouble(),
                          date: (data['date'] as Timestamp?)?.toDate(),
                        );
                      }),
                      const SizedBox(height: 12),
                      _categoryBreakdownCard(categoryTotals),
                    ],
                  ),
                ),

              /// EMPTY STATE
              if (docs.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadii.smallCard),
                    border: Border.all(color: AppColors.borderSoft),
                  ),
                  child: Center(
                    child: Text(
                      "No expenses tracked yet.",
                      style: AppTextStyles.bodyM,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _activityCard({
    required Key key,
    required String docId,
    required String title,
    required String description,
    required String time,
    required double cost,
  }) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Container(
      key: key,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.smallCard),
        boxShadow: AppShadows.soft,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle
          const Icon(Icons.drag_indicator),

          const SizedBox(width: 12),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.headingM),
                const SizedBox(height: 4),
                Text(time, style: AppTextStyles.bodyM),
                const SizedBox(height: 4),
                if (description.isNotEmpty)
                  Text(description, style: AppTextStyles.bodyM),
                const SizedBox(height: 4),
                Text(
                  "Cost: \$ ${cost.toStringAsFixed(1)}",
                  style: AppTextStyles.bodyM.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // Delete Icon
          IconButton(
            icon: const Icon(Icons.delete_outline),
            color: AppColors.error,
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .collection('trips')
                  .doc(widget.trip.id)
                  .collection('activities')
                  .doc(docId)
                  .delete();
            },
          ),
        ],
      ),
    );
  }

  Widget _expenseItemCard({
    required String docId,
    required String category,
    required String description,
    required double amount,
    required DateTime? date,
  }) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.smallCard),
        boxShadow: AppShadows.soft,
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// LEFT SIDE
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    /// CATEGORY CHIP
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Text(
                        category,
                        style: AppTextStyles.label
                            .copyWith(color: AppColors.textPrimary),
                      ),
                    ),

                    const SizedBox(width: 10),

                    /// DATE
                    if (date != null)
                      Text(
                        "${date.day}/${date.month}/${date.year}",
                        style: AppTextStyles.bodyM,
                      ),
                  ],
                ),

                const SizedBox(height: 8),

                /// DESCRIPTION
                if (description.isNotEmpty)
                  Text(description, style: AppTextStyles.bodyM),
              ],
            ),
          ),

          /// RIGHT SIDE
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "\$ ${amount.toStringAsFixed(2)}",
                style: AppTextStyles.bodyM.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                color: AppColors.error,
                onPressed: () async {
                  await FirebaseFirestore.instance
                      .collection("users")
                      .doc(uid)
                      .collection("trips")
                      .doc(widget.trip.id)
                      .collection("expenses")
                      .doc(docId)
                      .delete();
                },
              )
            ],
          )
        ],
      ),
    );
  }

  // =========================================================
  // DELETE TRIP
  // =========================================================

  Future<void> _confirmDeleteTrip(BuildContext context) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Trip'),
        content: const Text(
          'Are you sure you want to delete this trip?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.textOnDark,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final tripRef = FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('trips')
          .doc(widget.trip.id);

      final expenses = await tripRef.collection('expenses').get();

      for (final doc in expenses.docs) {
        await doc.reference.delete();
      }

      await tripRef.delete();

      Navigator.pop(context);
    }
  }

  Future<void> _showEditTripDialog(BuildContext context) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final titleController = TextEditingController(text: widget.trip.title);

    DateTime startDate = widget.trip.startDate;
    DateTime endDate = widget.trip.endDate;
    String selectedDestination = widget.trip.destination;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: const Text('Edit Trip'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Trip Title
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Trip Title',
                      hintText: 'Enter trip name',
                    ),
                  ),
                  const SizedBox(height: 16),

                  /// Destination Dropdown
                  FutureBuilder<QuerySnapshot>(
                    future: FirebaseFirestore.instance
                        .collection('destinations')
                        .get(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const CircularProgressIndicator();
                      }

                      final docs = snapshot.data!.docs;

                      final destinations =
                          docs.map((doc) => doc['name'] as String).toList();

                      return DropdownButtonFormField<String>(
                        value: selectedDestination,
                        decoration: const InputDecoration(
                          labelText: 'Destination',
                        ),
                        items: destinations
                            .map((d) => DropdownMenuItem(
                                  value: d,
                                  child: Text(d),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() {
                              selectedDestination = value;
                            });
                          }
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // Start Date
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Start Date'),
                    subtitle: Text(_formatDate(startDate)),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: startDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setDialogState(() => startDate = picked);
                      }
                    },
                  ),

                  // End Date
                  ListTile(
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: const Text('End Date'),
                    subtitle: Text(_formatDate(endDate)),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: endDate,
                        firstDate: startDate,
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setDialogState(() => endDate = picked);
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  // Get selected destination document
                  final destQuery = await FirebaseFirestore.instance
                      .collection('destinations')
                      .where('name', isEqualTo: selectedDestination)
                      .limit(1)
                      .get();

                  if (destQuery.docs.isEmpty) {
                    return;
                  }

                  final currency = destQuery.docs.first['currency'] ?? 'USD';

                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(uid)
                      .collection('trips')
                      .doc(widget.trip.id)
                      .update({
                    'title': titleController.text.trim(),
                    'destination': selectedDestination,
                    'currency': currency,
                    'start_date': Timestamp.fromDate(startDate),
                    'end_date': Timestamp.fromDate(endDate),
                  });

                  final updatedTrip = TripModel(
                    id: widget.trip.id,
                    userId: widget.trip.userId,
                    title: titleController.text.trim(),
                    destination: selectedDestination,
                    currency: currency,
                    startDate: startDate,
                    endDate: endDate,
                    notes: widget.trip.notes,
                    createdAt: widget.trip.createdAt,
                  );

                  Navigator.pop(ctx);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TripDetailPage(trip: updatedTrip),
                    ),
                  );
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showAddActivityDialog() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final titleController = TextEditingController();
    final descController = TextEditingController();
    final costController = TextEditingController();

    TimeOfDay? selectedTime;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppRadii.largeCard),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Close Button
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ),

                    // Title
                    Center(
                      child: Column(
                        children: [
                          Text(
                            "Add Activity",
                            style: AppTextStyles.headingL,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Plan an activity for your trip",
                            style: AppTextStyles.bodyM.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Activity Title
                    Text("Activity Title *", style: AppTextStyles.label),
                    const SizedBox(height: 6),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        hintText: "e.g., Visit Eiffel Tower",
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Time Picker
                    Text("Time *", style: AppTextStyles.label),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: ctx,
                          initialTime: TimeOfDay.now(),
                        );
                        if (picked != null) {
                          setModalState(() {
                            selectedTime = picked;
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 14),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.borderSoft),
                          borderRadius:
                              BorderRadius.circular(AppRadii.smallCard),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              selectedTime == null
                                  ? "--:--"
                                  : selectedTime!.format(ctx),
                              style: AppTextStyles.bodyM,
                            ),
                            Icon(Icons.access_time,
                                color: AppColors.textSecondary),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Description
                    Text("Description", style: AppTextStyles.label),
                    const SizedBox(height: 6),
                    TextField(
                      controller: descController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: "Details about the activity",
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Estimated Cost
                    Text("Estimated Cost", style: AppTextStyles.label),
                    const SizedBox(height: 6),
                    TextField(
                      controller: costController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: "0.00",
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Add Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.textOnDark,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadii.smallCard),
                          ),
                        ),
                        onPressed: () async {
                          if (titleController.text.trim().isEmpty ||
                              selectedTime == null) {
                            return;
                          }

                          final activitiesRef = FirebaseFirestore.instance
                              .collection('users')
                              .doc(uid)
                              .collection('trips')
                              .doc(widget.trip.id)
                              .collection('activities');

                          final existing = await activitiesRef.get();

                          final newOrder = existing.docs.length;

                          await activitiesRef.add({
                            'title': titleController.text.trim(),
                            'description': descController.text.trim(),
                            'cost': double.tryParse(costController.text) ?? 0,
                            'time': selectedTime!.format(ctx),
                            'order': newOrder,
                            'created_at': Timestamp.now(),
                          });

                          Navigator.pop(ctx);
                        },
                        child: const Text("Add Activity"),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showAddExpenseDialog() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final amountController = TextEditingController();
    final descController = TextEditingController();

    String selectedCategory = "Food";
    DateTime selectedDate = DateTime.now();

    final categories = [
      "Food",
      "Transport",
      "Shopping",
      "Accommodation",
      "Entertainment",
      "Other",
    ];

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppRadii.largeCard),
                ),
                boxShadow: AppShadows.heavy,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// CLOSE BUTTON
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        icon: const Icon(Icons.close),
                        color: AppColors.primaryDark,
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ),

                    /// TITLE
                    Center(
                      child: Column(
                        children: [
                          Text(
                            "Add Expense",
                            style: AppTextStyles.headingL,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "Track your travel spending",
                            style: AppTextStyles.bodyM.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    /// CATEGORY
                    Text("Category", style: AppTextStyles.bodyM),
                    const SizedBox(height: 8),

                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      items: categories
                          .map(
                            (cat) => DropdownMenuItem(
                              value: cat,
                              child: Text(cat),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setModalState(() {
                          selectedCategory = value!;
                        });
                      },
                    ),

                    const SizedBox(height: 18),

                    /// AMOUNT
                    Text("Amount (\$)", style: AppTextStyles.label),
                    const SizedBox(height: 8),

                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: "0.00",
                      ),
                    ),

                    const SizedBox(height: 18),

                    /// DESCRIPTION
                    Text("Description", style: AppTextStyles.label),
                    const SizedBox(height: 8),

                    TextField(
                      controller: descController,
                      decoration: const InputDecoration(
                        hintText: "What did you spend on?",
                      ),
                    ),

                    const SizedBox(height: 18),

                    /// DATE
                    Text("Date", style: AppTextStyles.label),
                    const SizedBox(height: 8),

                    GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                        );

                        if (picked != null) {
                          setModalState(() {
                            selectedDate = picked;
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(AppRadii.input),
                          border: Border.all(color: AppColors.borderSoft),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "${selectedDate.day}-${selectedDate.month}-${selectedDate.year}",
                              style: AppTextStyles.bodyM
                                  .copyWith(color: AppColors.textPrimary),
                            ),
                            const Icon(Icons.calendar_today,
                                color: AppColors.primaryDark),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    /// ADD BUTTON
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          final amount =
                              double.tryParse(amountController.text) ?? 0;

                          if (amount <= 0) return;

                          await FirebaseFirestore.instance
                              .collection("users")
                              .doc(uid)
                              .collection("trips")
                              .doc(widget.trip.id)
                              .collection("expenses")
                              .add({
                            "category": selectedCategory,
                            "amount": amount,
                            "description": descController.text.trim(),
                            "date": selectedDate,
                            "createdAt": FieldValue.serverTimestamp(),
                          });

                          Navigator.pop(ctx);
                        },
                        child: Text(
                          "Add Expense",
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _exportTripPdf() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final activitiesSnap = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('trips')
        .doc(widget.trip.id)
        .collection('activities')
        .orderBy('order')
        .get();

    final expensesSnap = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('trips')
        .doc(widget.trip.id)
        .collection('expenses')
        .orderBy('createdAt', descending: true)
        .get();

    final pdf = pw.Document();

    final activities = activitiesSnap.docs.map((d) => d.data()).toList();
    final expenses = expensesSnap.docs.map((d) => d.data()).toList();

    double totalExpense = 0;
    final Map<String, double> categoryTotals = {};

    for (final e in expenses) {
      final amt = (e['amount'] ?? 0).toDouble();
      final cat = (e['category'] ?? "Other").toString();

      totalExpense += amt;
      categoryTotals.update(cat, (v) => v + amt, ifAbsent: () => amt);
    }

    pdf.addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          /// TITLE
          pw.Center(
            child: pw.Text(
              widget.trip.title,
              style: pw.TextStyle(
                fontSize: 26,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),

          pw.SizedBox(height: 6),

          pw.Center(
            child: pw.Text(
              widget.trip.destination,
              style: const pw.TextStyle(fontSize: 16),
            ),
          ),

          pw.SizedBox(height: 12),
          pw.Divider(),

          /// SUMMARY BOX
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(width: 1),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text("Trip Summary",
                    style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, fontSize: 16)),
                pw.SizedBox(height: 6),
                pw.Text(
                    "Dates: ${_formatDate(widget.trip.startDate)} - ${_formatDate(widget.trip.endDate)}"),
                pw.Text("Total Activities: ${activities.length}"),
                pw.Text("Total Expenses: \$ ${totalExpense.toStringAsFixed(2)}"),
              ],
            ),
          ),

          pw.SizedBox(height: 20),

          /// ACTIVITIES TABLE
          pw.Text("Activities",
              style:
                  pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),

          if (activities.isEmpty) pw.Text("No activities planned."),

          if (activities.isNotEmpty)
            pw.Table.fromTextArray(
              headers: ["Title", "Time", "Description", "Cost"],
              data: activities.map((a) {
                return [
                  a['title'] ?? "",
                  a['time'] ?? "",
                  a['description'] ?? "",
                  "\$ ${(a['cost'] ?? 0).toString()}",
                ];
              }).toList(),
            ),

          pw.SizedBox(height: 20),

          /// EXPENSES TABLE
          pw.Text("Expenses",
              style:
                  pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),

          if (expenses.isEmpty) pw.Text("No expenses recorded."),

          if (expenses.isNotEmpty)
            pw.Table.fromTextArray(
              headers: ["Category", "Description", "Amount"],
              data: expenses.map((e) {
                return [
                  e['category'] ?? "",
                  e['description'] ?? "",
                  "\$ ${(e['amount'] ?? 0).toString()}",
                ];
              }).toList(),
            ),

          pw.SizedBox(height: 20),

          /// CATEGORY BREAKDOWN
          if (categoryTotals.isNotEmpty) ...[
            pw.Text("Expense Breakdown",
                style:
                    pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            pw.Table.fromTextArray(
              headers: ["Category", "Total"],
              data: categoryTotals.entries
                  .map((e) => [e.key, "\$ ${e.value.toStringAsFixed(2)}"])
                  .toList(),
            ),
          ],

          pw.SizedBox(height: 20),
          pw.Divider(),

          /// GRAND TOTAL
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              "Grand Total: \$ ${totalExpense.toStringAsFixed(2)}",
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),

          pw.SizedBox(height: 20),

          /// FOOTER
          pw.Center(
            child: pw.Text(
              "Generated by DiscoverEase",
              style: const pw.TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) => pdf.save(),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color text;

    switch (status) {
      case 'Upcoming':
        bg = AppColors.accentSoft;
        text = AppColors.textPrimary;
        break;
      case 'Ongoing':
        bg = AppColors.success.withOpacity(0.18);
        text = AppColors.primary;
        break;
      default:
        bg = AppColors.borderSoft;
        text = AppColors.textSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        status,
        style: AppTextStyles.label.copyWith(color: text),
      ),
    );
  }
}

class _DurationBadge extends StatelessWidget {
  final int days;
  const _DurationBadge({required this.days});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        days == 1 ? '1 day' : '$days days',
        style: AppTextStyles.label.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

Widget _expenseSummaryCard(double total) {
  return Container(
    margin: const EdgeInsets.only(bottom: 20),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.smallCard),
      boxShadow: AppShadows.soft,
      border: Border.all(color: AppColors.borderSoft),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Expense Summary', style: AppTextStyles.headingM),
        const SizedBox(height: 8),
        Text(
          'Total Spent',
          style: AppTextStyles.label,
        ),
        const SizedBox(height: 4),
        Text(
          '\$ ${total.toStringAsFixed(2)}',
          style: AppTextStyles.headingL,
        ),
      ],
    ),
  );
}

Widget _categoryBreakdownCard(Map<String, double> totals) {
  if (totals.isEmpty) return const SizedBox();

  final sorted = totals.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  final total = totals.values.fold(0.0, (a, b) => a + b);

  return Container(
    padding: const EdgeInsets.all(20),
    margin: const EdgeInsets.only(bottom: 20),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.smallCard),
      boxShadow: AppShadows.soft,
      border: Border.all(color: AppColors.borderSoft),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Expense Summary", style: AppTextStyles.headingM),
        const SizedBox(height: 16),
        ...sorted.map((e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(e.key, style: AppTextStyles.bodyM),
                  Text("\$ ${e.value.toStringAsFixed(2)}",
                      style: AppTextStyles.bodyM),
                ],
              ),
            )),
        const Divider(height: 26),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Total", style: AppTextStyles.headingM),
            Text("\$ ${total.toStringAsFixed(2)}",
                style: AppTextStyles.headingM),
          ],
        ),
      ],
    ),
  );
}

Widget _insightsCard(
  String topCategory,
  double topAmount,
  double dailyAvg,
) {
  return Container(
    padding: const EdgeInsets.all(16),
    margin: const EdgeInsets.only(bottom: 20),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.smallCard),
      boxShadow: AppShadows.soft,
      border: Border.all(color: AppColors.borderSoft),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Smart Insights', style: AppTextStyles.headingM),
        const SizedBox(height: 12),
        Text(
          'Highest spending: $topCategory (\$ ${topAmount.toStringAsFixed(2)})',
          style: AppTextStyles.bodyM,
        ),
        const SizedBox(height: 6),
        Text(
          'Average per day: \$ ${dailyAvg.toStringAsFixed(2)}',
          style: AppTextStyles.bodyM,
        ),
      ],
    ),
  );
}
