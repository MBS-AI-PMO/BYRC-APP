import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_sizes.dart';
import '../../../utils/app_fonts.dart';
import '../../../models/counsellor_model.dart';
import '../../main/main_view.dart';

class BookingSuccessSheet extends StatelessWidget {
  final CounsellorModel counsellor;
  final String date;
  final String time;
  final String? meetingLink;

  const BookingSuccessSheet({
    super.key,
    required this.counsellor,
    required this.date,
    required this.time,
    this.meetingLink,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.p24, vertical: AppSizes.p16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: AppSizes.p24),

          // Success Icon
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.successGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 48),
          ),
          const SizedBox(height: AppSizes.p20),

          // Title
          const Text(
            'Booking Confirmed!',
            style: AppFonts.dashboardHeading,
          ),
          const SizedBox(height: 8),
          const Text(
            'Your journey to a better career has just taken a big step forward.',
            textAlign: TextAlign.center,
            style: AppFonts.welcomeLabel,
          ),
          const SizedBox(height: AppSizes.p32),

          // Summary Card
          Container(
            padding: const EdgeInsets.all(AppSizes.p16),
            decoration: BoxDecoration(
              color: AppColors.backgroundGrey,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        counsellor.imageUrl, 
                        width: 50, 
                        height: 50, 
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 50,
                          height: 50,
                          color: AppColors.cardBorder,
                          child: const Icon(Icons.person, color: AppColors.textSecondary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          counsellor.name,
                          style: AppFonts.sectionHeading,
                        ),
                        Text(
                          counsellor.title,
                          style: AppFonts.expertiseTag.copyWith(color: AppColors.primaryGreen),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: 12),
                    Text(
                      date,
                      style: AppFonts.detailValue.copyWith(fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.access_time_outlined, size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: 12),
                    Text(
                      '$time - ${time.contains('AM') ? '02:30 PM' : '05:00 PM'}',
                      style: AppFonts.detailValue.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSizes.p32),

          // Action Buttons
          ElevatedButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const MainView()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: Text('Go to Dashboard', style: AppFonts.metricValue.copyWith(color: Colors.white)),
          ),
          const SizedBox(height: 12),
          if ((meetingLink ?? '').trim().isNotEmpty)
            TextButton.icon(
              onPressed: () async {
                final uri = Uri.tryParse(meetingLink!.trim());
                if (uri != null) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              icon: const Icon(Icons.link, size: 18, color: AppColors.primaryGreen),
              label: Text(
                'Join Zoom Meeting',
                style: AppFonts.welcomeLabel.copyWith(
                  color: AppColors.primaryGreen,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          if ((meetingLink ?? '').trim().isNotEmpty) const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.primaryGreen),
            label: Text(
              'Add to Calendar',
              style: AppFonts.welcomeLabel.copyWith(color: AppColors.primaryGreen, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          const SizedBox(height: AppSizes.p16),
        ],
      ),
    );
  }
}
