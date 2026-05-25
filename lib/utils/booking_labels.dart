class BookingLabels {
  BookingLabels._();

  static String parentServiceLabel(String? raw) {
    final key = (raw ?? '').trim().toLowerCase().replaceAll(' ', '_');
    switch (key) {
      case 'career_counsellor':
      case 'career_counselor':
        return 'Career Counselling';
      case 'behaviour_counselor':
      case 'behavior_counselor':
        return 'Behavioural Counselling';
      case 'scholarship':
        return 'Scholarship';
      case 'job_placement':
        return 'Job Placement';
      case 'business':
        return 'Business';
      case 'business_startups':
      case 'business_startup':
        return 'Business Start-ups';
      default:
        if (key.isEmpty) return '';
        return key
            .split('_')
            .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
            .join(' ');
    }
  }
}
