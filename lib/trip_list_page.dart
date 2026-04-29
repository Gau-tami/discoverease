// lib/trip_list_page.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'models/trip_model.dart';
import 'trip_planner_page.dart';
import 'trip_detail_page.dart';
import 'theme.dart';

class TripListPage extends StatelessWidget {
  const TripListPage({super.key});

  Stream<List<TripModel>> _tripStream() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Stream.empty();
    }

    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('trips')
        .orderBy('start_date')
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(
                (d) => TripModel.fromFirestore(d.id, d.data()),
              )
              .toList(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 800;

    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: StreamBuilder<List<TripModel>>(
          stream: _tripStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return _ErrorBox(message: snapshot.error.toString());
            }

            final trips = [...(snapshot.data ?? [])];

            trips.sort((a, b) {
              final statusA = _getTripStatus(a.startDate, a.endDate);
              final statusB = _getTripStatus(b.startDate, b.endDate);

              final priorityCompare =
                  _statusPriority(statusA).compareTo(_statusPriority(statusB));

              if (priorityCompare != 0) return priorityCompare;

              // Same status → earlier start date first
              return a.startDate.compareTo(b.startDate);
            });

            if (trips.isEmpty) {
              return _EmptyTrips(
                onAdd: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TripPlannerPage()),
                ),
              );
            }

            return GridView.builder(
              itemCount: trips.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isWide ? 3 : 1,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: isWide ? 1.6 : 2.6,
              ),
              itemBuilder: (context, i) {
                final trip = trips[i];

                final subtitle = trip.destination.isNotEmpty
                    ? trip.destination
                    : _dateRange(trip.startDate, trip.endDate);

                /* return _TripCard(
                  title: trip.title,
                  subtitle: subtitle,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TripDetailPage(trip: trip),
                      ),
                    );
                  },
                ); */
                final status = _getTripStatus(trip.startDate, trip.endDate);

                final duration =
                    _tripDurationInDays(trip.startDate, trip.endDate);

                return _TripCard(
                  title: trip.title,
                  subtitle: subtitle,
                  status: status,
                  durationDays: duration,
                  notesPreview: _notesPreview(trip.notes),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TripDetailPage(trip: trip),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.textPrimary,
        icon: const Icon(Icons.add),
        label: const Text('Add Trip'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TripPlannerPage()),
          );
        },
      ),
    );
  }

  String _dateRange(DateTime a, DateTime b) {
    return '${a.day}/${a.month}/${a.year} → ${b.day}/${b.month}/${b.year}';
  }

  String _getTripStatus(DateTime start, DateTime end) {
    final now = DateTime.now();

    if (now.isBefore(start)) {
      return 'Upcoming';
    } else if (now.isAfter(end)) {
      return 'Completed';
    } else {
      return 'Ongoing';
    }
  }

  String _notesPreview(String notes) {
    if (notes.trim().isEmpty) return 'No notes added';

    if (notes.length <= 80) return notes;

    return '${notes.substring(0, 80)}…';
  }

  int _statusPriority(String status) {
    switch (status) {
      case 'Ongoing':
        return 0;
      case 'Upcoming':
        return 1;
      case 'Completed':
      default:
        return 2;
    }
  }

  int _tripDurationInDays(DateTime start, DateTime end) {
    return end.difference(start).inDays + 1;
  }
}

// ---------------- CARD ----------------
class _TripCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String status;
  final int durationDays;
  final String notesPreview;
  final VoidCallback onTap;

  const _TripCard({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.durationDays,
    required this.notesPreview,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.smallCard),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.smallCard),
          boxShadow: AppShadows.soft,
          border: Border.all(color: AppColors.borderSoft),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.calendar_month, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.headingM.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodyM
                        .copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  _DurationBadge(days: durationDays),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.notes,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          notesPreview,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyM.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            //const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _StatusBadge(status: status),
                const SizedBox(height: 6),
                const Icon(Icons.chevron_right, color: AppColors.textSecondary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor;
    final Color textColor;

    switch (status) {
      case 'Upcoming':
        backgroundColor = AppColors.accentSoft;
        textColor = AppColors.textPrimary;
        break;

      case 'Ongoing':
        backgroundColor = AppColors.success.withOpacity(0.18);
        textColor = AppColors.primary;
        break;

      case 'Completed':
      default:
        backgroundColor = AppColors.borderSoft;
        textColor = AppColors.textSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        status,
        style: AppTextStyles.label.copyWith(color: textColor),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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

// ---------------- EMPTY ----------------
class _EmptyTrips extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyTrips({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flight_takeoff, size: 64, color: AppColors.primary),
          const SizedBox(height: 12),
          Text('No trips yet', style: AppTextStyles.headingM),
          const SizedBox(height: 6),
          Text('Create your first trip', style: AppTextStyles.bodyM),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add Trip'),
          ),
        ],
      ),
    );
  }
}

// ---------------- ERROR ----------------
class _ErrorBox extends StatelessWidget {
  final String message;
  const _ErrorBox({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          message,
          style: AppTextStyles.bodyM.copyWith(color: AppColors.error),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
