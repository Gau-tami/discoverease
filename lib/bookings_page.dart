import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'bookings_store.dart';
import 'booking_ticket_page.dart';
import 'theme.dart';

enum BookingSort { recent, price, airline, departDate }

class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  final _store = BookingsStore();
  final DateFormat _fmtDateTime = DateFormat('dd-MM-yyyy HH:mm');
  final DateFormat _fmtDate = DateFormat('dd-MM-yyyy');

  // which sort chip is active
  BookingSort _currentSort = BookingSort.recent;

  // which card is expanded
  String? _expandedId;

  // which card is "pressed" for long-press animation
  String? _pressedBookingId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _store.loadFromFirestore();
  }

  DateTime _parseDepartDate(String value) {
    try {
      return _fmtDate.parse(value);
    } catch (_) {
      return DateTime(1970);
    }
  }

  // ------- DELETE CONFIRMATION (B) -------

  Future<void> _confirmDelete(BuildContext context, BookingModel b) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete booking?'),
        content: Text(
          'This will remove the booking for ${b.airline}\n'
          '${b.from} → ${b.to}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.textOnDark),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (result == true) {
      await _store.deleteBooking(b);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Booking deleted')));
    }
  }

  // ------- SORTING HELPERS (D) -------

  void _changeSort(BookingSort sort) {
    if (_currentSort == sort) return;
    setState(() => _currentSort = sort);
  }

  List<BookingModel> _sorted(List<BookingModel> input) {
    final list = List<BookingModel>.from(input);

    switch (_currentSort) {
      case BookingSort.recent:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case BookingSort.price:
        double _p(BookingModel x) =>
            double.tryParse(x.price) ?? double.infinity;
        list.sort((a, b) => _p(a).compareTo(_p(b)));
        break;
      case BookingSort.airline:
        list.sort((a, b) => a.airline.toLowerCase().compareTo(
              b.airline.toLowerCase(),
            ));
        break;
      case BookingSort.departDate:
        list.sort((a, b) => _parseDepartDate(a.departDate)
            .compareTo(_parseDepartDate(b.departDate)));
        break;
    }

    return list;
  }

  // ------- AIRLINE ICONS (E) -------

  ({Color bg, Color fg, IconData icon}) _airlineVisual(
      ColorScheme cs, String airline) {
    final lower = airline.toLowerCase();

    if (lower.contains('bluejet')) {
      return (
        bg: Colors.blue.shade50,
        fg: Colors.blue.shade700,
        icon: Icons.flight_takeoff,
      );
    } else if (lower.contains('global')) {
      return (
        bg: Colors.teal.shade50,
        fg: Colors.teal.shade700,
        icon: Icons.public,
      );
    } else if (lower.contains('premium')) {
      return (
        bg: Colors.purple.shade50,
        fg: Colors.purple.shade700,
        icon: Icons.workspace_premium_outlined,
      );
    } else if (lower.contains('swift')) {
      return (
        bg: Colors.orange.shade50,
        fg: Colors.orange.shade700,
        icon: Icons.bolt_outlined,
      );
    }

    // default
    return (
      bg: AppColors.primary.withOpacity(0.12),
      fg: AppColors.primary,
      icon: Icons.flight,
    );
  }

  // ------- UI -------

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ValueListenableBuilder<int>(
      valueListenable: _store.refreshTrigger,
      builder: (context, _, __) {
        final items = _sorted(_store.bookings);

        // EMPTY STATE
        if (items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadii.smallCard),
                  boxShadow: AppShadows.soft,
                ),
                padding: const EdgeInsets.all(20.0),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.flight, size: 40, color: AppColors.textSecondary),
                  const SizedBox(height: 14),
                  Text('No bookings yet',
                      style: AppTextStyles.headingM
                          .copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(
                      'Search for a flight, tap “Pay & Confirm” on the mock payment screen, and your booking will appear here.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyM
                          .copyWith(color: AppColors.textSecondary)),
                ]),
              ),
            ),
          );
        }

        return Column(
          children: [
            // -------- SORT CHIPS ROW (D) ----------
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _SortChip(
                      label: 'Recent',
                      selected: _currentSort == BookingSort.recent,
                      onTap: () => _changeSort(BookingSort.recent),
                    ),
                    _SortChip(
                      label: 'Price',
                      selected: _currentSort == BookingSort.price,
                      onTap: () => _changeSort(BookingSort.price),
                    ),
                    _SortChip(
                      label: 'Airline',
                      selected: _currentSort == BookingSort.airline,
                      onTap: () => _changeSort(BookingSort.airline),
                    ),
                    _SortChip(
                      label: 'Departure date',
                      selected: _currentSort == BookingSort.departDate,
                      onTap: () => _changeSort(BookingSort.departDate),
                    ),
                  ],
                ),
              ),
            ),

            Expanded(
              child: ListView.separated(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, idx) {
                  final b = items[idx];
                  final isExpanded = _expandedId == b.id;
                  final visual = _airlineVisual(cs, b.airline);
                  final isPressed = _pressedBookingId == b.id;

                  // nice staggered animation
                  final animationDuration =
                      Duration(milliseconds: 260 + (idx * 40).clamp(0, 200));

                  // travellers line
                  final travellersText = b.children > 0
                      ? '${b.totalPassengers} travellers • '
                          '${b.adults} adult${b.adults == 1 ? '' : 's'}, '
                          '${b.children} child${b.children == 1 ? '' : 'ren'}'
                      : '${b.adults} adult${b.adults == 1 ? '' : 's'}';

                  return AnimatedSlide(
                    duration: animationDuration,
                    curve: Curves.easeOutCubic,
                    offset: const Offset(0, 0.06),
                    child: AnimatedOpacity(
                      duration: animationDuration,
                      curve: Curves.easeOut,
                      opacity: 1,
                      child: AnimatedScale(
                        // 🔹 slight shrink when long-pressed
                        scale: isPressed ? 0.97 : 1.0,
                        duration: const Duration(milliseconds: 120),
                        curve: Curves.easeOut,
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: AppShadows.soft,
                            border: Border.all(color: AppColors.borderSoft),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => setState(
                                () => _expandedId = isExpanded ? null : b.id),
                            onLongPress: () async {
                              // 🔹 trigger small scale animation, then dialog
                              setState(() => _pressedBookingId = b.id);
                              await Future.delayed(
                                  const Duration(milliseconds: 140));
                              setState(() => _pressedBookingId = null);
                              _confirmDelete(context, b);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOut,
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // ---------- HEADER ROW ----------
                                    Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Icon
                                          Container(
                                              width: 40,
                                              height: 40,
                                              decoration: BoxDecoration(
                                                  color: visual.bg,
                                                  shape: BoxShape.circle),
                                              child: Icon(visual.icon,
                                                  color: visual.fg)),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(children: [
                                                    Expanded(
                                                        child: Text(b.airline,
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: AppTextStyles
                                                                .bodyL
                                                                .copyWith(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700))),
                                                    const SizedBox(width: 6),
                                                    Text('\$${b.price}',
                                                        style: AppTextStyles
                                                            .headingM
                                                            .copyWith(
                                                                color: AppColors
                                                                    .primary)),
                                                  ]),
                                                  const SizedBox(height: 6),
                                                  Text('${b.from}  →  ${b.to}',
                                                      style: AppTextStyles.bodyM
                                                          .copyWith(
                                                              color: AppColors
                                                                  .textSecondary)),
                                                ]),
                                          ),
                                          const SizedBox(width: 8),
                                          Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                if (b.paid)
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 8,
                                                        vertical: 3),
                                                    decoration: BoxDecoration(
                                                        color: AppColors.success
                                                            .withOpacity(0.12),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(999)),
                                                    child: Text('Paid (mock)',
                                                        style: AppTextStyles
                                                            .label
                                                            .copyWith(
                                                                color: AppColors
                                                                    .success)),
                                                  ),
                                                const SizedBox(height: 4),
                                                Text(
                                                    _fmtDateTime
                                                        .format(b.createdAt),
                                                    style: AppTextStyles.bodyM
                                                        .copyWith(
                                                            color: AppColors
                                                                .textSecondary,
                                                            fontSize: 11)),
                                              ]),
                                        ]),

                                    // ---------- EXPANDED CONTENT (C) ----------
                                    AnimatedCrossFade(
                                      firstChild: const SizedBox.shrink(),
                                      secondChild: Padding(
                                        padding:
                                            const EdgeInsets.only(top: 10.0),
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const SizedBox(height: 4),
                                              Row(children: [
                                                Icon(Icons.today_outlined,
                                                    size: 16,
                                                    color: AppColors
                                                        .textSecondary),
                                                const SizedBox(width: 6),
                                                Text('Depart: ${b.departDate}',
                                                    style: AppTextStyles.bodyM
                                                        .copyWith(
                                                            color: AppColors
                                                                .textSecondary))
                                              ]),
                                              if (b.returnDate.isNotEmpty) ...[
                                                const SizedBox(height: 4),
                                                Row(children: [
                                                  Icon(
                                                      Icons
                                                          .event_repeat_outlined,
                                                      size: 16,
                                                      color: AppColors
                                                          .textSecondary),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                      'Return: ${b.returnDate}',
                                                      style: AppTextStyles.bodyM
                                                          .copyWith(
                                                              color: AppColors
                                                                  .textSecondary))
                                                ]),
                                              ],
                                              const SizedBox(height: 6),
                                              Row(children: [
                                                Icon(Icons.people_alt_outlined,
                                                    size: 16,
                                                    color: AppColors
                                                        .textSecondary),
                                                const SizedBox(width: 6),
                                                Expanded(
                                                    child: Text(travellersText,
                                                        style: AppTextStyles
                                                            .bodyM
                                                            .copyWith(
                                                                color: AppColors
                                                                    .textSecondary)))
                                              ]),
                                              const SizedBox(height: 10),

                                              // VIEW TICKET BUTTON
                                              SizedBox(
                                                width: double.infinity,
                                                child: OutlinedButton.icon(
                                                  icon: const Icon(
                                                      Icons
                                                          .confirmation_number_outlined,
                                                      size: 18),
                                                  label:
                                                      const Text('View Ticket'),
                                                  style: OutlinedButton.styleFrom(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          vertical: 10),
                                                      shape:
                                                          RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          10))),
                                                  onPressed: () => Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                          builder: (_) =>
                                                              BookingTicketPage(
                                                                  booking: b))),
                                                ),
                                              ),
                                            ]),
                                      ),
                                      crossFadeState: isExpanded
                                          ? CrossFadeState.showSecond
                                          : CrossFadeState.showFirst,
                                      duration:
                                          const Duration(milliseconds: 200),
                                    ),
                                  ]),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

// Simple pill-like chip for sort bar
class _SortChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SortChip(
      {Key? key,
      required this.label,
      required this.selected,
      required this.onTap})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primary.withOpacity(0.16),
        labelStyle: TextStyle(
            color: selected ? AppColors.primary : AppColors.textSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400),
      ),
    );
  }
}
