import 'package:flutter/material.dart';

class CommentModel {
  final String userName;
  final String comment;
  final String avatarUrl;
  final String date;

  CommentModel({
    required this.userName,
    required this.comment,
    required this.avatarUrl,
    required this.date,
  });
}

class ScholarshipModel {
  final String title;
  final String subtitle;
  final String description;
  final String imageUrl;
  final double rating;
  final String programOverview;
  final List<String> eligibilityCriteria;
  final List<String> howToApply;
  final List<String> benefits;
  final List<CommentModel> comments;

  ScholarshipModel({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.imageUrl,
    this.rating = 4.9,
    required this.programOverview,
    required this.eligibilityCriteria,
    required this.howToApply,
    required this.benefits,
    required this.comments,
  });
}

// Dummy Data
final sampleScholarship = ScholarshipModel(
  title: 'University of Dundee – Global Excellence Scholarship',
  subtitle: 'Study in the UK with Excellence – Rewarding Academic Achievement',
  description: 'The University of Dundee is pleased to offer one of their most prestigious scholarships, the Global Excellence Scholarship, to international students starting their postgraduate or undergraduate degrees in the UK. This scholarship is aimed at students who have demonstrated academic excellence and are eager to contribute to the university community.',
  imageUrl: 'https://images.unsplash.com/photo-1523050853063-913ec989e9c3?q=80&w=600',
  programOverview: 'The Global Excellence Scholarship is designed for high-achieving international students from around the world who want to pursue a degree in a various of disciplines at the University of Dundee. The university provides a stimulating and supportive academic environment, helping students reach their full potential and prepare for successful careers.',
  eligibilityCriteria: [
    'Have a high academic achievement (equivalent to a UK 1st class honors degree) as determined by the University of Dundee.',
    'Hold an offer to study a full-time, on-campus postgraduate taught or undergraduate program at the University of Dundee.',
    'Applicable programs include Computer Science, Engineering, Medical Sciences, Social Sciences, Arts & Humanities, Business & Management, and Environmental Science.',
    'Compete and submit an application for the scholarship by the specified deadline.',
  ],
  howToApply: [
    'Apply for admission to your chosen eligible degree program at the University of Dundee.',
    'Once you receive an offer, hold an offer from the University of Dundee, you will be invited to submit a scholarship application via the university portal.',
    'Submit your scholarship application along with all required supporting documentation.',
    'The University will review applications and notify successful candidates of their scholarship award via email.',
  ],
  benefits: [
    'Up to £5,000 allowance for every year of full-time study.',
    'Access to University of Dundee\'s world-class facilities and resources.',
    'Opportunity to network with high-achieving student peers from around the world.',
    'Dedicated support from the International Engagement and Admissions team to assist with your educational goals.',
  ],
  comments: [
    CommentModel(
      userName: 'Ayesha B.',
      comment: 'Such a great opportunity! I applying. The platform helps me lot to understand the detail and the link provided helped a lot. Definitely recommended this scholarship.',
      avatarUrl: 'https://i.pravatar.cc/150?u=ayesha',
      date: '5 days ago',
    ),
    CommentModel(
      userName: 'Imran Malik',
      comment: 'I had about scholarship but didn\'t know the detail and now I have detailed from here. Good way to knowing detail about everything. Thanks for sharing this.',
      avatarUrl: 'https://i.pravatar.cc/150?u=imran',
      date: '1 week ago',
    ),
    CommentModel(
      userName: 'Sana Ullah',
      comment: 'This is my first time for me looking for scholarship and I found it here. Thanks for this. It really helping me lot. I will share this with my friends too.',
      avatarUrl: 'https://i.pravatar.cc/150?u=sana',
      date: '2 weeks ago',
    ),
  ],
);
