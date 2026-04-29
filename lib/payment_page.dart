
import 'package:flutter/material.dart';
import 'payment_success_page.dart';
import 'theme.dart';
import 'bookings_store.dart';

class PaymentPage extends StatefulWidget {
  final Map<String, dynamic> bookingData;

  const PaymentPage({super.key, required this.bookingData});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  // =========================================================
  // STATE
  // =========================================================

  int step = 0; // 0=Contact,1=Payment,2=Billing,3=Summary
  bool agree = false;
  String method = "card";
  bool isPaying = false;

  // =========================================================
  // FORM KEYS
  // =========================================================

  final _contactKey = GlobalKey<FormState>();
  final _paymentKey = GlobalKey<FormState>();
  final _billingKey = GlobalKey<FormState>();

  // =========================================================
  // CONTROLLERS
  // =========================================================

  final firstCtrl = TextEditingController();
  final lastCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();

  final cardNameCtrl = TextEditingController();
  final cardNumberCtrl = TextEditingController();
  final expiryCtrl = TextEditingController();
  final cvvCtrl = TextEditingController();
  final upiCtrl = TextEditingController();

  final streetCtrl = TextEditingController();
  final cityCtrl = TextEditingController();
  final stateCtrl = TextEditingController();
  final zipCtrl = TextEditingController();

  // ===============================
  // CARD FORMATTERS
  // ===============================

  String formatCard(String input) {
    input = input.replaceAll(RegExp(r'\D'), '');
    return input
        .replaceAllMapped(RegExp(r'.{1,4}'), (match) => "${match.group(0)} ")
        .trim();
  }

  String formatExpiry(String input) {
    input = input.replaceAll(RegExp(r'\D'), '');
    if (input.length <= 2) return input;
    return "${input.substring(0, 2)}/${input.substring(2, input.length.clamp(2, 4))}";
  }

  bool luhnCheck(String input) {
    input = input.replaceAll(RegExp(r'\D'), '');
    int sum = 0;
    bool alt = false;

    for (int i = input.length - 1; i >= 0; i--) {
      int n = int.parse(input[i]);
      if (alt) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
      alt = !alt;
    }

    return sum % 10 == 0;
  }

  bool isValidUpi(String input) {
    return RegExp(r'^[\w.-]+@[\w]+$').hasMatch(input);
  }

  bool isExpiryValid(String value) {
    if (value.length != 5) return false;
    final parts = value.split('/');
    final month = int.tryParse(parts[0]);
    final year = int.tryParse("20${parts[1]}");

    if (month == null || year == null) return false;
    if (month < 1 || month > 12) return false;

    final now = DateTime.now();
    final expiryDate = DateTime(year, month + 1, 0);
    return expiryDate.isAfter(now);
  }

  // =========================================================
  // NAVIGATION
  // =========================================================

  void next() {
    if (step == 0 && !_contactKey.currentState!.validate()) return;
    /*  if (step == 1 && method == "card" && !_paymentKey.currentState!.validate())
      return; */
    if (step == 1) {
      if (method == "card" && !_paymentKey.currentState!.validate()) return;
      if (method == "upi" && !isValidUpi(upiCtrl.text)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Enter valid UPI ID")),
        );
        return;
      }
    }
    if (step == 2 && !_billingKey.currentState!.validate()) return;

