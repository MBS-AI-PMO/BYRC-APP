import 'package:flutter/material.dart';
import '../../data/services/booking_api_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_fonts.dart';
import '../../models/counsellor_model.dart';
import 'review_booking_view.dart';
import '../../widgets/base_scaffold.dart';

class BookSessionView extends StatefulWidget {
  final CounsellorModel counsellor;
  final String? serviceTitle;
  final String? serviceType;
  final String? initialSubService;

  const BookSessionView({
    super.key,
    required this.counsellor,
    this.serviceTitle,
    this.serviceType,
    this.initialSubService,
  });

  @override
  State<BookSessionView> createState() => _BookSessionViewState();
}

class _BookSessionViewState extends State<BookSessionView> {
  final BookingApiService _bookingApiService = BookingApiService();
  DateTime? selectedDate;
  String? selectedTime;
  final Set<String> _selectedSubServices = <String>{};
  bool _slotsLoading = false;
  Set<String> _bookedTimeKeys = <String>{};
  List<String> _dayTimeSlots = const <String>[];
  late DateTime _focusedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedDate = DateTime(now.year, now.month);
    selectedDate = now;
    final options = _subServiceOptions;
    if (widget.initialSubService != null && options.contains(widget.initialSubService)) {
      _selectedSubServices.add(widget.initialSubService!);
    } else if (options.isNotEmpty) {
      _selectedSubServices.add(options.first);
    }
    _rebuildTimeSlots();
    _loadBookedSlotsForDate();
  }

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

  List<String> get _subServiceOptions {
    final set = <String>{};
    set.addAll(widget.counsellor.offeredServices.where((e) => e.trim().isNotEmpty));
    set.addAll(widget.counsellor.expertise.where((e) => e.trim().isNotEmpty));
    return set.toList();
  }

  String _slotKeyFromLabel(String label) {
    try {
      final parts = label.split(' ');
      final hm = parts.first.split(':');
      int hour = int.parse(hm[0]);
      final minute = int.parse(hm[1]);
      final meridiem = parts.length > 1 ? parts[1].toUpperCase() : 'AM';
      if (meridiem == 'PM' && hour != 12) hour += 12;
      if (meridiem == 'AM' && hour == 12) hour = 0;
      return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return label;
    }
  }

  String _weekdayName(DateTime date) {
    const days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];
    return days[date.weekday - 1];
  }

  String _formatIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _toTimeLabel(int hour, int minute) {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final m = minute.toString().padLeft(2, '0');
    final suffix = hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $suffix';
  }

  List<String> _slotsFromRange(String start, String end) {
    int? parseHourMinute(String value, int index) {
      final parts = value.split(':');
      if (parts.length < 2) return null;
      return int.tryParse(parts[index]);
    }

    final sh = parseHourMinute(start, 0);
    final sm = parseHourMinute(start, 1);
    final eh = parseHourMinute(end, 0);
    final em = parseHourMinute(end, 1);
    if (sh == null || sm == null || eh == null || em == null) return const <String>[];

    final startMinutes = sh * 60 + sm;
    final endMinutes = eh * 60 + em;
    if (endMinutes <= startMinutes) return const <String>[];

    final slots = <String>[];
    for (int t = startMinutes; t < endMinutes; t += 30) {
      final hour = t ~/ 60;
      final minute = t % 60;
      slots.add(_toTimeLabel(hour, minute));
    }
    return slots;
  }

  void _rebuildTimeSlots() {
    if (selectedDate == null) {
      _dayTimeSlots = const <String>[];
      return;
    }
    final weekday = _weekdayName(selectedDate!);
    final slots = <String>{};
    for (final slot in widget.counsellor.availabilitySlots) {
      final day = (slot['day_of_week'] ?? '').toString().toLowerCase();
      final isActive = (slot['is_active'] == 1 || slot['is_active'] == true || slot['is_active']?.toString() == '1');
      if (!isActive || day != weekday) continue;
      final start = (slot['start_time'] ?? '').toString();
      final end = (slot['end_time'] ?? '').toString();
      slots.addAll(_slotsFromRange(start, end));
    }
    _dayTimeSlots = slots.toList()..sort((a, b) => _slotKeyFromLabel(a).compareTo(_slotKeyFromLabel(b)));
    if (selectedTime != null && !_dayTimeSlots.contains(selectedTime)) {
      selectedTime = null;
    }
  }

  Future<void> _loadBookedSlotsForDate() async {
    if (selectedDate == null || (widget.counsellor.id ?? '').isEmpty) {
      if (mounted) {
        setState(() {
          _bookedTimeKeys = <String>{};
          _slotsLoading = false;
        });
      }
      return;
    }
    setState(() => _slotsLoading = true);
    try {
      final date = _formatIsoDate(selectedDate!);
      final response = await _bookingApiService.getBookedSlotsByCounselor(
        counselorId: widget.counsellor.id!,
        date: date,
      );
      final raw = response['booked_slots'] ?? response['data'];
      final list = raw is List ? raw : const [];
      final keys = <String>{};
      for (final item in list) {
        if (item is Map) {
          final map = item.cast<String, dynamic>();
          final timeValue = (map['slot_time'] ?? map['time'] ?? map['start_time'] ?? '').toString();
          if (timeValue.isNotEmpty) {
            final key = timeValue.length >= 5 ? timeValue.substring(0, 5) : timeValue;
            keys.add(key);
          }
        } else if (item is String && item.isNotEmpty) {
          final key = item.length >= 5 ? item.substring(0, 5) : item;
          keys.add(key);
        }
      }
      if (!mounted) return;
      setState(() {
        _bookedTimeKeys = keys;
        _slotsLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _bookedTimeKeys = <String>{};
        _slotsLoading = false;
      });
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

            if (_subServiceOptions.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
                child: Row(
                  children: [
                    const Icon(Icons.tune, color: AppColors.primaryGreen, size: 20),
                    const SizedBox(width: 10),
                    const Text('Select Expertise', style: AppFonts.sectionHeading),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _subServiceOptions.map((option) {
                    final selected = _selectedSubServices.contains(option);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (selected) {
                            _selectedSubServices.remove(option);
                          } else {
                            _selectedSubServices.add(option);
                          }
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.successGreen : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected ? AppColors.primaryGreen : AppColors.cardBorder,
                          ),
                        ),
                        child: Text(
                          option,
                          style: AppFonts.welcomeLabel.copyWith(
                            color: selected ? AppColors.primaryGreen : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),
            ],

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
                itemCount: _dayTimeSlots.length,
                itemBuilder: (context, index) {
                  final time = _dayTimeSlots[index];
                  final isSelected = selectedTime == time;
                  final isPast = _isTimeSlotInPast(time);
                  final isBooked = _bookedTimeKeys.contains(_slotKeyFromLabel(time));
                  final isDisabled = isPast || isBooked || _slotsLoading;

                  return GestureDetector(
                    onTap: isDisabled ? null : () => setState(() => selectedTime = time),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primaryGreen : Colors.white,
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
                              : (isSelected ? Colors.white : AppColors.textPrimary),
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_slotsLoading)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Center(child: CircularProgressIndicator(color: AppColors.primaryGreen)),
              ),
            if (!_slotsLoading && _dayTimeSlots.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'No available slots for selected date.',
                  style: AppFonts.welcomeLabel.copyWith(color: AppColors.textSecondary),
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
                  onPressed: (selectedDate == null || selectedTime == null || _slotsLoading)
                      ? null
                      : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReviewBookingView(
                          counsellor: widget.counsellor,
                          date: '${_months[(selectedDate ?? DateTime.now()).month - 1]} ${(selectedDate ?? DateTime.now()).day}, ${(selectedDate ?? DateTime.now()).year}',
                          time: selectedTime ?? '11:30 AM',
                          bookingDateIso: _formatIsoDate(selectedDate ?? DateTime.now()),
                          bookingTime24: _slotKeyFromLabel(selectedTime ?? '11:30 AM'),
                          counsellorId: widget.counsellor.id ?? '',
                          parentService: (widget.serviceType ?? widget.serviceTitle ?? 'General Guidance').trim(),
                          serviceType: _selectedSubServices.isNotEmpty
                              ? _selectedSubServices.join(', ')
                              : (widget.serviceType ?? widget.serviceTitle ?? 'General Guidance'),
                          selectedExpertise: _selectedSubServices.toList(),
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
              onTap: isPastDate
                  ? null
                  : () {
                      setState(() {
                        selectedDate = cellDate;
                        selectedTime = null;
                        _rebuildTimeSlots();
                      });
                      _loadBookedSlotsForDate();
                    },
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
