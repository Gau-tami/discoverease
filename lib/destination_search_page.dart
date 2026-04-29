import 'package:flutter/material.dart';
import 'theme.dart';

/// ------------------------------------------------------------
/// DESTINATION SEARCH PAGE
/// - UI-only search (no DB yet)
/// - Theme aligned with HomePage
/// - Ready for future Firestore integration
/// ------------------------------------------------------------
class DestinationSearchPage extends StatefulWidget {
  const DestinationSearchPage({super.key});

  @override
  State<DestinationSearchPage> createState() => _DestinationSearchPageState();
}

class _DestinationSearchPageState extends State<DestinationSearchPage> {
  final TextEditingController _controller = TextEditingController();

  /// Temporary static destinations list
  /// (Later this will come from Firestore or API)
  final List<String> destinations = [
    'Paris',
    'Tokyo',
    'New York',
    'Goa',
    'Bali',
    'London',
    'Kyoto',
    'Dubai',
  ];

  List<String> filteredDestinations = [];

  @override
  void initState() {
    super.initState();
    filteredDestinations = destinations;
  }

  /// Filters destination list based on user input
  void _filterSearchResults(String query) {
    setState(() {
      filteredDestinations = destinations
          .where((item) => item.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Search Destination'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// ---------------- SEARCH FIELD ----------------
            TextField(
              controller: _controller,
              onChanged: _filterSearchResults,
              decoration: InputDecoration(
                hintText: 'Search destinations...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.input),
                  borderSide: BorderSide(color: AppColors.borderSoft),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.input),
                  borderSide: BorderSide(color: AppColors.borderSoft),
                ),
              ),
            ),

            const SizedBox(height: 16),

            /// ---------------- SEARCH RESULTS ----------------
            Expanded(
              child: filteredDestinations.isEmpty
                  ? Center(
                      child: Text(
                        'No destinations found',
                        style: AppTextStyles.bodyM
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.separated(
                      itemCount: filteredDestinations.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final destination = filteredDestinations[index];

                        return InkWell(
                          borderRadius:
                              BorderRadius.circular(AppRadii.smallCard),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DestinationPreviewPage(
                                  destinationName: destination,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius:
                                  BorderRadius.circular(AppRadii.smallCard),
                              border: Border.all(color: AppColors.borderSoft),
                              boxShadow: AppShadows.soft,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceAlt,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.location_on_outlined,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    destination,
                                    style: AppTextStyles.bodyL.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.chevron_right,
                                    color: AppColors.textSecondary),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ------------------------------------------------------------
/// TEMPORARY DESTINATION PREVIEW PAGE
/// (Later replace with DestinationDetailPage + real model)
/// ------------------------------------------------------------
class DestinationPreviewPage extends StatelessWidget {
  final String destinationName;

  const DestinationPreviewPage({
    super.key,
    required this.destinationName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(destinationName)),
      body: Center(
        child: Text(
          'Details for $destinationName coming soon...',
          style: AppTextStyles.bodyL,
        ),
      ),
    );
  }
}
