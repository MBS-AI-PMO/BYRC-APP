import '../utils/app_images.dart';

class CounsellorModel {
  final String? id;
  final String name;
  final String title;
  final double rating;
  final int reviews;
  final String imageUrl;
  final List<String> expertise;
  final List<String> offeredServices;
  final List<Map<String, dynamic>> availabilitySlots;

  CounsellorModel({
    this.id,
    required this.name,
    required this.title,
    required this.rating,
    required this.reviews,
    required this.imageUrl,
    required this.expertise,
    this.offeredServices = const [],
    this.availabilitySlots = const [],
  });
}

// Sample Data
final List<CounsellorModel> sampleCounsellors = [
  CounsellorModel(
    name: 'Sarah Jenkins',
    title: 'SENIOR CAREER COUNSELOR',
    rating: 4.9,
    reviews: 124,
    imageUrl: AppImages.mockSarahJenkins,
    expertise: ['UNIVERSITY ADMISSIONS', 'INTERVIEW PREP'],
  ),
  CounsellorModel(
    name: 'Marcus Chen',
    title: 'ADMISSIONS STRATEGIST',
    rating: 4.8,
    reviews: 89,
    imageUrl: AppImages.mockMarcusChen,
    expertise: ['STUDY ABROAD', 'VISA GUIDANCE'],
  ),
  CounsellorModel(
    name: 'Elena Rodriguez',
    title: 'EDUCATION CONSULTANT',
    rating: 5.0,
    reviews: 56,
    imageUrl: AppImages.mockElenaRodriguez,
    expertise: ['IVY LEAGUE SPECIALIST', 'SCHOLARSHIP MENTOR'],
  ),
];
