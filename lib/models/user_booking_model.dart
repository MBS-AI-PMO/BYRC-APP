import 'package:flutter/material.dart';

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
  final DateTime dateTime;
  final BookingStatus status;
  final String? imageUrl;

  UserBookingModel({
    required this.id,
    required this.counsellorName,
    required this.serviceType,
    required this.dateTime,
    required this.status,
    this.imageUrl,
  });
}

final List<UserBookingModel> mockBookings = [
  UserBookingModel(
    id: '1',
    counsellorName: 'Dr. Sarah Ahmed',
    serviceType: 'Career Counseling',
    dateTime: DateTime.now().add(const Duration(days: 2, hours: 3)),
    status: BookingStatus.upcoming,
    imageUrl: 'https://images.unsplash.com/photo-1559839734-2b71f1536783?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60',
  ),
  UserBookingModel(
    id: '2',
    counsellorName: 'Mr. Kamran Khan',
    serviceType: 'Study Abroad Guide',
    dateTime: DateTime.now().add(const Duration(minutes: 45)),
    status: BookingStatus.inProgress,
    imageUrl: 'https://images.unsplash.com/photo-1537368910025-700350fe46c7?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60',
  ),
  UserBookingModel(
    id: '3',
    counsellorName: 'Ms. Maria Baloch',
    serviceType: 'Scholarship Consultation',
    dateTime: DateTime.now().subtract(const Duration(hours: 2)),
    status: BookingStatus.delayed,
    imageUrl: 'https://images.unsplash.com/photo-1551836022-d5d88e9218df?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60',
  ),
  UserBookingModel(
    id: '4',
    counsellorName: 'Dr. Sarah Ahmed',
    serviceType: 'Career Counseling',
    dateTime: DateTime.now().subtract(const Duration(days: 5)),
    status: BookingStatus.completed,
    imageUrl: 'https://images.unsplash.com/photo-1559839734-2b71f1536783?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60',
  ),
  UserBookingModel(
    id: '5',
    counsellorName: 'Prof. Jameel Shah',
    serviceType: 'Resume Building',
    dateTime: DateTime.now().add(const Duration(days: 10, hours: 1)),
    status: BookingStatus.upcoming,
    imageUrl: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60',
  ),
];
