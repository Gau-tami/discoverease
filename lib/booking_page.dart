import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'theme.dart';
import 'payment_page.dart';

class BookingPage extends StatefulWidget {
  // Optional prefill parameters when opening from a destination
  final String? prefillFrom;
  final String? prefillTo;
  final DateTime? prefillDepart;
  final DateTime? prefillReturn;
  final int? prefillPassengers;
  final String? prefillClass;
  final int? prefillAdult;
  final int? prefillChild;

  const BookingPage({
    super.key,
    this.prefillFrom,
    this.prefillTo,
    this.prefillDepart,
    this.prefillReturn,
    this.prefillPassengers,
    this.prefillClass,
    this.prefillAdult,
    this.prefillChild,
  });

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  bool isRoundTrip = true;
  final fromController = TextEditingController();
  final toController = TextEditingController();
  DateTime? departDate;
  DateTime? returnDate;
  int adults = 1;
  int children = 0;
  String travelClass = 'Economy';

  final DateFormat _fmt = DateFormat('dd-MM-yyyy');

  @override
  void initState() {
    super.initState();
    // Apply prefill if provided
    if (widget.prefillFrom != null) fromController.text = widget.prefillFrom!;
    if (widget.prefillTo != null) toController.text = widget.prefillTo!;
    if (widget.prefillDepart != null) departDate = widget.prefillDepart;
    if (widget.prefillReturn != null) {
      returnDate = widget.prefillReturn;
      isRoundTrip = true;
    }
    if (widget.prefillAdult != null) adults = widget.prefillAdult!;
    if (widget.prefillChild != null) children = widget.prefillChild!;
    if (widget.prefillClass != null) travelClass = widget.prefillClass!;
  }

