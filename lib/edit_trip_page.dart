import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'theme.dart';

class EditTripPage extends StatefulWidget {
  final String tripId;
  final Map<String, dynamic> tripData;

  const EditTripPage({
    super.key,
    required this.tripId,
    required this.tripData,
  });

  @override
  State<EditTripPage> createState() => _EditTripPageState();
}

class _EditTripPageState extends State<EditTripPage> {
  // ---------------- CONTROLLERS ----------------
  late TextEditingController _titleController;
  late TextEditingController _destinationController;
  late TextEditingController _notesController;

  // ---------------- STATE ----------------
  DateTime? _startDate;
  DateTime? _endDate;
  String? _selectedStyle;
  String _message = '';
  bool _isLoading = false;

  // ---------------- CONSTANTS ----------------
  final List<String> travelStyles = [
    'Solo',
    'Family',
    'Group',
    'Adventure',
    'Luxury',
  ];

  // ---------------- INIT ----------------
  @override
  void initState() {
    super.initState();

    _titleController =
        TextEditingController(text: widget.tripData['title'] ?? '');
    _destinationController =
        TextEditingController(text: widget.tripData['destination'] ?? '');
    _notesController =
        TextEditingController(text: widget.tripData['notes'] ?? '');

    _startDate = (widget.tripData['start_date'] as Timestamp?)?.toDate();
    _endDate = (widget.tripData['end_date'] as Timestamp?)?.toDate();
    _selectedStyle = widget.tripData['travel_style'];
  }

  // ---------------- DATE PICKER ----------------
  Future<void> _selectDate(bool isStartDate) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    setState(() {
      if (isStartDate) {
        _startDate = picked;
        // prevent end date before start date
        if (_endDate != null && _endDate!.isBefore(picked)) {
          _endDate = null;
        }
      } else {
        _endDate = picked;
      }
    });
  }

  // ---------------- UPDATE TRIP ----------------
  Future<void> _updateTrip() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      setState(() => _message = 'User not logged in.');
      return;
    }

    if (_titleController.text.trim().isEmpty ||
        _destinationController.text.trim().isEmpty ||
        _startDate == null ||
        _endDate == null ||
        _selectedStyle == null) {
      setState(() => _message = 'Please fill in all required fields.');
      return;
    }

    setState(() {
      _isLoading = true;
      _message = '';
    });

    try {
      // ✅ CORRECT COLLECTION PATH
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('trips')
          .doc(widget.tripId)
          .update({
        'title': _titleController.text.trim(),
        'destination': _destinationController.text.trim(),
        'notes': _notesController.text.trim(),
        'start_date': Timestamp.fromDate(_startDate!),
        'end_date': Timestamp.fromDate(_endDate!),
        'travel_style': _selectedStyle,
        'updated_at': Timestamp.now(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trip updated successfully')),
      );

      Navigator.pop(context); // 🔙 back to trip detail
    } catch (e) {
      setState(() => _message = 'Error updating trip');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ---------------- DISPOSE ----------------
  @override
  void dispose() {
    _titleController.dispose();
    _destinationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Trip')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.card),
            boxShadow: AppShadows.soft,
          ),
          child: Column(
            children: [
              // Trip title
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Trip Title'),
              ),

              const SizedBox(height: 12),

              // Destination
              TextField(
                controller: _destinationController,
                decoration: const InputDecoration(labelText: 'Destination'),
              ),

              const SizedBox(height: 12),

              // Travel style
              DropdownButtonFormField<String>(
                value: _selectedStyle,
                decoration: const InputDecoration(labelText: 'Travel Style'),
                items: travelStyles
                    .map(
                      (s) => DropdownMenuItem(value: s, child: Text(s)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _selectedStyle = v),
              ),

              const SizedBox(height: 16),

              // Dates
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => _selectDate(true),
                      child: Text(
                        _startDate == null
                            ? 'Select Start Date'
                            : 'Start: ${_startDate!.toLocal()}'.split(' ')[0],
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () => _selectDate(false),
                      child: Text(
                        _endDate == null
                            ? 'Select End Date'
                            : 'End: ${_endDate!.toLocal()}'.split(' ')[0],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Notes
              TextField(
                controller: _notesController,
                maxLines: 3,
                decoration:
                    const InputDecoration(labelText: 'Notes (optional)'),
              ),

              const SizedBox(height: 20),

              // Error message
              if (_message.isNotEmpty)
                Text(
                  _message,
                  style: AppTextStyles.bodyM.copyWith(color: AppColors.error),
                ),

              const SizedBox(height: 12),

              // Save button
              _isLoading
                  ? const CircularProgressIndicator()
                  : SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _updateTrip,
                        child: const Text('Update Trip'),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
