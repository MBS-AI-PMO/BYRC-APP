import 'package:flutter/material.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_fonts.dart';
import '../../../utils/app_sizes.dart';
import '../../../models/user_booking_model.dart';

class BookingCard extends StatelessWidget {
  final UserBookingModel booking;

  const BookingCard({
    super.key,
    required this.booking,
  });

  Color _getStatusColor() {
    switch (booking.status) {
      case BookingStatus.upcoming:
        return AppColors.primaryBlue;
      case BookingStatus.inProgress:
        return Colors.orange;
      case BookingStatus.delayed:
        return Colors.red;
      case BookingStatus.completed:
        return AppColors.primaryGreen;
    }
  }

  String _getStatusText() {
    switch (booking.status) {
      case BookingStatus.upcoming:
        return 'Upcoming';
      case BookingStatus.inProgress:
        return 'In Progress';
      case BookingStatus.delayed:
        return 'Delayed';
      case BookingStatus.completed:
        return 'Completed';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.p16),
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: booking.imageUrl != null
                    ? Image.network(
                        booking.imageUrl!, 
                        width: 60, 
                        height: 60, 
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 60,
                            height: 60,
                            color: AppColors.cardBorder,
                            child: const Icon(Icons.person, color: AppColors.textSecondary),
                          );
                        },
                      )
                    : Container(color: AppColors.backgroundGrey, width: 60, height: 60),
              ),
              const SizedBox(width: AppSizes.p16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          booking.counsellorName,
                          style: AppFonts.sectionHeading,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getStatusColor().withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _getStatusText(),
                            style: AppFonts.expertiseTag.copyWith(
                              color: _getStatusColor(),
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      booking.serviceType,
                      style: AppFonts.welcomeLabel.copyWith(color: AppColors.primaryGreen, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 32),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Text(
                      '${booking.dateTime.day} ${_getMonthName(booking.dateTime.month)}, ${booking.dateTime.year}',
                      style: AppFonts.detailLabel,
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.access_time, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Text(
                      '${booking.dateTime.hour}:${booking.dateTime.minute.toString().padLeft(2, '0')} ${booking.dateTime.hour >= 12 ? 'PM' : 'AM'}',
                      style: AppFonts.detailLabel,
                    ),
                  ],
                ),
                SizedBox(
                  height: 30,
                  child: TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(50, 30),
                    ),
                    child: const Text('Details', style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }
}
