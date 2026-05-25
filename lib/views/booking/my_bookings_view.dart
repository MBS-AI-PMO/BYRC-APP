import 'package:flutter/material.dart';
import '../../data/services/booking_api_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import '../../utils/app_sizes.dart';
import '../../models/user_booking_model.dart';
import 'widgets/booking_card.dart';
import 'widgets/session_feedback_sheet.dart';
import '../../widgets/custom_gradient_appbar.dart';
import '../../utils/booking_session_logic.dart';

class MyBookingsView extends StatefulWidget {
  const MyBookingsView({super.key});

  @override
  State<MyBookingsView> createState() => _MyBookingsViewState();
}

class _MyBookingsViewState extends State<MyBookingsView> {
  final BookingApiService _bookingApiService = BookingApiService();
  int _selectedTabIndex = 0;
  final List<String> _tabs = ['Applications', 'Bookings'];
  Stream<Map<String, List<UserBookingModel>>> _bookingsStream = const Stream.empty();
  final Set<String> _autoFeedbackPromptedIds = {};
  bool _pendingMandatoryFeedback = false;

  @override
  void initState() {
    super.initState();
    _bookingsStream = _bookingsDataStream();
  }

  void _refreshBookings() {
    setState(() {
      _bookingsStream = _bookingsDataStream();
    });
  }

  void _maybePromptMandatoryFeedback(List<UserBookingModel> bookings) {
    if (_pendingMandatoryFeedback || !mounted) return;
    for (final booking in bookings) {
      if (_autoFeedbackPromptedIds.contains(booking.id)) continue;
      if (!BookingSessionLogic.needsFeedback(booking)) continue;
      _pendingMandatoryFeedback = true;
      _autoFeedbackPromptedIds.add(booking.id);
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        _pendingMandatoryFeedback = false;
        await SessionFeedbackSheet.show(
          context,
          booking: booking,
          mandatory: true,
          onSuccess: _refreshBookings,
        );
      });
      break;
    }
  }

  List<Map<String, dynamic>> _extractList(dynamic response, List<String> keys) {
    if (response is! Map<String, dynamic>) return const [];
    final data = response['data'];

    dynamic raw;
    for (final key in keys) {
      if (response[key] is List) {
        raw = response[key];
        break;
      }
      if (data is Map<String, dynamic> && data[key] is List) {
        raw = data[key];
        break;
      }
    }
    raw ??= data is List ? data : null;

    if (raw is! List) return const [];
    return raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList();
  }

  bool _isBookingsTabStatus(String key) {
    const bookingKeys = <String>{
      'approved',
      'upcoming',
      'in_progress',
      'delayed',
      'resulting',
      'completed',
    };
    return bookingKeys.contains(key);
  }

  Future<Map<String, List<UserBookingModel>>> _loadBookingsData() async {
    try {
      final bookingsResponse = await _bookingApiService.getBookings();
      final bookingList = _extractList(bookingsResponse, const ['bookings', 'data']);
      final applicationTabItems = <UserBookingModel>[];
      final bookingTabItems = <UserBookingModel>[];

      for (final item in bookingList) {
        final model = UserBookingModel.fromApi(item, sourceType: 'booking');
        if (_isBookingsTabStatus(model.statusKey)) {
          bookingTabItems.add(model);
        } else {
          applicationTabItems.add(
            UserBookingModel.fromApi(item, sourceType: 'application'),
          );
        }
      }

      final dedupedApplications = <String, UserBookingModel>{};
      for (final item in applicationTabItems) {
        final existing = dedupedApplications[item.id];
        if (existing == null) {
          dedupedApplications[item.id] = item;
          continue;
        }
        if (existing.sourceType == 'application') continue;
        if (item.sourceType == 'application') {
          dedupedApplications[item.id] = item;
        }
      }

      final dedupedBookings = <String, UserBookingModel>{};
      for (final item in bookingTabItems) {
        final existing = dedupedBookings[item.id];
        if (existing == null) {
          dedupedBookings[item.id] = item;
          continue;
        }
        if (existing.sourceType == 'booking') continue;
        if (item.sourceType == 'booking') {
          dedupedBookings[item.id] = item;
        }
      }

      final finalApplications = dedupedApplications.values.toList()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
      final finalBookings = dedupedBookings.values.toList()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

      return {
        'applications': finalApplications,
        'bookings': finalBookings,
      };
    } catch (_) {
      return {
        'applications': const <UserBookingModel>[],
        'bookings': const <UserBookingModel>[],
      };
    }
  }

  Stream<Map<String, List<UserBookingModel>>> _bookingsDataStream() async* {
    yield await _loadBookingsData();
    while (mounted) {
      await Future.delayed(const Duration(seconds: 8));
      if (!mounted) break;
      yield await _loadBookingsData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: const CustomGradientAppBar(title: 'MY BOOKINGS'),
      body: StreamBuilder<Map<String, List<UserBookingModel>>>(
        stream: _bookingsStream,
        initialData: const {
          'applications': <UserBookingModel>[],
          'bookings': <UserBookingModel>[],
        },
        builder: (context, snapshot) {
          final data = snapshot.data ??
              const {
                'applications': <UserBookingModel>[],
                'bookings': <UserBookingModel>[],
              };
          final applications = data['applications'] ?? const <UserBookingModel>[];
          final bookings = data['bookings'] ?? const <UserBookingModel>[];
          final activeList = _selectedTabIndex == 0 ? applications : bookings;
          final total = applications.length + bookings.length;

          if (snapshot.connectionState == ConnectionState.active && bookings.isNotEmpty) {
            _maybePromptMandatoryFeedback(bookings);
          }

          return Column(children: [
          // Header Summary Card
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(AppSizes.p16),
            padding: const EdgeInsets.all(AppSizes.p20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryGreen, AppColors.primaryGreen.withOpacity(0.8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryGreen.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Sessions',
                  style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$total',
                      style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                    const Icon(Icons.calendar_month, color: Colors.white24, size: 48),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Track your applications and confirmed bookings',
                  style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12),
                ),
              ],
            ),
          ),

          // Horizontal Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
            child: Row(
              children: List.generate(_tabs.length, (index) {
                final isSelected = _selectedTabIndex == index;
                return GestureDetector(
                  onTap: () => setState(() => _selectedTabIndex = index),
                  child: Container(
                    margin: const EdgeInsets.only(right: 12, bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primaryGreen : Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        if (isSelected)
                          BoxShadow(
                            color: AppColors.primaryGreen.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          )
                        else
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                      ],
                    ),
                    child: Text(
                      _tabs[index],
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 8),

          // Booking List
          Expanded(
            child: activeList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_busy, size: 64, color: Colors.grey.withOpacity(0.5)),
                        const SizedBox(height: 16),
                        Text(
                          'No ${_tabs[_selectedTabIndex].toLowerCase()} found',
                          style: AppFonts.welcomeLabel,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(AppSizes.p16),
                    itemCount: activeList.length,
                    itemBuilder: (context, index) {
                      return BookingCard(
                        booking: activeList[index],
                        onBookingUpdated: _refreshBookings,
                      );
                    },
                  ),
          ),
        ]);
        },
      ),
    );
  }
}
