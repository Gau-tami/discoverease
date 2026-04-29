import 'package:flutter/material.dart';

class ItineraryPage extends StatelessWidget {
  final String tripId;
  final String userId;

  const ItineraryPage({
    super.key,
    required this.tripId,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Itinerary Planner"),
      ),
      body: const Center(
        child: Text(
          "Itinerary will appear here...",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