    setState(() => step++);
  }

  void back() {
    if (step == 0) {
      Navigator.pop(context);
    } else {
      setState(() => step--);
    }
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    final data = widget.bookingData;

    return WillPopScope(
      onWillPop: () async => !isPaying,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          automaticallyImplyLeading: !isPaying,
          title: const Text("Complete Your Booking"),
          backgroundColor: AppColors.background,
          elevation: 0,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.smallCard),
              boxShadow: AppShadows.soft,
            ),
            child: Column(
              children: [
                _stepIndicator(),
                const SizedBox(height: 24),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) {
                      final slide = Tween<Offset>(
                        begin: const Offset(0.1, 0),
                        end: Offset.zero,
                      ).animate(animation);

                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(position: slide, child: child),
                      );
                    },
                    child: SingleChildScrollView(
                      key: ValueKey(step),
                      child: _stepContent(data),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (step != 3) _navButtons()
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // STEP SWITCH
  // =========================================================

  Widget _stepContent(Map data) {
    switch (step) {
      case 0:
        return _contactStep();
      case 1:
        return _paymentStep();
      case 2:
        return _billingStep();
      case 3:
        return _summaryStep(data);
      default:
        return const SizedBox();
    }
  }

  // =========================================================
  // CONTACT STEP
  // =========================================================

  Widget _contactStep() {
    return Form(
      key: _contactKey,
      child: Column(
        children: [
          _sectionTitle(Icons.person_outline, "Contact Information"),
          const SizedBox(height: 20),
          _input(firstCtrl, "First Name", "John",
              validator: (v) => v!.isEmpty ? "Required" : null),
          const SizedBox(height: 14),
          _input(lastCtrl, "Last Name", "Doe",
              validator: (v) => v!.isEmpty ? "Required" : null),
          const SizedBox(height: 14),
          _input(emailCtrl, "Email", "john@example.com",
              keyboard: TextInputType.emailAddress,
              validator: (v) => !RegExp(r'\S+@\S+\.\S+').hasMatch(v ?? "")
                  ? "Invalid email"
                  : null),
          const SizedBox(height: 14),
          _input(phoneCtrl, "Phone", "+1 555 123 4567",
              keyboard: TextInputType.phone,
              validator: (v) => v!.length < 7 ? "Invalid phone" : null),
        ],
      ),
    );
  }

  // =========================================================
  // PAYMENT STEP
  // =========================================================

  Widget _paymentStep() {
    return Form(
      key: _paymentKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(Icons.credit_card_outlined, "Payment Method"),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: _methodButton("card", "Credit Card")),
              const SizedBox(width: 12),
              Expanded(child: _methodButton("upi", "UPI")),
            ],
          ),
          const SizedBox(height: 20),
          if (method == "card") ...[
            _input(
              cardNameCtrl,
              "Cardholder Name",
              "John Doe",
              validator: (v) => v!.isEmpty ? "Required" : null,
            ),
            const SizedBox(height: 14),
            _input(
              cardNumberCtrl,
              "Card Number",
              "1234 5678 9012 3456",
              keyboard: TextInputType.number,
              onChanged: (v) {
                final formatted = formatCard(v);
                cardNumberCtrl.value = TextEditingValue(
                  text: formatted,
                  selection: TextSelection.collapsed(offset: formatted.length),
                );
              },
              validator: (v) =>
                  !luhnCheck(v ?? "") ? "Invalid card number" : null,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _input(
                    expiryCtrl,
                    "Expiry",
                    "MM/YY",
                    keyboard: TextInputType.number,
                    onChanged: (v) {
                      final formatted = formatExpiry(v);
                      expiryCtrl.value = TextEditingValue(
                        text: formatted,
                        selection:
                            TextSelection.collapsed(offset: formatted.length),
                      );
                    },
                    validator: (v) =>
                        !isExpiryValid(v ?? "") ? "Invalid expiry" : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _input(
                    cvvCtrl,
                    "CVV",
                    "123",
                    keyboard: TextInputType.number,
                    obscure: true,
                    validator: (v) => v!.length < 3 ? "Invalid CVV" : null,
                  ),
                ),
              ],
            ),
          ] else ...[
            _input(
              upiCtrl,
              "UPI ID",
              "example@upi",
              validator: (v) =>
                  !isValidUpi(v ?? "") ? "Enter valid UPI ID" : null,
            ),
            const SizedBox(height: 10),
            Text(
              "You will receive a collect request on your UPI app.",
              style: AppTextStyles.bodyM.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ]
        ],
      ),
    );
  }

  // =========================================================
  // BILLING STEP
  // =========================================================

  Widget _billingStep() {
    return Form(
      key: _billingKey,
      child: Column(
        children: [
          _sectionTitle(Icons.location_on_outlined, "Billing Address"),
          const SizedBox(height: 20),
          _input(streetCtrl, "Street Address", "123 Main Street",
              validator: (v) => v!.isEmpty ? "Required" : null),
          const SizedBox(height: 14),
          _input(cityCtrl, "City", "New York",
              validator: (v) => v!.isEmpty ? "Required" : null),
          const SizedBox(height: 14),
          _input(stateCtrl, "State", "NY",
              validator: (v) => v!.isEmpty ? "Required" : null),
          const SizedBox(height: 14),
          _input(zipCtrl, "ZIP Code", "10001",
              validator: (v) => v!.length < 4 ? "Invalid ZIP" : null),
        ],
      ),
    );
  }

  // =========================================================
  // SUMMARY STEP (Matches Your Target UI)
  // =========================================================

  Widget _summaryStep(Map data) {
    final flightPrice = int.parse(data["price"].toString());
    const taxes = 108;
    const fee = 25;
    final total = flightPrice + taxes + fee;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Booking Summary", style: AppTextStyles.headingM),
        const SizedBox(height: 20),
        _priceRow("Flight", flightPrice),
        _priceRow("Taxes & Fees", taxes),
        _priceRow("Booking Fee", fee),
        const Divider(),
        _priceRow("Total", total, bold: true),
        const SizedBox(height: 20),
        Row(
          children: [
            Checkbox(
              value: agree,
              onChanged: (v) => setState(() => agree = v ?? false),
            ),
            const Expanded(
              child: Text("I agree to Terms and Privacy Policy"),
            )
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(onPressed: back, child: const Text("Back")),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: (agree && !isPaying)
                    ? () async {
                        setState(() => isPaying = true);

                        /// show loader
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (_) => const Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                        try {
                          await Future.delayed(const Duration(seconds: 2));
                          final ticketId =
                              "TK${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}";
                          final booking = BookingModel(
                            id: DateTime.now()
                                .millisecondsSinceEpoch
                                .toString(),
                            airline: data["airline"]?.toString() ?? "",
                            timeFrom: data["timeFrom"]?.toString() ?? "",
                            timeTo: data["timeTo"]?.toString() ?? "",
                            price: total.toString(),
                            stops: data["stops"]?.toString() ?? "",
                            cabin: data["cabin"]?.toString() ?? "",
                            from: data["from"]?.toString() ?? "",
                            to: data["to"]?.toString() ?? "",
                            departDate: data["departDate"]?.toString() ?? "",
                            returnDate: data["returnDate"]?.toString() ?? "",
                            adults: data["adults"] ?? 1,
                            children: data["children"] ?? 0,
                            createdAt: DateTime.now(),
                            paid: true,
                            paymentId: method.toUpperCase(),
                          );

                          await BookingsStore().addBooking(booking);

                          if (!mounted) return;

                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          }

                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PaymentSuccessPage(
                                method: method,
                                ticketId: ticketId,
                              ),
                            ),
                          );
                        } catch (e) {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          } // close loader

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Payment failed: $e")),
                          );
                        } finally {
                          if (mounted) setState(() => isPaying = false);
                        }
                      }
                    : null,
                child: Text("Pay \$$total"),
              ),
            ),
          ],
        )
      ],
    );
  }

  // =========================================================
  // REUSABLE WIDGETS
  // =========================================================

  Widget _input(
    TextEditingController controller,
    String label,
    String hint, {
    String? Function(String?)? validator,
    TextInputType? keyboard,
    bool obscure = false,
    Function(String)? onChanged,
  }) {
    return TextFormField(
      enabled: !isPaying,
      controller: controller,
      keyboardType: keyboard,
      obscureText: obscure,
      validator: validator,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: AppColors.surfaceAlt,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _priceRow(String label, int value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: bold ? AppTextStyles.bodyL : AppTextStyles.bodyM),
          Text("\$$value",
              style: bold ? AppTextStyles.bodyL : AppTextStyles.bodyM),
        ],
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String text) => Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(text,
              style: AppTextStyles.bodyL.copyWith(fontWeight: FontWeight.bold)),
        ],
      );

  Widget _navButtons() {
    return Row(
      children: [
        Expanded(
            child: OutlinedButton(
          onPressed: back,
          child: const Text("Back"),
        )),
        const SizedBox(width: 12),
        Expanded(
            child: ElevatedButton(
          onPressed: next,
          child: const Text("Next"),
        )),
      ],
    );
  }

  Widget _methodButton(String id, String label) {
    final selected = method == id;

    return GestureDetector(
      onTap: isPaying ? null : () => setState(() => method = id),
      child: Container(
        height: 45,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(label,
            style: TextStyle(
                color:
                    selected ? AppColors.textOnDark : AppColors.textPrimary)),
      ),
    );
  }

  Widget _stepIndicator() {
    const titles = ["Contact", "Payment", "Billing", "Summary"];

    return Row(
      children: List.generate(titles.length, (i) {
        final active = i <= step;

        return Expanded(
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 6,
                decoration: BoxDecoration(
                  color: active ? AppColors.primary : AppColors.borderSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 6),
              Text(titles[i],
                  style: AppTextStyles.label.copyWith(
                      color:
                          active ? AppColors.primary : AppColors.textSecondary))
            ],
          ),
        );
      }),
    );
  }

  @override
  void dispose() {
    firstCtrl.dispose();
    lastCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    cardNameCtrl.dispose();
    cardNumberCtrl.dispose();
    expiryCtrl.dispose();
    cvvCtrl.dispose();
    streetCtrl.dispose();
    cityCtrl.dispose();
    stateCtrl.dispose();
    zipCtrl.dispose();
    upiCtrl.dispose();
    super.dispose();
  }
}
