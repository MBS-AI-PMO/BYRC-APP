import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_fonts.dart';
import '../../models/service_model.dart';
import 'widgets/scholarship_list_item.dart';
import 'widgets/guidance_video_card.dart';
import 'widgets/feature_included_card.dart';
import '../../widgets/base_scaffold.dart';
import '../booking/book_counsellor_view.dart';

class ServiceDetailsView extends StatefulWidget {
  final ServiceModel service;

  const ServiceDetailsView({
    super.key,
    required this.service,
  });

  @override
  State<ServiceDetailsView> createState() => _ServiceDetailsViewState();
}

class _ServiceDetailsViewState extends State<ServiceDetailsView> {
  String selectedCountry = 'UK';
  String selectedDiscipline = 'Computer Science / Information...';
  String selectedProgram = 'BSc';

  final List<String> countries = [
    'UK', 'USA', 'Canada', 'Australia', 'Germany', 'Turkey', 'Italy', 'China', 'UAE', 'Pakistan'
  ];

  final List<String> disciplines = [
    'Computer Science / Information...', 
    'Engineering & Technology', 
    'Medical & Health Sciences', 
    'Social Sciences', 
    'Arts & Humanities', 
    'Business & Management',
    'Environmental Science'
  ];

  final List<String> programs = [
    'BSc', 'MSc', 'PhD', 'Diploma', 'Fellowship', 'Short Course', 'Associate Degree'
  ];

  void _showSelectionSheet(String label, List<String> options, String currentValue, Function(String) onSelect) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.p24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Select $label',
                style: AppFonts.sectionHeadingLarge,
              ),
              const SizedBox(height: AppSizes.p16),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final option = options[index];
                    final isSelected = option == currentValue;
                    
                    return ListTile(
                      title: Text(
                        option,
                        style: AppFonts.welcomeLabel.copyWith(
                          color: isSelected ? AppColors.primaryGreen : AppColors.textPrimary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.primaryGreen) : null,
                      onTap: () {
                        onSelect(option);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      currentIndex: 1, // Services index
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Service Details',
          style: AppFonts.appBarTitle,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: AppColors.textPrimary),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Image
            Container(
              height: 220,
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                image: const DecorationImage(
                  image: NetworkImage('https://images.unsplash.com/photo-1523050853063-913ec989e9c3?q=80&w=600'), // Replace with actual asset if available
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(AppSizes.p20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'SERVICE',
                        style: AppFonts.badgeText.copyWith(color: AppColors.white),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.service.title.split(' ')[0], // Just the main subject
                      style: AppFonts.heroTitle.copyWith(fontSize: 28),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSizes.p20),

            // Title & Info
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.service.title,
                          style: AppFonts.sectionHeadingLarge.copyWith(fontSize: 22),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.star, color: Colors.blue, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              '4.9',
                              style: AppFonts.badgeText.copyWith(color: AppColors.primaryBlue),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.service.subtitle,
                    style: AppFonts.welcomeLabel.copyWith(color: AppColors.textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: AppSizes.p20),
                  const Text(
                    'Unlock Global Education Opportunities',
                    style: AppFonts.sectionHeading,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.service.description,
                    style: AppFonts.welcomeLabel.copyWith(color: AppColors.textSecondary, fontSize: 13, height: 1.5),
                  ),
                  const SizedBox(height: AppSizes.p24),
                  Text(
                    'We help you:',
                    style: AppFonts.sectionHeading.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: AppSizes.p12),
                  ...widget.service.helpPoints.map((point) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle_outline, color: AppColors.primaryGreen, size: 18),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            point,
                            style: AppFonts.welcomeLabel.copyWith(color: AppColors.textSecondary, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  )),
                  const SizedBox(height: AppSizes.p20),
                  Text(
                    'Youth of Balochistan can Online Booking Session for Career Counseling Nationally and Internationally',
                    style: AppFonts.infoNotice.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            const Divider(height: 48),

            // Available Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Available Scholarship',
                    style: AppFonts.sectionHeading,
                  ),
                  const SizedBox(height: AppSizes.p16),
                  
                  // Filters UI Placeholder
                  Row(
                    children: [
                      const Icon(Icons.filter_list, color: AppColors.primaryGreen, size: 20),
                      const SizedBox(width: 8),
                      Text('Filter', style: AppFonts.sectionHeading.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: AppSizes.p16),
                  _buildDropdown('Country', selectedCountry, () {
                    _showSelectionSheet('Country', countries, selectedCountry, (val) {
                      setState(() => selectedCountry = val);
                    });
                  }),
                  const SizedBox(height: AppSizes.p12),
                  _buildDropdown('Discipline', selectedDiscipline, () {
                    _showSelectionSheet('Discipline', disciplines, selectedDiscipline, (val) {
                      setState(() => selectedDiscipline = val);
                    });
                  }),
                  const SizedBox(height: AppSizes.p12),
                  _buildDropdown('Program', selectedProgram, () {
                    _showSelectionSheet('Program', programs, selectedProgram, (val) {
                      setState(() => selectedProgram = val);
                    });
                  }),
                  
                  const SizedBox(height: AppSizes.p24),
                  
                  const ScholarshipListItem(title: 'British Council Scholarships for Pakistani Students'),
                  const ScholarshipListItem(title: 'University of Dundee - Global Excellence Scholarship'),
                  const ScholarshipListItem(title: 'University of Nottingham - Outstanding Achievement Scholarship'),
                  const ScholarshipListItem(title: 'University of Westminster - Undergraduate Full Scholarship'),
                ],
              ),
            ),

            const Divider(height: 48),

            // Video Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              child: const Text(
                'Guidance Videos for Career Counseling',
                style: AppFonts.sectionHeading,
              ),
            ),
            const SizedBox(height: AppSizes.p8),
            const GuidanceVideoCard(
              title: 'What is Career Counselling?',
              description: 'Understand how certified career counselors guide you in selecting the right career or academic...',
              views: '45K views',
              timeAgo: '5 days ago',
            ),

            const SizedBox(height: AppSizes.p24),

            // What's Included
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "What's Included",
                    style: AppFonts.sectionHeading,
                  ),
                  const SizedBox(height: AppSizes.p16),
                  const Row(
                    children: [
                      Expanded(
                        child: FeatureIncludedCard(
                          title: 'Psychometric Testing',
                          description: 'Deep dive into your personality and aptitude.',
                          icon: Icons.psychology_outlined,
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: FeatureIncludedCard(
                          title: 'University Selection',
                          description: 'Strategic planning for your higher education.',
                          icon: Icons.school_outlined,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSizes.p32),

            // CTA Banner
            Container(
              margin: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              padding: const EdgeInsets.all(AppSizes.p24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00563B), Color(0xFF00A34D)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(
                    'New to BYRC?',
                    style: AppFonts.sectionHeadingLarge.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sign in to track your progress and get personalized recommendations.',
                    style: AppFonts.heroSubtitle.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: AppSizes.p16),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primaryGreen,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: Text('Sign In Now', style: AppFonts.welcomeLabel.copyWith(fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSizes.p32),

            // Book Counsellor Button (At the end of content)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              child: Container(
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
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const BookCounsellorView()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shadowColor: Colors.transparent,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.calendar_today_outlined, size: 20),
                      const SizedBox(width: 12),
                      Text('Book Counsellor', style: AppFonts.metricValue.copyWith(color: AppColors.white, fontSize: 16)),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: AppSizes.p48),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, String value, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppFonts.detailLabel.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    value, 
                    style: AppFonts.welcomeLabel.copyWith(fontSize: 13, color: AppColors.textPrimary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
