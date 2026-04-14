import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import '../../utils/app_sizes.dart';
import '../../models/user_booking_model.dart';
import 'widgets/booking_card.dart';
import '../../widgets/custom_gradient_appbar.dart';

class MyBookingsView extends StatefulWidget {
  const MyBookingsView({super.key});

  @override
  State<MyBookingsView> createState() => _MyBookingsViewState();
}

class _MyBookingsViewState extends State<MyBookingsView> {
  int _selectedTabIndex = 0;
  final List<String> _tabs = ['All', 'Upcoming', 'Progress', 'Delayed'];

  List<UserBookingModel> _getFilteredBookings() {
    if (_selectedTabIndex == 0) return mockBookings;
    
    BookingStatus targetStatus;
    switch (_selectedTabIndex) {
      case 1:
        targetStatus = BookingStatus.upcoming;
        break;
      case 2:
        targetStatus = BookingStatus.inProgress;
        break;
      case 3:
        targetStatus = BookingStatus.delayed;
        break;
      default:
        return mockBookings;
    }
    
    return mockBookings.where((b) => b.status == targetStatus).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredBookings = _getFilteredBookings();

    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: const CustomGradientAppBar(title: 'MY BOOKINGS'),
      body: Column(
        children: [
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
                      '${mockBookings.length}',
                      style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                    const Icon(Icons.calendar_month, color: Colors.white24, size: 48),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Manage and track your expert consultations',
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
            child: filteredBookings.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_busy, size: 64, color: Colors.grey.withOpacity(0.5)),
                        const SizedBox(height: 16),
                        Text(
                          'No ${_tabs[_selectedTabIndex].toLowerCase()} bookings found',
                          style: AppFonts.welcomeLabel,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(AppSizes.p16),
                    itemCount: filteredBookings.length,
                    itemBuilder: (context, index) {
                      return BookingCard(booking: filteredBookings[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
