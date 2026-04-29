import 'package:flutter/material.dart';
import 'bookings_store.dart';
import 'theme.dart';

class BookingConfirmationPage extends StatelessWidget {
  final String airline;
  final String timeFrom;
  final String timeTo;
  final String price; // e.g. "250"
  final String stops;
  final String cabin;
  final String from;
  final String to;
  final String departDate;
  final String returnDate;
  final int adults;
  final int children;

  const BookingConfirmationPage({
    super.key,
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
  });

  factory BookingConfirmationPage.fromMap(Map data) {
    return BookingConfirmationPage(
      airline: data["airline"],
      timeFrom: data["timeFrom"],
      timeTo: data["timeTo"],
      price: data["price"],
      stops: data["stops"],
      cabin: data["cabin"],
      from: data["from"],
      to: data["to"],
      departDate: data["departDate"],
      returnDate: data["returnDate"],
      adults: data["adults"],
      children: data["children"],
    );
  }

  // ---------- MOCK PAYMENT DIALOG ----------
  Future<void> _showFakePaymentDialog(BuildContext context) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top icon
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.lock_outline,
                      color: AppColors.primary, size: 28),
                ),
                const SizedBox(height: 16),

                // Title
                Text(
                  'Mock Payment Gateway',
                  style: AppTextStyles.headingM
                      .copyWith(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                // Subtitle
                Text(
                  'This is a demo payment screen.\n'
                  'Use it to simulate success or failure — no real money is charged.',
                  style: AppTextStyles.bodyM
                      .copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                // Amount + route
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(AppRadii.smallCard),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Payable amount',
                          style: AppTextStyles.bodyM
                              .copyWith(color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text('\$$price',
                          style: AppTextStyles.headingL.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary)),
                      const SizedBox(height: 6),
                      Text('$from → $to',
                          style: AppTextStyles.bodyM
                              .copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Fake payment methods row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: const [
                    _PaymentMethodChip(
                        icon: Icons.account_balance_wallet_outlined,
                        label: 'UPI'),
                    _PaymentMethodChip(icon: Icons.credit_card, label: 'Card'),
                    _PaymentMethodChip(
                        icon: Icons.account_balance_outlined,
                        label: 'Netbanking'),
                  ],
                ),

                const SizedBox(height: 20),

                // Buttons row
                Row(
                  children: [
                    // Fail button
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: BorderSide(
                            color: Colors.red.withOpacity(0.6),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          Navigator.pop(dialogCtx);
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Payment failed (simulated for demo).')));
                        },
                        child: const Text('Fail',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Success button
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.textOnDark,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          Navigator.pop(dialogCtx);
                          _confirmBooking(context);
                        },
                        child: const Text('Success',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------- CREATE & SAVE BOOKING LOCALLY + FIRESTORE ----------
  void _confirmBooking(BuildContext context) {
    final booking = BookingModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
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
      paid: true, // mark as paid because we simulated success
      paymentId: 'MOCK', // you can show this later if needed
    );

    BookingsStore().addBooking(booking);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Booking confirmed (mock payment successful).'),
      ),
    );

    Navigator.pop(context); // go back to previous screen
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    final travellersText = children > 0
        ? '${adults + children} travellers • '
            '$adults adult${adults == 1 ? '' : 's'}, '
            '$children child${children == 1 ? '' : 'ren'}'
        : '$adults adult${adults == 1 ? '' : 's'}';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Confirm Booking',
            style:
                AppTextStyles.headingM.copyWith(color: AppColors.primaryDark)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.background,
        iconTheme: const IconThemeData(color: AppColors.primaryDark),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.smallCard),
            boxShadow: AppShadows.soft,
          ),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              /// FLIGHT HEADER
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.flight_takeoff, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(airline,
                            style: AppTextStyles.bodyL
                                .copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text('$from → $to',
                            style: AppTextStyles.bodyM
                                .copyWith(color: AppColors.textSecondary)),
                        const SizedBox(height: 2),
                        Text('$cabin • $stops',
                            style: AppTextStyles.bodyM.copyWith(
                                color: AppColors.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('\$$price',
                          style: AppTextStyles.headingM.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 16),
              Divider(color: AppColors.textSecondary.withOpacity(0.12)),
              const SizedBox(height: 12),

              /// TIME & ROUTE ROW
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(timeFrom,
                          style: AppTextStyles.bodyL
                              .copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(from,
                          style: AppTextStyles.bodyM
                              .copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                  Column(children: [
                    Icon(Icons.more_horiz,
                        color: AppColors.textSecondary.withOpacity(0.5)),
                    Text(stops,
                        style: AppTextStyles.bodyM.copyWith(
                            color: AppColors.textSecondary, fontSize: 12)),
                  ]),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(timeTo,
                        style: AppTextStyles.bodyL
                            .copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(to,
                        style: AppTextStyles.bodyM
                            .copyWith(color: AppColors.textSecondary)),
                  ]),
                ],
              ),

              const SizedBox(height: 16),
              Divider(color: AppColors.textSecondary.withOpacity(0.12)),
              const SizedBox(height: 8),

              // --- DETAILS LIST ---
              _infoRow('Departure date', departDate),
              if (returnDate.isNotEmpty) _infoRow('Return date', returnDate),
              _infoRow('Travellers', travellersText),

              const Spacer(),

              /// SIMULATED PAYMENT BUTTON
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textOnDark,
                    minimumSize: const Size.fromHeight(48),
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => _showFakePaymentDialog(context),
                  child: Text('Pay & Confirm',
                      style: AppTextStyles.bodyL
                          .copyWith(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Expanded(
              child: Text(label,
                  style: AppTextStyles.bodyM
                      .copyWith(fontWeight: FontWeight.w600))),
          Flexible(
              child: Text(value,
                  textAlign: TextAlign.right, style: AppTextStyles.bodyM)),
        ],
      ),
    );
  }
}

/// Small pill-like chip to show fake payment methods
class _PaymentMethodChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _PaymentMethodChip({Key? key, required this.icon, required this.label})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(label,
              style:
                  AppTextStyles.bodyM.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
