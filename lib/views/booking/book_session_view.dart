import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_fonts.dart';
import '../../models/counsellor_model.dart';
import 'review_booking_view.dart';
import '../../widgets/base_scaffold.dart';

class BookSessionView extends StatefulWidget {
  final CounsellorModel counsellor;

  const BookSessionView({
    super.key,
    required this.counsellor,
  });

  @override
  State<BookSessionView> createState() => _BookSessionViewState();
}

class _BookSessionViewState extends State<BookSessionView> {
  DateTime? selectedDate;
  String? selectedTime;
  late DateTime _focusedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedDate = DateTime(now.year, now.month);
    selectedDate = now;
  }

  final List<String> timeSlots = [
    '10:00 AM', '11:30 AM', '01:00 PM',
    '02:00 PM', '03:30 PM', '05:00 PM',
  ];

  final List<String> _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  void _previousMonth() {
    setState(() {
      _focusedDate = DateTime(_focusedDate.year, _focusedDate.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _focusedDate = DateTime(_focusedDate.year, _focusedDate.month + 1);
    });
  }

  bool _isTimeSlotInPast(String timeStr) {
    if (selectedDate == null) return false;
    
    final now = DateTime.now();
    final isToday = selectedDate!.year == now.year && 
                    selectedDate!.month == now.month && 
                    selectedDate!.day == now.day;
    
    if (!isToday) return false;

    try {
      final parts = timeStr.split(' ');
      final timeParts = parts[0].split(':');
      int hour = int.parse(timeParts[0]);
      final int minute = int.parse(timeParts[1]);
      final bool isPM = parts[1] == 'PM';
      
      if (isPM && hour != 12) hour += 12;
      if (!isPM && hour == 12) hour = 0;
      
      final slotTime = DateTime(now.year, now.month, now.day, hour, minute);
      return slotTime.isBefore(now);
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      currentIndex: 1, // Services Index
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Book Your Session',
          style: AppFonts.appBarTitle,
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Counsellor Header
            Container(
              margin: const EdgeInsets.all(AppSizes.p16),
              padding: const EdgeInsets.all(AppSizes.p16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: Image.network(
                      widget.counsellor.imageUrl, 
                      width: 70, 
                      height: 70, 
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 70,
                        height: 70,
                        color: AppColors.cardBorder,
                        child: const Icon(Icons.person, color: AppColors.textSecondary, size: 30),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.counsellor.name,
                          style: AppFonts.metricValue,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.counsellor.title,
                          style: AppFonts.expertiseTag.copyWith(color: AppColors.primaryGreen, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.verified_outlined, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Expertise: ${widget.counsellor.expertise.join(", ")}',
                                style: AppFonts.detailLabel,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Select Date
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, color: AppColors.primaryGreen, size: 20),
                  const SizedBox(width: 10),
                  const Text('Select Date', style: AppFonts.sectionHeading),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              padding: const EdgeInsets.all(AppSizes.p16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: _buildCalendar(),
            ),

            const SizedBox(height: 24),

            // Select Time
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              child: Row(
                children: [
                  const Icon(Icons.access_time_filled, color: AppColors.primaryGreen, size: 20),
                  const SizedBox(width: 10),
                  const Text('Select Time', style: AppFonts.sectionHeading),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.2,
                ),
                itemCount: timeSlots.length,
                itemBuilder: (context, index) {
                  final time = timeSlots[index];
                  final isSelected = selectedTime == time;
                  final isPast = _isTimeSlotInPast(time);
                  // Disabling past slots and one mock disabled slot for demo purposes
                  final isDisabled = time == '03:30 PM' || isPast; 

                  return GestureDetector(
                    onTap: isDisabled ? null : () => setState(() => selectedTime = time),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.successGreen : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? AppColors.primaryGreen : AppColors.cardBorder,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Text(
                        time,
                        style: AppFonts.welcomeLabel.copyWith(
                          color: isDisabled 
                              ? AppColors.textMuted.withOpacity(0.5) 
                              : (isSelected ? AppColors.primaryGreen : AppColors.textPrimary),
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 40),

            // Review Booking Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: AppColors.buttonGradient,
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReviewBookingView(
                          counsellor: widget.counsellor,
                          date: '${_months[(selectedDate ?? DateTime.now()).month - 1]} ${(selectedDate ?? DateTime.now()).day}, ${(selectedDate ?? DateTime.now()).year}',
                          time: selectedTime ?? '11:30 AM',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shadowColor: Colors.transparent,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Review Booking', style: AppFonts.metricValue.copyWith(color: Colors.white)),
                      const SizedBox(width: 12),
                      const Icon(Icons.arrow_forward, size: 20),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendar() {
    final daysInMonth = DateTime(_focusedDate.year, _focusedDate.month + 1, 0).day;
    final firstDayOfMonth = DateTime(_focusedDate.year, _focusedDate.month, 1).weekday;
    // Adjust for Monday starting if needed, but Flutter's weekday is 1=Mon...7=Sun
    // Using 0=Sun for the grid
    final offset = (firstDayOfMonth % 7);

    return Column(
      children: [
        // Premium Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildNavButton(Icons.chevron_left, _previousMonth),
            Text(
              '${_months[_focusedDate.month - 1]} ${_focusedDate.year}',
              style: AppFonts.calendarMonthLabel,
            ),
            _buildNavButton(Icons.chevron_right, _nextMonth),
          ],
        ),
        const SizedBox(height: 20),
        
        // Weekdays
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'].map((day) => Text(
            day, style: AppFonts.calendarWeekday,
          )).toList(),
        ),
        const SizedBox(height: 12),
        
        // Date Grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemCount: daysInMonth + offset,
          itemBuilder: (context, index) {
            if (index < offset) return const SizedBox();
            
            final day = index - offset + 1;
            final isSelected = selectedDate != null && 
                             selectedDate!.day == day && 
                             selectedDate!.month == _focusedDate.month && 
                             selectedDate!.year == _focusedDate.year;
            final isToday = day == DateTime.now().day && 
                          _focusedDate.month == DateTime.now().month &&
                          _focusedDate.year == DateTime.now().year;

            final cellDate = DateTime(_focusedDate.year, _focusedDate.month, day);
            final now = DateTime.now();
            final today = DateTime(now.year, now.month, now.day);
            final isPastDate = cellDate.isBefore(today);

            return GestureDetector(
              onTap: isPastDate ? null : () => setState(() => selectedDate = cellDate),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? AppColors.primaryGreen : Colors.transparent,
                  border: isToday && !isSelected ? Border.all(color: AppColors.primaryGreen.withOpacity(0.3), width: 1) : null,
                ),
                child: Text(
                  day.toString(),
                  style: AppFonts.calendarDay.copyWith(
                    color: isPastDate 
                        ? Colors.grey.shade400 
                        : (isSelected ? Colors.white : AppColors.textPrimary),
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildNavButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.cardBorder),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: AppColors.textPrimary),
      ),
    );
  }
}