  void _pickDate({required bool isDepart}) async {
    final initial = isDepart
        ? (departDate ?? DateTime.now())
        : (returnDate ?? DateTime.now().add(const Duration(days: 7)));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: AppTheme.light(),
        child: child!,
      ),
    );
    if (picked == null) return;
    setState(() {
      if (isDepart) {
        departDate = picked;
      } else {
        returnDate = picked;
      }
      // if depart > return, adjust
      if (departDate != null &&
          returnDate != null &&
          departDate!.isAfter(returnDate!)) {
        returnDate = departDate!.add(const Duration(days: 1));
      }
    });
  }

  void _searchFlights() {
    // simple validation
    final fromText = fromController.text.trim();
    final toText = toController.text.trim();

    if (fromText.isEmpty ||
        toText.isEmpty ||
        departDate == null ||
        (isRoundTrip && returnDate == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    // Prevent same origin/destination
    if (fromText.toLowerCase() == toText.toLowerCase()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Origin and destination cannot be the same')),
      );
      return;
    }

    // Build a seed from inputs so results change depending on input
    final totalPassengers = (adults + children);
    final seed =
        '${fromController.text.trim().toLowerCase()}|${toController.text.trim().toLowerCase()}|${departDate!.toIso8601String()}|${returnDate?.toIso8601String() ?? ''}|$totalPassengers|$travelClass';
    int hash = 0;
    for (var code in seed.codeUnits) {
      hash = (hash * 31 + code) & 0x7fffffff;
    }
    final childFactor = 0.7;

    final airlines = [
      'Sky Airlines',
      'Global Air',
      'Premium Wings',
      'BlueJet',
      'AeroSwift'
    ];
    final List<Map<String, dynamic>> results = [];

    for (int i = 0; i < 3; i++) {
      final aidx = (hash + i) % airlines.length;
      final airline = airlines[aidx];

      // price depends on hash, passengers and class
      final base = 200 + ((hash >> (i * 3)) & 0xFF);
      double adultPrice = (base + (i * 50) + (adults - 1) * 40).toDouble();
      if (travelClass.toLowerCase().contains('business') ||
          travelClass.toLowerCase().contains('first')) {
        adultPrice = adultPrice * 1.6;
      }
      final childPrice = (adultPrice * childFactor);
      // total display price: sum adults + children share — round to integer
      final totalPrice = (adults * adultPrice + children * childPrice).round();
      // build times deterministically
      final departHour = 6 + ((hash >> (i * 2)) % 12);
      final arriveHour = (departHour + 12 + i) % 24;
      final timeFrom = '${departHour.toString().padLeft(2, '0')}:30';
      final timeTo = '${arriveHour.toString().padLeft(2, '0')}:45';

      final stops = (totalPrice % 2 == 0) ? 'Non-stop' : '${(i % 2) + 1} stop';
      final cabin = (i == 2) ? (travelClass) : 'Economy';

      results.add({
        'airline': airline,
        'timeFrom': timeFrom,
        'timeTo': timeTo,
        'price': totalPrice,
        'stops': stops,
        'cabin': cabin,
        'adultPrice': adultPrice.round(),
        'childPrice': childPrice.round(),
      });
    }

    setState(() {
      _searchResults = results;
      _showResults = true;
    });
  }

  bool _showResults = false;
  List<Map<String, dynamic>> _searchResults = [];

  @override
  void dispose() {
    fromController.dispose();
    toController.dispose();
    super.dispose();
  }

  Widget _buildSearchCard() {
    InputDecoration fieldStyle(String label, IconData? icon) {
      return InputDecoration(
        labelText: label,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        prefixIcon: icon == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(left: 10, right: 6),
                child: Icon(icon, size: 20, color: AppColors.primaryDark),
              ),
        prefixIconConstraints: const BoxConstraints(minWidth: 40),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 18,
          horizontal: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: AppColors.borderSoft),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: AppColors.borderSoft),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: AppColors.primary),
        ),
        labelStyle: AppTextStyles.label,
      );
    }

    Widget dateField(bool isDepart) {
      final date = isDepart ? departDate : returnDate;

      return Expanded(
        child: InkWell(
          onTap: () => _pickDate(isDepart: isDepart),
          child: InputDecorator(
            decoration: fieldStyle(
              isDepart ? "Departure" : "Return",
              Icons.calendar_today,
            ),
            child: Text(
              date == null
                  ? (isDepart ? "Departure" : "Return")
                  : _fmt.format(date),
              style: AppTextStyles.bodyL,
            ),
          ),
        ),
      );
    }

    Widget dropdownField<T>(
        String label, T value, List<T> items, void Function(T?) onChanged) {
      return DropdownButtonFormField<T>(
        value: value,
        decoration: fieldStyle(label, null),
        items: items
            .map((e) => DropdownMenuItem<T>(value: e, child: Text("$e")))
            .toList(),
        onChanged: onChanged,
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppShadows.soft,
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Column(
        children: [
          // ================= TRIP TYPE =================
          Row(
            children: [
              ChoiceChip(
                label: const Text("Round Trip"),
                selected: isRoundTrip,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.surfaceAlt,
                labelStyle: TextStyle(
                  color: isRoundTrip
                      ? AppColors.textOnDark
                      : AppColors.textPrimary,
                ),
                onSelected: (_) => setState(() => isRoundTrip = true),
              ),
              const SizedBox(width: 10),
              ChoiceChip(
                label: const Text("One Way"),
                selected: !isRoundTrip,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.surfaceAlt,
                labelStyle: TextStyle(
                  color: !isRoundTrip
                      ? AppColors.textOnDark
                      : AppColors.textPrimary,
                ),
                onSelected: (_) => setState(() => isRoundTrip = false),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ================= FROM =================
          TextFormField(
            controller: fromController,
            decoration: fieldStyle("From", Icons.flight_takeoff),
          ),

          const SizedBox(height: 14),

          // ================= TO =================
          TextFormField(
            controller: toController,
            decoration: fieldStyle("To", Icons.location_on),
          ),

          const SizedBox(height: 14),

          // ================= DATES =================
          Row(
            children: [
              dateField(true),
              const SizedBox(width: 10),
              if (isRoundTrip) dateField(false),
            ],
          ),

          const SizedBox(height: 14),

          // ================= ADULTS =================
          dropdownField<int>(
            "Adults",
            adults,
            List.generate(10, (i) => i + 1),
            (v) => setState(() => adults = v ?? 1),
          ),

          const SizedBox(height: 14),

          // ================= CHILDREN =================
          dropdownField<int>(
            "Children",
            children,
            List.generate(11, (i) => i),
            (v) => setState(() => children = v ?? 0),
          ),

          const SizedBox(height: 14),

          // ================= CLASS =================
          dropdownField<String>(
            "Class",
            travelClass,
            ['Economy', 'Premium Economy', 'Business', 'First'],
            (v) => setState(() => travelClass = v ?? "Economy"),
          ),

          const SizedBox(height: 18),

          // ================= BUTTON =================
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.search),
              label: const Text("Search Flights"),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textOnDark,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              onPressed: _searchFlights,
            ),
          ),
        ],
      ),
    );
  }

  // Map airline name -> custom colors + icon
  ({Color bg, Color fg, IconData icon}) _airlineVisual(
      ColorScheme cs, String airline) {
    final lower = airline.toLowerCase();
    if (lower.contains('bluejet')) {
      return (
        bg: Colors.blue.shade50,
        fg: Colors.blue.shade700,
        icon: Icons.flight_takeoff
      );
    } else if (lower.contains('global')) {
      return (
        bg: Colors.teal.shade50,
        fg: Colors.teal.shade700,
        icon: Icons.public
      );
    } else if (lower.contains('premium')) {
      return (
        bg: Colors.purple.shade50,
        fg: Colors.purple.shade700,
        icon: Icons.workspace_premium_outlined
      );
    } else if (lower.contains('swift')) {
      return (
        bg: Colors.orange.shade50,
        fg: Colors.orange.shade700,
        icon: Icons.bolt_outlined
      );
    }
    return (
      bg: AppColors.primary.withOpacity(0.12),
      fg: AppColors.primary,
      icon: Icons.flight
    );
  }

  Widget _mockFlightCard(
      String airline, String timeFrom, String timeTo, String price,
      {String stops = 'Non-stop', String cabin = 'Economy'}) {
    final cs = Theme.of(context).colorScheme;
    final visual = _airlineVisual(cs, airline);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.smallCard),
        boxShadow: AppShadows.soft,
        border: Border.all(color: AppColors.borderSoft),
      ),
      padding: const EdgeInsets.all(14.0),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                  backgroundColor: visual.bg,
                  child: Icon(visual.icon, color: visual.fg)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(airline,
                          style: AppTextStyles.bodyL
                              .copyWith(fontWeight: FontWeight.w700)),
                      Text(cabin,
                          style: AppTextStyles.bodyM
                              .copyWith(color: AppColors.textSecondary)),
                    ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('\$$price',
                    style: AppTextStyles.headingM
                        .copyWith(color: AppColors.primary)),
                Text(stops,
                    style: AppTextStyles.bodyM
                        .copyWith(color: AppColors.textSecondary)),
              ]),
            ],
          ),
          const Divider(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(children: [
                Text(timeFrom,
                    style: AppTextStyles.bodyL
                        .copyWith(fontWeight: FontWeight.w700)),
                Text('JFK',
                    style: AppTextStyles.bodyM
                        .copyWith(color: AppColors.textSecondary))
              ]),
              Column(children: [
                Text('14h 15m',
                    style: AppTextStyles.bodyM
                        .copyWith(color: AppColors.textSecondary)),
                const Icon(Icons.more_horiz)
              ]),
              Column(children: [
                Text(timeTo,
                    style: AppTextStyles.bodyL
                        .copyWith(fontWeight: FontWeight.w700)),
                Text('NRT',
                    style: AppTextStyles.bodyM
                        .copyWith(color: AppColors.textSecondary))
              ]),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PaymentPage(
                      bookingData: {
                        "airline": airline,
                        "timeFrom": timeFrom,
                        "timeTo": timeTo,
                        "price": price,
                        "stops": stops,
                        "cabin": cabin,
                        "from": fromController.text.trim(),
                        "to": toController.text.trim(),
                        "departDate": departDate,
                        "returnDate": returnDate,
                        "adults": adults,
                        "children": children,
                      },
                    ),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.smallCard)),
              ),
              child: const Text('Select Flight'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (!_showResults) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.smallCard),
            boxShadow: AppShadows.soft,
            border: Border.all(color: AppColors.borderSoft),
          ),
          padding: const EdgeInsets.all(22.0),
          child: Column(
            children: [
              Icon(Icons.search, size: 36, color: AppColors.textSecondary),
              const SizedBox(height: 12),
              Text('Enter your travel details above to search for flights.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyM
                      .copyWith(color: AppColors.textPrimary)),
            ],
          ),
        ),
      );
    }

    // Build mock results from the last search
    return Column(
      children: [
        const SizedBox(height: 10),
        ..._searchResults.map((f) {
          return _mockFlightCard(
            f['airline'] as String,
            f['timeFrom'] as String,
            f['timeTo'] as String,
            (f['price'] as int).toString(),
            stops: f['stops'] as String,
            cabin: f['cabin'] as String,
          );
        }),
        const SizedBox(height: 60),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Book Your Flight',
            style:
                AppTextStyles.headingM.copyWith(color: AppColors.primaryDark)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.background,
        iconTheme: const IconThemeData(color: AppColors.primaryDark),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSearchCard(),
            _buildResults(),
          ],
        ),
      ),
    );
  }
}
