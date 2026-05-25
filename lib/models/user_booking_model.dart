import '../utils/booking_labels.dart';
import '../utils/media_url_resolver.dart';

enum BookingStatus {
  upcoming,
  inProgress,
  delayed,
  completed
}

class UserBookingModel {
  final String id;
  final String counsellorName;
  final String serviceType;
  final String? parentService;
  final DateTime dateTime;
  final BookingStatus status;
  final String? imageUrl;
  final String sourceType;
  final String? meetingLink;
  final String? resultLink;
  final String selectedServices;
  final String statusLabel;
  final String statusKey;
  final bool rescheduleRequested;
  final bool? isHeld;
  final int? studentRating;
  final String? studentFeedback;
  final String? notHeldReason;
  final String? counselorFeedback;
  final DateTime? studentFeedbackSubmittedAt;
  final bool feedbackAllowed;
  final bool feedbackRequested;

  UserBookingModel({
    String? id,
    String? counsellorName,
    String? serviceType,
    String? parentService,
    required this.dateTime,
    required this.status,
    this.imageUrl,
    String? sourceType,
    this.meetingLink,
    String? resultLink,
    String? selectedServices,
    String? statusLabel,
    String? statusKey,
    bool? rescheduleRequested,
    this.isHeld,
    this.studentRating,
    this.studentFeedback,
    this.notHeldReason,
    this.counselorFeedback,
    this.studentFeedbackSubmittedAt,
    bool? feedbackAllowed,
    bool? feedbackRequested,
  })  : id = _cleanString(id),
        counsellorName = _cleanString(counsellorName, fallback: 'Counsellor'),
        serviceType = _cleanString(serviceType, fallback: 'General Guidance'),
        parentService = _cleanString(parentService),
        sourceType = _cleanString(sourceType, fallback: 'booking'),
        resultLink = _cleanString(resultLink),
        selectedServices = _cleanString(selectedServices),
        statusLabel = _cleanString(statusLabel, fallback: 'Pending'),
        statusKey = _cleanString(statusKey, fallback: 'pending'),
        rescheduleRequested = rescheduleRequested ?? false,
        feedbackAllowed = feedbackAllowed ?? false,
        feedbackRequested = feedbackRequested ?? false;

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(_cleanString(value));
  }

  static bool? _toNullableBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    final text = _cleanString(value).toLowerCase();
    if (text == '1' || text == 'true') return true;
    if (text == '0' || text == 'false') return false;
    return null;
  }

  static DateTime? _parseDateTime(dynamic value) {
    final text = _cleanString(value);
    if (text.isEmpty) return null;
    return DateTime.tryParse(text);
  }

  static String _cleanString(dynamic value, {String fallback = ''}) {
    if (value == null) return fallback;
    final text = value.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return fallback;
    return text;
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    final text = _cleanString(value).toLowerCase();
    return text == '1' || text == 'true' || text == 'yes';
  }

  static String _toServicesText(dynamic value) {
    if (value is List) {
      final parts = value
          .map((e) => _cleanString(e))
          .where((e) => e.isNotEmpty)
          .toList();
      return parts.join(', ');
    }
    return _cleanString(value);
  }

  static String _toNetworkImage(dynamic raw) {
    final text = _cleanString(raw);
    if (text.isEmpty) return '';
    return MediaUrlResolver.getProfileAvatarUrl(text);
  }

  /// Same sources as website bookings + public counselors list.
  static String? _pickCounselorImageRaw(Map<String, dynamic> map) {
    final counselor = map['counselor'] ?? map['counsellor'];
    if (counselor is Map) {
      final c = Map<String, dynamic>.from(counselor);
      for (final key in [
        'profile_image',
        'image',
        'image_url',
        'photo',
        'avatar',
      ]) {
        final value = _cleanString(c[key]);
        if (value.isNotEmpty) return value;
      }
    }
    for (final key in [
      'counselor_image',
      'counsellor_image',
      'counselor_profile_image',
      'counsellor_profile_image',
      'profile_image',
      'image',
      'image_url',
    ]) {
      final value = _cleanString(map[key]);
      if (value.isNotEmpty) return value;
    }
    return null;
  }

  static String normalizeStatusKey(String raw) {
    final value = raw.toLowerCase().trim().replaceAll(' ', '_');
    if (value.isEmpty) return 'pending';
    if (value == 'upcoming' || value == 'scheduled' || value == 'schedule') return 'upcoming';
    if (value == 'in_process' || value == 'in_progress' || value == 'processing' || value == 'ongoing') {
      return 'in_progress';
    }
    if (value == 'delayed' || value == 'delay' || value == 'rescheduled' || value == 'reschedule') {
      return 'delayed';
    }
    if (value == 'resulting' || value == 'resulted' || value == 'result_ready') return 'resulting';
    if (value == 'approved' || value == 'confirmed') return 'approved';
    if (value == 'completed' || value == 'done') return 'completed';
    if (value == 'rejected' || value == 'cancelled' || value == 'canceled') return 'rejected';
    if (value == 'pending' || value == 'new' || value == 'requested') return 'pending';
    if (value.contains('delay') || value.contains('resched')) return 'delayed';
    if (value.contains('upcom') || value.contains('schedul')) return 'upcoming';
    if (value.contains('result')) return 'resulting';
    return value;
  }

  static String displayStatusLabel(String raw) {
    final key = normalizeStatusKey(raw);
    switch (key) {
      case 'approved':
        return 'Approved';
      case 'upcoming':
        return 'Upcoming';
      case 'completed':
        return 'Completed';
      case 'in_progress':
        return 'In Progress';
      case 'resulting':
        return 'Resulting';
      case 'rejected':
        return 'Rejected';
      case 'delayed':
        return 'Delayed';
      case 'pending':
      default:
        return 'Pending';
    }
  }

  static BookingStatus statusFromApi(String raw) {
    final key = normalizeStatusKey(raw);
    if (key == 'completed') return BookingStatus.completed;
    if (key == 'in_progress') return BookingStatus.inProgress;
    if (key == 'delayed') return BookingStatus.delayed;
    if (key == 'rejected' || key == 'delayed') {
      return BookingStatus.delayed;
    }
    return BookingStatus.upcoming;
  }

  static bool isApprovedLike(String raw) {
    final key = normalizeStatusKey(raw);
    return key == 'approved' || key == 'completed' || key == 'in_progress';
  }

  static DateTime parseDateTime({
    String? date,
    String? time,
  }) {
    if ((date ?? '').isEmpty) return DateTime.now();
    final dateParts = date!.split('-');
    if (dateParts.length != 3) return DateTime.now();
    final year = int.tryParse(dateParts[0]) ?? DateTime.now().year;
    final month = int.tryParse(dateParts[1]) ?? DateTime.now().month;
    final day = int.tryParse(dateParts[2]) ?? DateTime.now().day;

    int hour = 0;
    int minute = 0;
    if ((time ?? '').isNotEmpty) {
      final timeParts = time!.split(':');
      if (timeParts.length >= 2) {
        hour = int.tryParse(timeParts[0]) ?? 0;
        minute = int.tryParse(timeParts[1]) ?? 0;
      }
    }
    return DateTime(year, month, day, hour, minute);
  }

  factory UserBookingModel.fromApi(
    Map<String, dynamic> map, {
    required String sourceType,
  }) {
    final rawStatus = _cleanString(
      map['booking_status'] ??
          map['status'] ??
          map['application_status'] ??
          map['session_status'],
      fallback: 'pending',
    );
    final date = _cleanString(
      map['date'] ??
          map['booking_date'] ??
          map['slot_date'] ??
          map['session_date'],
    );
    final time = _cleanString(
      map['time'] ?? map['booking_time'] ?? map['slot_time'] ?? map['session_time'],
    );

    final parentRaw = _cleanString(map['parent_service'] ?? map['parentService'] ?? map['type']);
    final parentLabel = BookingLabels.parentServiceLabel(parentRaw);
    final serviceLabel = _cleanString(
      map['service_name'] ?? map['application_type'] ?? map['service_type'],
    );

    return UserBookingModel(
      id: _cleanString(map['id'] ?? map['application_id'], fallback: ''),
      counsellorName: _cleanString(
        map['counselor_name'] ??
            map['counsellor_name'] ??
            map['counsellor']?['name'] ??
            map['counselor']?['name'],
        fallback: 'Counsellor',
      ),
      serviceType: serviceLabel.isNotEmpty
          ? serviceLabel
          : (parentLabel.isNotEmpty ? parentLabel : 'General Guidance'),
      parentService: parentLabel.isNotEmpty ? parentLabel : parentRaw,
      dateTime: parseDateTime(date: date, time: time),
      status: statusFromApi(rawStatus),
      imageUrl: _toNetworkImage(_pickCounselorImageRaw(map)),
      sourceType: sourceType,
      meetingLink: _cleanString(map['meeting_link'] ?? map['meetingLink'] ?? map['zoom_link']),
      resultLink: _cleanString(
        map['result_link'] ??
            map['resultLink'] ??
            map['result_url'] ??
            map['resultUrl'] ??
            map['report_link'] ??
            map['report_url'],
      ),
      selectedServices: _toServicesText(
        map['selected_services'] ??
            map['selectedServices'] ??
            map['sub_services'] ??
            map['subServices'] ??
            map['expertise'] ??
            map['selected_expertise'],
      ),
      statusLabel: displayStatusLabel(rawStatus),
      statusKey: normalizeStatusKey(rawStatus),
      rescheduleRequested: _toBool(
        map['reschedule_requested'] ??
            map['rescheduleRequested'] ??
            map['is_reschedule_requested'],
      ),
      isHeld: _toNullableBool(map['is_held'] ?? map['isHeld']),
      studentRating: _toInt(map['student_rating'] ?? map['studentRating']),
      studentFeedback: _cleanString(
        map['student_feedback'] ?? map['studentFeedback'],
      ).isEmpty
          ? null
          : _cleanString(map['student_feedback'] ?? map['studentFeedback']),
      notHeldReason: _cleanString(map['not_held_reason'] ?? map['notHeldReason']).isEmpty
          ? null
          : _cleanString(map['not_held_reason'] ?? map['notHeldReason']),
      counselorFeedback: _cleanString(
        map['counselor_feedback'] ?? map['counselorFeedback'],
      ).isEmpty
          ? null
          : _cleanString(map['counselor_feedback'] ?? map['counselorFeedback']),
      studentFeedbackSubmittedAt: _parseDateTime(
        map['student_feedback_submitted_at'] ?? map['studentFeedbackSubmittedAt'],
      ),
      feedbackAllowed: _toBool(map['feedback_allowed'] ?? map['feedbackAllowed']),
      feedbackRequested: _toBool(
        map['feedback_requested'] ?? map['feedbackRequested'],
      ),
    );
  }
}

