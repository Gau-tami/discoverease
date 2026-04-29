import 'package:flutter/material.dart';
import 'theme.dart';
import 'main_screen.dart';

class PaymentSuccessPage extends StatelessWidget {
  final String method;
  final String ticketId;

  const PaymentSuccessPage({
    super.key,
    required this.method,
    required this.ticketId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Container(
          width: 350,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppShadows.soft,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// Success Icon
              Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  size: 40,
                  color: Colors.green,
                ),
              ),

              const SizedBox(height: 20),

              /// Title
              Text(
                "Payment Successful!",
                style: AppTextStyles.bodyL.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              /// Subtitle
              Text(
                "Your booking has been confirmed.\nYou'll receive a confirmation email shortly. \nTicket ID: $ticketId\nPayment Method: ${method.toUpperCase()}",
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyM.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 24),

              /// Continue Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MainScreen(startIndex: 2),
                      ),
                      (route) => false,
                    );
                  },
                  child: const Text("Continue to Booking Dashboard"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
