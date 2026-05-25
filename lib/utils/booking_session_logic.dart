import 'package:flutter/material.dart';

import '../models/user_booking_model.dart';
import 'app_colors.dart';

/// Session / feedback rules aligned with website `Bookings.jsx` + `FeedbackModal.jsx`.
class BookingSessionLogic {
  BookingSessionLogic._();

  static const Duration sessionDuration = Duration(minutes: 45);
  static const Duration rescheduleCutoff = Duration(minutes: 30);

  static bool hasSubmittedFeedback(UserBookingModel booking) {
    if (booking.studentFeedbackSubmittedAt != null) return true;
    if (booking.studentRating != null && booking.studentRating! > 0) return true;
    if ((booking.studentFeedback ?? '').trim().isNotEmpty) return true;
    if ((booking.notHeldReason ?? '').trim().isNotEmpty) return true;
    return false;
  }

  static bool isFeedbackEligibleStatus(String statusKey) {
    return statusKey == 'confirmed' ||
        statusKey == 'completed' ||
        statusKey == 'approved';
  }

  static bool isFeedbackTimeReached(UserBookingModel booking) {
    final start = booking.dateTime;
    return DateTime.now().isAfter(start.add(sessionDuration));
  }

  static bool adminRequestedFeedback(UserBookingModel booking) {
    return booking.feedbackAllowed || booking.feedbackRequested;
  }

  static bool needsFeedback(UserBookingModel booking) {
    if (booking.sourceType != 'booking') return false;
    if (!isFeedbackEligibleStatus(booking.statusKey)) return false;
    if (hasSubmittedFeedback(booking)) return false;
    return isFeedbackTimeReached(booking) || adminRequestedFeedback(booking);
  }

  static DateTime sessionEnd(UserBookingModel booking) =>
      booking.dateTime.add(sessionDuration);

  static bool canJoinMeeting(UserBookingModel booking) {
    if (booking.sourceType != 'booking') return false;
    if (!isFeedbackEligibleStatus(booking.statusKey) &&
        booking.statusKey != 'upcoming' &&
        booking.statusKey != 'in_progress') {
      return false;
    }
    final now = DateTime.now();
    return !now.isBefore(booking.dateTime) && !now.isAfter(sessionEnd(booking));
  }

  static bool canReschedule(UserBookingModel booking) {
    if (booking.sourceType != 'booking') return false;
    final cutoff = booking.dateTime.subtract(rescheduleCutoff);
    return DateTime.now().isBefore(cutoff);
  }

  static String displayStatus(UserBookingModel booking) {
    final now = DateTime.now();
    final start = booking.dateTime;
    final key = booking.statusKey;

    if (key == 'completed') return 'Completed';

    if (key == 'confirmed' || key == 'approved') {
      if (needsFeedback(booking)) return 'Awaiting Feedback';
      if (hasSubmittedFeedback(booking)) return 'Feedback Submitted';
      if (!now.isBefore(start)) return 'Continuing';
      return 'Upcoming';
    }

    if (key == 'pending') return 'Pending';
    if (key == 'rejected') return 'Rejected';
  return booking.statusLabel;
  }

  static Color displayStatusColor(UserBookingModel booking) {
    final label = displayStatus(booking);
    switch (label) {
      case 'Completed':
      case 'Feedback Submitted':
        return AppColors.primaryGreen;
      case 'Awaiting Feedback':
        return Colors.lightBlue;
      case 'Continuing':
        return Colors.orange;
      case 'Upcoming':
        return AppColors.primaryGreen;
      case 'Rejected':
        return Colors.red;
      case 'Pending':
      default:
        return AppColors.primaryBlue;
    }
  }
}
