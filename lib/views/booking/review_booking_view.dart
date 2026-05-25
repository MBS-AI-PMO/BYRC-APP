import 'package:flutter/material.dart';
import '../../data/services/booking_api_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_fonts.dart';
import '../../models/counsellor_model.dart';
import 'widgets/booking_success_sheet.dart';
import '../../widgets/base_scaffold.dart';

class ReviewBookingView extends StatefulWidget {
  final CounsellorModel? counsellor;
  final String parentService;
  final String date;
  final String time;
  final String serviceType;
  final String bookingDateIso;
  final String bookingTime24;
  final String counsellorId;
  final List<String> selectedExpertise;

  const ReviewBookingView({
    super.key,
    this.counsellor,
    this.parentService = '',
    this.date = '',
    this.time = '',
    this.serviceType = '',
    this.bookingDateIso = '',
    this.bookingTime24 = '',
    this.counsellorId = '',
    this.selectedExpertise = const [],
  });

  @override
  State<ReviewBookingView> createState() => _ReviewBookingViewState();
}

class _ReviewBookingViewState extends State<ReviewBookingView> {
  final BookingApiService _bookingApiService = BookingApiService();
  bool _submitting = false;

  CounsellorModel get _safeCounsellor {
    return widget.counsellor ??
        CounsellorModel(
          name: 'Counsellor',
          title: 'Session Expert',
          rating: 0,
          reviews: 0,
          imageUrl: 'https://via.placeholder.com/300x300.png?text=Counsellor',
          expertise: const ['General Guidance'],
        );
  }

  String _resolveParentServiceKey(String value) {
    final text = value.toLowerCase();
    if (text.contains('career') || text.contains('carrer')) return 'career_counsellor';
    if (text.contains('behav')) return 'behaviour_counselor';
    if (text.contains('scholar') || text.contains('fellow')) return 'scholarship';
    if (text.contains('job') || text.contains('placement') || text.contains('work')) return 'job_placement';
    if (text.contains('startup') || text.contains('start-up')) return 'business_startups';
    if (text.contains('business')) return 'business';
    return value.trim().toLowerCase().replaceAll(' ', '_');
  }

  Future<void> _confirmBooking() async {
    if (_submitting) return;
    if (widget.counsellorId.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Counsellor not found. Please try again.')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final normalizedExpertise = widget.selectedExpertise
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      final parentServiceRaw = widget.parentService.trim().isNotEmpty
          ? widget.parentService.trim()
          : widget.serviceType.trim();
      final parentService = _resolveParentServiceKey(parentServiceRaw);
      final payload = <String, dynamic>{
        'counselor_id': widget.counsellorId,
        'counsellor_id': widget.counsellorId,
        'date': widget.bookingDateIso,
        'booking_date': widget.bookingDateIso,
        'time': widget.bookingTime24,
        'booking_time': widget.bookingTime24,
        'slot_time': widget.bookingTime24,
        'parent_service': parentService,
        'parentService': parentService,
        'service_type': widget.serviceType,
        'sub_service': widget.serviceType,
        'sub_services': normalizedExpertise,
        'selected_services': normalizedExpertise,
        'selectedServices': normalizedExpertise,
        'selected_services_text': normalizedExpertise.join(', '),
        'type': parentService,
        'expertise': normalizedExpertise,
        'selected_expertise': normalizedExpertise,
        'platform': 'Zoom',
        'meeting_platform': 'Zoom',
      };

      final response = await _bookingApiService.createBooking(payload);
      final data = response['data'];
      final map = data is Map<String, dynamic> ? data : const <String, dynamic>{};
      final meetingLink = (map['meeting_link'] ?? map['meetingLink'] ?? map['zoom_link'] ?? '').toString();

      if (!mounted) return;
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => BookingSuccessSheet(
          counsellor: _safeCounsellor,
          date: widget.date,
          time: widget.time,
          meetingLink: meetingLink,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      currentIndex: 1, // Services index
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Review Booking',
          style: AppFonts.appBarTitle,
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top Counsellor Card
            Container(
              margin: const EdgeInsets.all(AppSizes.p16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    child: Image.network(
                      _safeCounsellor.imageUrl,
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: double.infinity,
                        height: 200,
                        color: AppColors.cardBorder,
                        child: const Icon(Icons.person, color: AppColors.textSecondary, size: 50),
                      ),
                    ),
                  ),
                  
                  Padding(
                    padding: const EdgeInsets.all(AppSizes.p20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.successGreen,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'CONFIRMED COUNSELOR',
                            style: AppFonts.expertiseTag.copyWith(color: AppColors.primaryGreen),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _safeCounsellor.name,
                          style: AppFonts.metricValue.copyWith(fontSize: 22),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _safeCounsellor.title,
                          style: AppFonts.detailLabel.copyWith(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Appointment Details
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'APPOINTMENT DETAILS',
                    style: AppFonts.sectionHeading.copyWith(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  _buildDetailCard(
                    icon: Icons.calendar_today_outlined,
                    label: 'Date & Time',
                    value: widget.date,
                    subValue:
                        '${widget.time} - ${widget.time.contains('AM') ? '02:30 PM' : '05:00 PM'}', // Example range
                  ),
                  const SizedBox(height: 12),
                  
                  _buildDetailCard(
                    icon: Icons.business_center_outlined,
                    label: 'Service Type',
                    value: widget.serviceType,
                  ),
                  const SizedBox(height: 12),
                  
                  _buildDetailCard(
                    icon: Icons.videocam_outlined,
                    label: 'Platform',
                    value: 'Video Call (Online)',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Terms Notice
            Container(
              margin: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'By confirming, you agree to the BYRC terms of service. A secure meeting link will be sent to your email 15 minutes before the session starts.',
                      style: AppFonts.infoNotice,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Action Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              child: Column(
                children: [
                  Container(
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
                        _confirmBooking();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        shadowColor: Colors.transparent,
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _submitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text('Confirm Booking', style: AppFonts.metricValue.copyWith(color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Cancel',
                      style: AppFonts.welcomeLabel.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard({required IconData icon, required String label, required String value, String? subValue}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.cardBorder,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primaryGreen, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppFonts.detailLabel,
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: AppFonts.detailValue,
                ),
                if (subValue != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subValue,
                    style: AppFonts.detailLabel.copyWith(fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
