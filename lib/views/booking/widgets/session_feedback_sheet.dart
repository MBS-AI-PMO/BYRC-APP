import 'package:flutter/material.dart';

import '../../../data/services/booking_api_service.dart';
import '../../../models/user_booking_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_fonts.dart';
import '../../../utils/app_sizes.dart';

/// Mirrors website `FeedbackModal.jsx` — uses `POST /bookings/{id}/student-feedback`.
class SessionFeedbackSheet extends StatefulWidget {
  final UserBookingModel booking;
  final bool mandatory;
  final VoidCallback? onSuccess;

  const SessionFeedbackSheet({
    super.key,
    required this.booking,
    this.mandatory = false,
    this.onSuccess,
  });

  static Future<void> show(
    BuildContext context, {
    required UserBookingModel booking,
    bool mandatory = false,
    VoidCallback? onSuccess,
  }) {
    return showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      isDismissible: !mandatory,
      enableDrag: !mandatory,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SessionFeedbackSheet(
        booking: booking,
        mandatory: mandatory,
        onSuccess: onSuccess,
      ),
    );
  }

  @override
  State<SessionFeedbackSheet> createState() => _SessionFeedbackSheetState();
}

class _SessionFeedbackSheetState extends State<SessionFeedbackSheet> {
  final BookingApiService _api = BookingApiService();
  int _step = 1;
  bool? _isHeld;
  int _rating = 0;
  final _feedbackController = TextEditingController();
  final _notHeldController = TextEditingController();
  bool _rescheduleRequested = false;
  bool _submitting = false;

  @override
  void dispose() {
    _feedbackController.dispose();
    _notHeldController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isHeld == true && _rating == 0) {
      _showError('Please provide a rating');
      return;
    }
    if (_isHeld == false && _notHeldController.text.trim().isEmpty) {
      _showError('Please provide a reason');
      return;
    }

    setState(() => _submitting = true);
    try {
      final payload = <String, dynamic>{
        'is_held': _isHeld,
        'student_rating': _isHeld == true ? _rating : null,
        'student_feedback': _isHeld == true ? _feedbackController.text.trim() : null,
        'not_held_reason': _isHeld == false ? _notHeldController.text.trim() : null,
        'reschedule_requested': _isHeld == false ? _rescheduleRequested : false,
      };

      final response = await _api.submitStudentFeedback(widget.booking.id, payload);
      final success = response['success'] == true;
      if (!mounted) return;
      if (success) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Thank you for your feedback.')),
        );
        widget.onSuccess?.call();
      } else {
        _showError(response['message']?.toString() ?? 'Failed to submit feedback');
      }
    } catch (e) {
      if (!mounted) return;
      _showError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red.shade700),
    );
  }

  Widget _stars() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final star = index + 1;
        final filled = star <= _rating;
        return IconButton(
          onPressed: () => setState(() => _rating = star),
          icon: Icon(
            filled ? Icons.star : Icons.star_border,
            color: const Color(0xFFFFD700),
            size: 36,
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSizes.p16,
          right: AppSizes.p16,
          top: AppSizes.p16,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSizes.p16,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Session Feedback', style: AppFonts.sectionHeading),
                  ),
                  if (!widget.mandatory)
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (_step == 1) ...[
                Text(
                  'Was the session held successfully?',
                  textAlign: TextAlign.center,
                  style: AppFonts.welcomeLabel.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => setState(() {
                          _isHeld = true;
                          _step = 2;
                        }),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Yes, it was held'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() {
                          _isHeld = false;
                          _step = 2;
                        }),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('No, it was not'),
                      ),
                    ),
                  ],
                ),
              ],
              if (_step == 2 && _isHeld == true) ...[
                Text(
                  'How would you rate the session?',
                  textAlign: TextAlign.center,
                  style: AppFonts.welcomeLabel.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                _stars(),
                const SizedBox(height: 16),
                Text('Any additional feedback?', style: AppFonts.detailLabel),
                const SizedBox(height: 8),
                TextField(
                  controller: _feedbackController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Share your experience...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 16),
                _submitButton('Submit Feedback'),
              ],
              if (_step == 2 && _isHeld == false) ...[
                Text(
                  'Reason for not holding session:',
                  style: AppFonts.detailLabel.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _notHeldController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: "e.g., Counselor didn't show up, technical issues...",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                CheckboxListTile(
                  value: _rescheduleRequested,
                  onChanged: (v) => setState(() => _rescheduleRequested = v ?? false),
                  title: const Text('I would like to reschedule'),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                const SizedBox(height: 8),
                _submitButton('Submit Report'),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _submitButton(String label) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _submitting ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        child: Text(_submitting ? 'Submitting...' : label),
      ),
    );
  }
}
