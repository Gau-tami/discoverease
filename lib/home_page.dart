import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'theme.dart';
import 'models/destination.dart';
import 'pages/destination_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // ---------------- CONTROLLERS ----------------
  final TextEditingController _searchController = TextEditingController();

  // ---------------- STATE ----------------
  List<Destination> _allDestinations = [];
  String _searchQuery = '';
  String? _selectedMood;

  // ---------------- FIRESTORE STREAM (ONCE) ----------------
  late final Stream<List<Destination>> _destinationStream;

  @override
  void initState() {
    super.initState();

    _destinationStream =
        FirebaseFirestore.instance.collection('destinations').snapshots().map(
              (snap) => snap.docs
                  .map((d) => Destination.fromFirestore(d.id, d.data()))
                  .toList(),
            );
  }

  // ---------------- FILTER LOGIC (LOCAL ONLY) ----------------
  /* List<Destination> get _filteredDestinations {
    return _allDestinations.where((d) {
      final matchesSearch =
          d.name.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesMood = _selectedMood == null ||
          d.tags.any(
            (t) => t.toLowerCase() == _selectedMood!.toLowerCase(),
          );

      return matchesSearch && matchesMood;
    }).toList();
  } */

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          /// 🔹 STREAM LISTENER (NO UI REBUILD)
          StreamBuilder<List<Destination>>(
            stream: _destinationStream,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                _allDestinations = snapshot.data!;
              }
              return const SizedBox.shrink();
            },
          ),

          /// 🔹 ACTUAL UI
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---------- SEARCH BAR ----------
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: AppShadows.soft,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: const InputDecoration(
                            hintText: 'Search destinations...',
                            border: InputBorder.none,
                          ),
                          onChanged: (v) {
                            setState(() => _searchQuery = v);
                          },
                        ),
                      ),
                      if (_searchQuery.isNotEmpty || _selectedMood != null)
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _searchQuery = '';
                              _selectedMood = null;
                            });
                          },
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // ---------- MOOD ----------
                Text(
                  "What's Your Travel Mood?",
                  style: AppTextStyles.headingM,
                ),
                const SizedBox(height: 12),

                Builder(
                  builder: (context) {
                    final moods = [
                      {"title": "Adventure", "icon": Icons.terrain},
                      {"title": "Relaxation", "icon": Icons.spa},
                      {"title": "Cultural", "icon": Icons.account_balance},
                      {"title": "Urban", "icon": Icons.location_city},
                      {"title": "Nature", "icon": Icons.eco},
                      {"title": "Beach", "icon": Icons.beach_access},
                    ];

                    return SizedBox(
                      height: 92,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: moods.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, i) {
                          final mood = moods[i];
                          final isSelected = _selectedMood == mood['title'];

                          return InkWell(
                            borderRadius:
                                BorderRadius.circular(AppRadii.smallCard),
                            onTap: () {
                              setState(() {
                                _selectedMood =
                                    isSelected ? null : mood['title'] as String;
                              });
                            },
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary.withOpacity(0.15)
                                    : AppColors.surfaceAlt,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.smallCard),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.borderSoft,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(mood['icon'] as IconData,
                                      color: AppColors.primary),
                                  const SizedBox(width: 10),
                                  Text(
                                    mood['title'] as String,
                                    style: AppTextStyles.bodyL
                                        .copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // ---------- DESTINATIONS ----------
                // ---------- DESTINATIONS ----------
                Text(
                  'Recommended Destinations',
                  style: AppTextStyles.headingL,
                ),
                const SizedBox(height: 12),

                StreamBuilder<List<Destination>>(
                  stream: _destinationStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: Text('No destinations found')),
                      );
                    }

                    final all = snapshot.data!;
                    final filtered = all.where((d) {
                      final matchesSearch = _searchQuery.isEmpty ||
                          d.name
                              .toLowerCase()
                              .contains(_searchQuery.toLowerCase()) ||
                          d.country
                              .toLowerCase()
                              .contains(_searchQuery.toLowerCase());

                      final matchesMood = _selectedMood == null ||
                          d.tags.any(
                            (t) =>
                                t.toLowerCase() == _selectedMood!.toLowerCase(),
                          );

                      return matchesSearch && matchesMood;
                    }).toList();

                    if (filtered.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: Text('No destinations found')),
                      );
                    }

                    return Column(
                      children: filtered
                          .map(
                            (d) => Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: _destinationCard(context, d),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),

                /* if (_filteredDestinations.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No destinations found'),
                    ),
                  )
                else
                  Column(
                    children: _filteredDestinations
                        .map(
                          (d) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _destinationCard(context, d),
                          ),
                        )
                        .toList(),
                  ), */
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- MOOD CHIP ----------------
  Widget _moodChip(String mood) {
    final isActive = _selectedMood == mood;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: ChoiceChip(
        label: Text(mood),
        selected: isActive,
        onSelected: (_) {
          setState(() {
            _selectedMood = isActive ? null : mood;
          });
        },
      ),
    );
  }

  // ---------------- DESTINATION CARD ----------------
  Widget _destinationCard(BuildContext context, Destination d) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DestinationDetailPage(destination: d),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppShadows.soft,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                d.imageUrl,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(d.name,
                      style: AppTextStyles.headingM
                          .copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(d.rating.toStringAsFixed(1)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    d.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyM
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
