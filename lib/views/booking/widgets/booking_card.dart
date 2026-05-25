import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../data/services/booking_api_service.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_fonts.dart';
import '../../../utils/app_sizes.dart';
import '../../../utils/booking_session_logic.dart';
import '../../../models/user_booking_model.dart';
import '../../../widgets/user_avatar.dart';
import 'session_feedback_sheet.dart';

class BookingCard extends StatelessWidget {
  final UserBookingModel booking;
  final VoidCallback? onBookingUpdated;
  static final BookingApiService _bookingApiService = BookingApiService();

  const BookingCard({
    super.key,
    required this.booking,
    this.onBookingUpdated,
  });

  String _safeText(String? value, {String fallback = '-'}) {
    final text = (value ?? '').trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return fallback;
    return text;
  }

  bool get _canRequestReschedule {
    const allowedStatus = {'approved', 'upcoming', 'in_progress'};
    return booking.id.trim().isNotEmpty &&
        booking.sourceType == 'booking' &&
        allowedStatus.contains(booking.statusKey) &&
        !booking.rescheduleRequested;
  }

  Future<void> _requestReschedule(BuildContext context) async {
    try {
      await _bookingApiService.updateBooking(booking.id, {
        'action': 'reschedule',
        'status': 'reschedule_requested',
        'reschedule_requested': true,
      });
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reschedule request sent successfully.')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Color _getStatusColor() {
    if (booking.sourceType == 'booking') {
      return BookingSessionLogic.displayStatusColor(booking);
    }
    switch (booking.statusKey) {
      case 'upcoming':
        return AppColors.primaryBlue;
      case 'approved':
        return AppColors.primaryGreen;
      case 'completed':
        return AppColors.primaryGreen;
      case 'in_progress':
        return Colors.orange;
      case 'resulting':
        return Colors.deepPurple;
      case 'rejected':
        return Colors.red;
      case 'delayed':
        return Colors.redAccent;
      case 'pending':
      default:
        return AppColors.primaryBlue;
    }
  }

  String _getStatusText() {
    if (booking.sourceType == 'booking') {
      return BookingSessionLogic.displayStatus(booking);
    }
    return _safeText(booking.statusLabel, fallback: 'Pending');
  }

  bool get _needsFeedback => BookingSessionLogic.needsFeedback(booking);

  void _openFeedback(BuildContext context, {bool mandatory = false}) {
    SessionFeedbackSheet.show(
      context,
      booking: booking,
      mandatory: mandatory,
      onSuccess: onBookingUpdated,
    );
  }

  String _formatTime12(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final suffix = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$minute $suffix';
  }

  void _showBookingDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final parentServiceValue = _safeText(booking.parentService);
        final selectedServicesValue = _safeText(
          booking.selectedServices,
          fallback: parentServiceValue,
        );
        final meetingLink = _safeText(booking.meetingLink, fallback: '');
        final resultLink = _safeText(booking.resultLink, fallback: '');
        final canJoin = BookingSessionLogic.canJoinMeeting(booking) && meetingLink.isNotEmpty;
        final canRescheduleSession = BookingSessionLogic.canReschedule(booking);
        final hasFeedback = BookingSessionLogic.hasSubmittedFeedback(booking);
        final needsFeedback = BookingSessionLogic.needsFeedback(booking);
        return SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.p16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.successGreen,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.event_note, color: AppColors.primaryGreen, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Text('Booking Details', style: AppFonts.sectionHeading),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.backgroundGrey,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  children: [
                    _detailRow('Counsellor', _safeText(booking.counsellorName, fallback: 'Counsellor')),
                    _detailRow('Service', _safeText(booking.serviceType, fallback: 'General Guidance')),
                    _detailRow('Selected Services', selectedServicesValue),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _detailRow(
                'Date',
                '${booking.dateTime.day} ${_getMonthName(booking.dateTime.month)}, ${booking.dateTime.year}',
              ),
              _detailRow('Time', _formatTime12(booking.dateTime)),
              _detailRow('Status', _getStatusText()),
              _detailRow(
                'Type',
                _safeText(booking.sourceType, fallback: 'booking') == 'application' ? 'Application' : 'Booking',
              ),
              if (hasFeedback && booking.studentRating != null) ...[
                const SizedBox(height: 8),
                _detailRow('Your Rating', '${booking.studentRating}/5'),
              ],
              if ((booking.studentFeedback ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text('Comment:', style: AppFonts.detailLabel.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  booking.studentFeedback!,
                  style: AppFonts.detailValue.copyWith(fontStyle: FontStyle.italic),
                ),
              ],
              if (booking.isHeld == false && (booking.notHeldReason ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Session Not Held',
                  style: AppFonts.detailLabel.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 4),
                Text(booking.notHeldReason!, style: AppFonts.detailValue),
                if (booking.rescheduleRequested)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text('Reschedule requested', style: TextStyle(color: Colors.blue)),
                  ),
              ],
              if (needsFeedback || canJoin || resultLink.isNotEmpty || _canRequestReschedule || canRescheduleSession) ...[
                const SizedBox(height: 8),
                if (needsFeedback)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _openFeedback(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFC107),
                        foregroundColor: Colors.black,
                      ),
                      child: const Text('Give Feedback'),
                    ),
                  ),
                if (needsFeedback) const SizedBox(height: 8),
                Row(
                  children: [
                    if (meetingLink.isNotEmpty)
                      Expanded(
                        child: ElevatedButton(
                          onPressed: canJoin
                              ? () async {
                                  final uri = Uri.tryParse(meetingLink);
                                  if (uri != null) {
                                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                                  }
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryGreen,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Join Meeting'),
                        ),
                      ),
                    if (meetingLink.isNotEmpty && resultLink.isNotEmpty) const SizedBox(width: 10),
                    if (resultLink.isNotEmpty)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final uri = Uri.tryParse(resultLink);
                            if (uri != null) {
                              await launchUrl(uri, mode: LaunchMode.externalApplication);
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.primaryBlue),
                            foregroundColor: AppColors.primaryBlue,
                          ),
                          child: const Text('View Result'),
                        ),
                      ),
                    if ((meetingLink.isNotEmpty || resultLink.isNotEmpty) && _canRequestReschedule)
                      const SizedBox(width: 10),
                    if (_canRequestReschedule)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _requestReschedule(context),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.orange),
                            foregroundColor: Colors.orange,
                          ),
                          child: const Text('Reschedule'),
                        ),
                      ),
                  ],
                ),
              ],
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              '$label:',
              style: AppFonts.detailLabel.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: AppFonts.detailValue.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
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
              UserAvatar(
                name: _safeText(booking.counsellorName, fallback: 'Counsellor'),
                imageUrl: booking.imageUrl,
                size: 60,
                fontSize: 22,
              ),
              const SizedBox(width: AppSizes.p16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _safeText(booking.counsellorName, fallback: 'Counsellor'),
                      style: AppFonts.sectionHeading.copyWith(fontSize: 14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _safeText(booking.serviceType, fallback: 'General Guidance'),
                      style: AppFonts.welcomeLabel.copyWith(
                        color: AppColors.primaryGreen,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if ((booking.parentService ?? '').trim().isNotEmpty &&
                        booking.parentService!.trim().toLowerCase() !=
                            booking.serviceType.trim().toLowerCase()) ...[
                      const SizedBox(height: 2),
                      Text(
                        _safeText(booking.parentService),
                        style: AppFonts.detailLabel.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (_safeText(booking.sourceType, fallback: '').isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.cardBorder,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _safeText(booking.sourceType, fallback: 'booking') == 'application'
                                  ? 'Application'
                                  : 'Booking',
                              style: AppFonts.expertiseTag.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 9,
                              ),
                            ),
                          ),
                        const Spacer(),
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
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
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
                      _formatTime12(booking.dateTime),
                      style: AppFonts.detailLabel,
                    ),
                  ],
                ),
                if (_needsFeedback && booking.sourceType == 'booking')
                  SizedBox(
                    height: 30,
                    child: TextButton(
                      onPressed: () => _openFeedback(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(50, 30),
                      ),
                      child: const Text(
                        'Feedback',
                        style: TextStyle(
                          color: Color(0xFFFFC107),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                SizedBox(
                  height: 30,
                  child: TextButton(
                    onPressed: () => _showBookingDetails(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(50, 30),
                    ),
                    child: const Text(
                      'Details',
                      style: TextStyle(
                        color: AppColors.primaryGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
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