final List<UserBookingModel> mockBookings = [
  UserBookingModel(
    id: '1',
    counsellorName: 'Dr. Sarah Ahmed',
    serviceType: 'Career Counseling',
    dateTime: DateTime.now().add(const Duration(days: 2, hours: 3)),
    status: BookingStatus.upcoming,
    imageUrl: 'https://via.placeholder.com/400x400.png?text=Counsellor',
  ),
  UserBookingModel(
    id: '2',
    counsellorName: 'Mr. Kamran Khan',
    serviceType: 'Study Abroad Guide',
    dateTime: DateTime.now().add(const Duration(minutes: 45)),
    status: BookingStatus.inProgress,
    imageUrl: 'https://via.placeholder.com/400x400.png?text=Counsellor',
  ),
  UserBookingModel(
    id: '3',
    counsellorName: 'Ms. Maria Baloch',
    serviceType: 'Scholarship Consultation',
    dateTime: DateTime.now().subtract(const Duration(hours: 2)),
    status: BookingStatus.delayed,
    imageUrl: 'https://via.placeholder.com/400x400.png?text=Counsellor',
  ),
  UserBookingModel(
    id: '4',
    counsellorName: 'Dr. Sarah Ahmed',
    serviceType: 'Career Counseling',
    dateTime: DateTime.now().subtract(const Duration(days: 5)),
    status: BookingStatus.completed,
    imageUrl: 'https://via.placeholder.com/400x400.png?text=Counsellor',
  ),
  UserBookingModel(
    id: '5',
    counsellorName: 'Prof. Jameel Shah',
    serviceType: 'Resume Building',
    dateTime: DateTime.now().add(const Duration(days: 10, hours: 1)),
    status: BookingStatus.upcoming,
    imageUrl: 'https://via.placeholder.com/400x400.png?text=Counsellor',
  ),
];
