import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'bookings_store.dart';

class BookingTicketPage extends StatelessWidget {
  final BookingModel booking;

  BookingTicketPage({super.key, required this.booking});

  final DateFormat _fmtDateTime = DateFormat('dd MMM yyyy • HH:mm');

  void _shareTicket() {
    final buffer = StringBuffer();
    buffer.writeln('✈️ Flight Ticket');
    buffer.writeln('Airline: ${booking.airline}');
    buffer.writeln('Route: ${booking.from} → ${booking.to}');
    buffer.writeln('Departure: ${booking.departDate}');
    if (booking.returnDate.isNotEmpty) {
      buffer.writeln('Return: ${booking.returnDate}');
    }
    buffer.writeln(
        'Travellers: ${booking.totalPassengers} (Adults: ${booking.adults}, Children: ${booking.children})');
    buffer.writeln('Fare: \$${booking.price}');
    buffer.writeln(
        'Status: ${booking.paid ? 'Paid (mock gateway)' : 'Not paid'}');
    buffer.writeln('Booked on: ${_fmtDateTime.format(booking.createdAt)}');
    buffer.writeln('\nGenerated from DiscoverEase Travel Planner');

    Share.share(buffer.toString(),
        subject: 'Flight ticket – ${booking.airline}');
  }

  ({Color bg, Color fg, IconData icon}) _airlineVisual(ColorScheme cs) {
    final name = booking.airline.toLowerCase();

    if (name.contains('bluejet')) {
      return (
        bg: Colors.blue.shade50,
        fg: Colors.blue.shade700,
        icon: Icons.flight_takeoff,
      );
    } else if (name.contains('global')) {
      return (
        bg: Colors.teal.shade50,
        fg: Colors.teal.shade700,
        icon: Icons.public,
      );
    } else if (name.contains('premium')) {
      return (
        bg: Colors.purple.shade50,
        fg: Colors.purple.shade700,
        icon: Icons.workspace_premium_outlined,
      );
    } else if (name.contains('swift') || name.contains('aeroswift')) {
      return (
        bg: Colors.orange.shade50,
        fg: Colors.orange.shade700,
        icon: Icons.bolt_outlined,
      );
    }

    // default
    return (
      bg: cs.primary.withOpacity(0.12),
      fg: cs.primary,
      icon: Icons.flight,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final visual = _airlineVisual(cs);

    final travellersText = booking.children > 0
        ? '${booking.totalPassengers} travellers • '
            '${booking.adults} adult${booking.adults == 1 ? '' : 's'}, '
            '${booking.children} child${booking.children == 1 ? '' : 'ren'}'
        : '${booking.adults} adult${booking.adults == 1 ? '' : 's'}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Ticket'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Ticket card
              Container(
                width: 420,
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                  border: Border.all(
                    color: cs.outline.withOpacity(0.2),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // TOP PART
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Airline + price
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: visual.bg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  visual.icon,
                                  color: visual.fg,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      booking.airline,
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      booking.cabin,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: cs.onSurface.withOpacity(0.65),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '\$${booking.price}',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: cs.primary,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Route + codes
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _airportColumn(
                                code: booking.from,
                                label: 'From',
                                alignEnd: false,
                              ),
                              Expanded(
                                child: Column(
                                  children: [
                                    const Icon(Icons.flight_takeoff, size: 22),
                                    const SizedBox(height: 4),
                                    Container(
                                      height: 1,
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 8),
                                      decoration: BoxDecoration(
                                        border: Border(
                                          top: BorderSide(
                                            color: cs.outline.withOpacity(0.4),
                                            style: BorderStyle.solid,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _airportColumn(
                                code: booking.to,
                                label: 'To',
                                alignEnd: true,
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Dates row
                          Row(
                            children: [
                              Expanded(
                                child: _infoBlock(
                                  context,
                                  title: 'Departure',
                                  value: booking.departDate,
                                  icon: Icons.today_outlined,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: booking.returnDate.isEmpty
                                    ? _infoBlock(
                                        context,
                                        title: 'Trip type',
                                        value: 'One-way',
                                        icon: Icons.arrow_forward,
                                      )
                                    : _infoBlock(
                                        context,
                                        title: 'Return',
                                        value: booking.returnDate,
                                        icon: Icons.event_repeat_outlined,
                                      ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          _infoBlock(
                            context,
                            title: 'Passengers',
                            value: travellersText,
                            icon: Icons.people_alt_outlined,
                          ),
                        ],
                      ),
                    ),

                    // PERFORATED DIVIDER
                    _PerforatedDivider(),

                    // BOTTOM PART
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.verified_outlined,
                                  size: 18,
                                  color:
                                      booking.paid ? Colors.green : cs.primary),
                              const SizedBox(width: 6),
                              Text(
                                booking.paid
                                    ? 'Status: Paid (mock gateway)'
                                    : 'Status: Not paid',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: booking.paid
                                      ? Colors.green.shade700
                                      : cs.onSurface.withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Booked on: ${_fmtDateTime.format(booking.createdAt)}',
                            style: textTheme.bodySmall?.copyWith(
                              color: cs.onSurface.withOpacity(0.7),
                            ),
                          ),
                          if (booking.paymentId != null &&
                              booking.paymentId!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Payment ref: ${booking.paymentId}',
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurface.withOpacity(0.7),
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              'DiscoverEase • Demo ticket',
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurface.withOpacity(0.4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Share button
              SizedBox(
                width: 420,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('Share Ticket'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: cs.onPrimary,
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _shareTicket,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _airportColumn({
    required String code,
    required String label,
    required bool alignEnd,
  }) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          code,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _infoBlock(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
  }) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: cs.surfaceVariant.withOpacity(0.35),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: cs.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.bodySmall?.copyWith(
                    color: cs.onSurface.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PerforatedDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 28,
      child: Row(
        children: [
          const SizedBox(width: 18),
          Container(
            width: 16,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  spreadRadius: 4,
                  blurRadius: 0,
                  offset: const Offset(-2, 0),
                ),
              ],
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                const dashWidth = 5.0;
                const dashSpace = 4.0;
                final dashCount =
                    (constraints.maxWidth / (dashWidth + dashSpace)).floor();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(dashCount, (_) {
                    return Container(
                      width: dashWidth,
                      height: 1,
                      color: cs.outline.withOpacity(0.4),
                    );
                  }),
                );
              },
            ),
          ),
          Container(
            width: 16,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  spreadRadius: 4,
                  blurRadius: 0,
                  offset: const Offset(2, 0),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
        ],
      ),
    );
  }
}
