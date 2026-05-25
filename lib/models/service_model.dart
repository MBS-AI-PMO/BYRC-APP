import 'package:flutter/material.dart';

class ServiceModel {
  final String? identifier;
  final String? serviceType;
  final String title;
  final String subtitle;
  final IconData icon;
  final String? headerImage;
  final String description;
  final List<String> helpPoints;

  const ServiceModel({
    this.identifier,
    this.serviceType,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.headerImage,
    required this.description,
    required this.helpPoints,
  });
}

// Dummy data for services
final List<ServiceModel> appServices = [
  const ServiceModel(
    title: 'Career Counseling',
    subtitle: 'Personalized guidance through one-on-one and group sessions.',
    icon: Icons.school_outlined,
    description: 'Understand how certified career counselors guide you in selecting the right career or academic path.',
    helpPoints: [
      'Personalized Career Roadmap',
      'Interest & Aptitude Assessment',
      'One-on-One Mentorship',
      'Group Counseling Sessions',
    ],
  ),
  const ServiceModel(
    title: 'Behavioral Change',
    subtitle: 'Financial advice and seed funding opportunities.',
    icon: Icons.psychology_outlined,
    description: 'Our program helps you develop the right mindset and financial discipline for success.',
    helpPoints: [
      'Financial Management Workshops',
      'Mindset Coaching',
      'Seed Funding Guidance',
      'Community Support',
    ],
  ),
  const ServiceModel(
    title: 'Fellowship / Scholarship',
    subtitle: 'Explore scholarships, entrance prep, and academic guidance.',
    icon: Icons.import_contacts_outlined,
    description: 'Expert support for securing fellowships and scholarships internationally and nationally.',
    helpPoints: [
      'Scholarship Identification',
      'Application Strategy',
      'Statement of Purpose writing',
      'Recommendation Letter guidance',
      'Interview preparation',
    ],
  ),
  const ServiceModel(
    title: 'Job Placement',
    subtitle: 'Find job opportunities, get referred, and connect with industries.',
    icon: Icons.work_outline,
    description: 'Bridging the gap between qualified candidates and top-tier employers.',
    helpPoints: [
      'CV & Resume Review',
      'Industry Connections',
      'Job Fair Alerts',
      'Interview Referral System',
    ],
  ),
  const ServiceModel(
    title: 'Business Management',
    subtitle: 'Learn how to start and scale your own business.',
    icon: Icons.business_outlined,
    description: 'Comprehensive training for aspiring entrepreneurs and business owners.',
    helpPoints: [
      'Business Plan Development',
      'Marketing Strategies',
      'Operational Excellence',
      'Scale-up Support',
    ],
  ),
  const ServiceModel(
    title: 'Business Start-Ups',
    subtitle: 'Training and support for developing management skills.',
    icon: Icons.rocket_launch_outlined,
    description: 'Incubation support for innovative start-up ideas from Balochistan.',
    helpPoints: [
      'Idea Validation',
      'Minimum Viable Product coaching',
      'Investor Readiness',
      'Legal & Registration help',
    ],
  ),
];
