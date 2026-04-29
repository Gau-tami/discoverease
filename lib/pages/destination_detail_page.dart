import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/destination.dart';
import '../trip_list_page.dart';
import '../booking_page.dart';
import '../theme.dart';
import '../services/weather_service.dart';
import '../services/currency_service.dart';

class DestinationDetailPage extends StatefulWidget {
  final Destination destination;

  const DestinationDetailPage({super.key, required this.destination});

  @override
  State<DestinationDetailPage> createState() => _DestinationDetailPageState();
}

class _DestinationDetailPageState extends State<DestinationDetailPage> {
  final TextEditingController _amountCtrl = TextEditingController(text: '1');

  final String fromCurrency = 'USD';
  late String toCurrency;

  @override
  void initState() {
    super.initState();
    toCurrency = widget.destination.currency;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  // =========================================================
  // BUILD
  // =========================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // ---------------- APP BAR ----------------
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Back to destinations',
          style: AppTextStyles.bodyL.copyWith(color: AppColors.primaryDark),
        ),
      ),

      // ---------------- BODY ----------------
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heroSection(),
            const SizedBox(height: 16),
            _descriptionAndTags(),
            const SizedBox(height: 20),
            _highlightsGrid(),
            const SizedBox(height: 16),
            _infoCard(
              icon: Icons.restaurant,
              title: 'Local Cuisine',
              content: widget.destination.localCuisine,
            ),
            _infoCard(
              icon: Icons.museum,
              title: 'Cultural Insights',
              content: widget.destination.culturalInsights,
            ),
            _safetyRatingCard(),
            const SizedBox(height: 16),

            // ---------------- WEATHER ----------------
            FutureBuilder<List<dynamic>>(
              future: Future.wait([
                WeatherService().getCurrentWeather(widget.destination.name),
                WeatherService().getForecast(widget.destination.name),
              ]),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _glassCard(child: Text('Loading weather...'));
                }

                if (snapshot.hasError) {
                  return _glassCard(
                    child: Text('Weather unavailable'),
                  );
                }

                final data = snapshot.data as List;

                return _weatherCard(
                  data[0] as Map<String, dynamic>,
                  data[1] as List,
                );
              },
            ),

            const SizedBox(height: 16),
            _currencyConverter(),
            const SizedBox(height: 16),
            _actionButtons(context),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // HERO SECTION
  // =========================================================
  Widget _heroSection() {
    return AspectRatio(
      aspectRatio: 16 / 8,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            widget.destination.imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              color: AppColors.surface,
              child: const Icon(Icons.image, size: 40),
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black54, Colors.transparent],
              ),
            ),
          ),
          Positioned(
            left: 16,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.destination.name,
                  style: AppTextStyles.headingL.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on,
                        size: 16, color: Colors.white70),
                    const SizedBox(width: 4),
                    Text(
                      widget.destination.country,
                      style:
                          AppTextStyles.bodyM.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // DESCRIPTION + TAGS
  // =========================================================
  Widget _descriptionAndTags() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.destination.description, style: AppTextStyles.bodyL),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: widget.destination.tags
              .map(
                (tag) => Chip(
                  backgroundColor: AppColors.surfaceAlt,
                  label: Text(tag, style: AppTextStyles.label),
                ),
              )
              .toList(),
        ),
      ]),
    );
  }

  // =========================================================
// DESTINATION HIGHLIGHTS (2x2 GRID — IMAGE 1 STYLE)
// =========================================================
  Widget _highlightsGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.2,
        children: [
          _highlightCard(
            icon: Icons.star,
            iconColor: AppColors.accent,
            title: 'Safety',
            value: '${widget.destination.safetyRating.toStringAsFixed(1)}/5',
            subtitle: 'Very Safe',
          ),
          _highlightCard(
            icon: Icons.cloud_outlined,
            iconColor: AppColors.primary,
            title: 'Weather',
            value: widget.destination.weather,
            subtitle: 'Partly Cloudy',
          ),
          _highlightCard(
            icon: Icons.attach_money,
            iconColor: AppColors.success,
            title: 'Cost',
            value: widget.destination.costLevel,
            subtitle: '',
          ),
          _highlightCard(
            icon: Icons.currency_exchange,
            iconColor: AppColors.primary,
            title: 'Currency',
            value: widget.destination.currency,
            subtitle: '1 USD ≈ 0.92',
          ),
        ],
      ),
    );
  }

  Widget _highlightCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required String subtitle,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.smallCard),
        boxShadow: AppShadows.soft,
        border: Border.all(color: AppColors.borderSoft),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 8),
          Text(
            title,
            style: AppTextStyles.bodyM.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTextStyles.headingM,
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: AppTextStyles.label,
            ),
          ],
        ],
      ),
    );
  }

  // =========================================================
  // INFO CARD
  // =========================================================
  Widget _simpleStatCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.smallCard),
        boxShadow: AppShadows.soft,
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.label),
              const SizedBox(height: 4),
              Text(value, style: AppTextStyles.headingM),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================
  // INFO CARD (CUISINE / CULTURE)
  // =========================================================
  Widget _infoCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    if (content.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.smallCard),
          boxShadow: AppShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(title,
                    style: AppTextStyles.bodyM
                        .copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            Text(content, style: AppTextStyles.bodyM),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // SAFETY RATING CARD
  // =========================================================
  Widget _safetyRatingCard() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.smallCard),
          boxShadow: AppShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Safety Rating',
                style:
                    AppTextStyles.bodyM.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: List.generate(
                5,
                (i) => Icon(
                  i < widget.destination.safetyRating.round()
                      ? Icons.star
                      : Icons.star_border,
                  color: AppColors.accent,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This destination is considered very safe for travelers.',
              style: AppTextStyles.bodyM,
            ),
          ],
        ),
      ),
    );
  }

  Widget _glassCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.smallCard),
        boxShadow: AppShadows.soft,
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: child,
    );
  }

  Widget _miniStat(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.label),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.bodyM),
        ],
      ),
    );
  }

  Widget _forecastItem(Map data) {
    final date = DateTime.fromMillisecondsSinceEpoch(data['dt'] * 1000);
    return Container(
      width: 60,
      margin: const EdgeInsets.only(right: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'][date.weekday % 7],
            style: AppTextStyles.label,
          ),
          const SizedBox(height: 6),
          Icon(Icons.cloud, size: 20),
          const SizedBox(height: 6),
          Text('${data['main']['temp'].round()}°'),
        ],
      ),
    );
  }

  Widget _tipCard(String text) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: AppTextStyles.bodyM),
    );
  }

  Widget _weatherCard(Map current, List forecast) {
    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Current Weather', style: AppTextStyles.headingM),
          const SizedBox(height: 12),
          Text(
            '${current['main']['temp']}°C',
            style: AppTextStyles.headingXL,
          ),
          Text(current['weather'][0]['description']),
          const SizedBox(height: 12),
          Row(
            children: [
              _miniStat('Humidity', '${current['main']['humidity']}%'),
              _miniStat('Wind', '${current['wind']['speed']} km/h'),
              _miniStat(
                  'Visibility', '${(current['visibility'] / 1000).round()} km'),
            ],
          ),
          const SizedBox(height: 16),
          Text('5-Day Forecast', style: AppTextStyles.label),
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 5,
              itemBuilder: (_, i) {
                final day = forecast[i * 8];
                return _forecastItem(day);
              },
            ),
          ),
          const SizedBox(height: 8),
          _tipCard('Perfect weather for sightseeing 🌤'),
        ],
      ),
    );
  }

  // =========================================================
  // CURRENCY CONVERTER (LAST SS)
  // =========================================================
  Widget _currencyConverter() {
    final amount = double.tryParse(_amountCtrl.text) ?? 0;

    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Currency Converter', style: AppTextStyles.headingM),
          const SizedBox(height: 12),

          /// INPUT ROW
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Amount',
                    prefixText: '$fromCurrency ',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.swap_horiz),
              const SizedBox(width: 12),
              Text(toCurrency, style: AppTextStyles.headingM),
            ],
          ),

          const SizedBox(height: 12),

          /// RESULT (AUTO)
          if (amount == 0)
            Text(
              'Enter an amount',
              style: AppTextStyles.bodyM,
            )
          else
            FutureBuilder<double>(
              future: CurrencyService().convert(
                amount: amount,
                from: fromCurrency,
                to: toCurrency,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Text('Converting...', style: AppTextStyles.bodyM);
                }

                if (snapshot.hasError) {
                  return Text(
                    'Conversion unavailable',
                    style: AppTextStyles.bodyM.copyWith(color: Colors.red),
                  );
                }

                return Text(
                  '$fromCurrency $amount = '
                  '${snapshot.data!.toStringAsFixed(2)} $toCurrency',
                  style: AppTextStyles.headingL,
                );
              },
            ),

          const SizedBox(height: 16),

          /// STATIC UI RATES (REFERENCE)
          Text('Popular Rates (1 USD =)', style: AppTextStyles.label),
          const SizedBox(height: 6),
          _rateRow('EUR', '0.85'),
          _rateRow('GBP', '0.73'),
          _rateRow('JPY', '110.00'),
        ],
      ),
    );
  }

  Widget _rateRow(String currency, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(currency, style: AppTextStyles.bodyM),
          Text(value, style: AppTextStyles.bodyM),
        ],
      ),
    );
  }

  // =========================================================
  // ACTION BUTTONS
  // =========================================================
  Widget _actionButtons(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Add to Trip'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () => _showAddToTripDialog(context),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.shopping_bag),
              label: const Text('Book Now'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BookingPage(
                      prefillFrom: '',
                      prefillTo: widget.destination.name,
                      prefillDepart:
                          DateTime.now().add(const Duration(days: 7)),
                      prefillPassengers: 1,
                      prefillClass: 'Economy',
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // ADD TO TRIP (UNCHANGED LOGIC)
  // =========================================================
  Future<void> _showAddToTripDialog(BuildContext context) async {
    final titleController = TextEditingController();
    DateTime? startDate;
    DateTime? endDate;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                'Add ${widget.destination.name} to Trip',
                style: AppTextStyles.headingM,
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// Trip Title
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      hintText: '${widget.destination.name} Adventure',
                    ),
                  ),
                  const SizedBox(height: 16),

                  /// Start Date
                  GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setDialogState(() {
                          startDate = picked;
                        });
                      }
                    },
                    child: _dateField(
                      label: 'Start Date',
                      value: startDate,
                    ),
                  ),
                  const SizedBox(height: 12),

                  /// End Date
                  GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: startDate?.add(const Duration(days: 1)) ??
                            DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setDialogState(() {
                          endDate = picked;
                        });
                      }
                    },
                    child: _dateField(
                      label: 'End Date',
                      value: endDate,
                    ),
                  ),
                ],
              ),
              actionsPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final uid = FirebaseAuth.instance.currentUser?.uid;
                    if (uid == null || startDate == null || endDate == null) {
                      return;
                    }

                    final id = DateTime.now().millisecondsSinceEpoch.toString();

                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(uid)
                        .collection('trips')
                        .doc(id)
                        .set({
                      'user_id': uid,
                      'title': titleController.text.isEmpty
                          ? '${widget.destination.name} Trip'
                          : titleController.text.trim(),
                      'destination': widget.destination.name,
                      'start_date': Timestamp.fromDate(startDate!),
                      'end_date': Timestamp.fromDate(endDate!),
                      'notes': '',
                      'created_at': Timestamp.now(),
                    });

                    Navigator.pop(context);
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TripListPage(),
                      ),
                    );
                  },
                  child: const Text('Create Trip'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

Widget _dateField({
  required String label,
  required DateTime? value,
}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.borderSoft),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          value == null ? label : '${value.day}-${value.month}-${value.year}',
          style: AppTextStyles.bodyM,
        ),
        const Icon(Icons.calendar_today, size: 18),
      ],
    ),
  );
}
