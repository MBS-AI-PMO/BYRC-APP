import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_fonts.dart';
import '../../models/scholarship_model.dart';
import '../../widgets/base_scaffold.dart';
import '../booking/book_counsellor_view.dart';

class ScholarshipDetailView extends StatelessWidget {
  final ScholarshipModel scholarship;

  const ScholarshipDetailView({
    super.key,
    required this.scholarship,
  });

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
                image: DecorationImage(
                  image: NetworkImage(scholarship.imageUrl),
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
                alignment: Alignment.bottomLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Scholarship',
                    style: AppFonts.badgeText,
                  ),
                ),
              ),
            ),

            const SizedBox(height: AppSizes.p20),

            // Content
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
                          scholarship.title,
                          style: AppFonts.sectionHeadingLarge.copyWith(fontSize: 22),
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.yellow.shade700, size: 16),
                          const SizedBox(width: 4),
                          const Text(
                            '4.9',
                            style: AppFonts.badgeText,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    scholarship.subtitle,
                    style: AppFonts.sectionHeading,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    scholarship.description,
                    style: AppFonts.welcomeLabel.copyWith(fontSize: 13, height: 1.5),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  _buildSection('Program Overview', scholarship.programOverview),
                  
                  const SizedBox(height: 24),
                  
                  _buildListSection('Eligibility Criteria', scholarship.eligibilityCriteria),
                  
                  const SizedBox(height: 24),
                  
                  _buildListSection('How To Apply', scholarship.howToApply),
                  
                  const SizedBox(height: 24),
                  
                  _buildListSection('Scholarship Benefits', scholarship.benefits),
                  
                  const SizedBox(height: 24),
                  
                  _buildSection(
                    'Why Apply Through Our Platform',
                    'Our platform focuses on providing students from the Balochistan region with high-quality education information, strategic planning for university placement, and end-to-end support for scholarship applications. By using our services, you gain access to certified counselors who understand your specific needs and challenges.',
                  ),

                  const SizedBox(height: 32),

                  // Action Button
                  Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: AppColors.buttonGradient,
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ElevatedButton(
                      onPressed: () {},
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
                          Text('Book Counsellor', style: AppFonts.metricValue),
                          const SizedBox(width: 12),
                          const Icon(Icons.arrow_forward, size: 20),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Social Share
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Share', style: AppFonts.detailLabel),
                      const SizedBox(width: 12),
                      _buildSocialIcon(Icons.facebook),
                      const SizedBox(width: 8),
                      _buildSocialIcon(Icons.camera_alt_outlined), // Instagram rep
                      const SizedBox(width: 8),
                      _buildSocialIcon(Icons.link), // LinkedIn rep
                    ],
                  ),

                  const Divider(height: 48),

                  // Comments
                  Text(
                    'Comments (${scholarship.comments.length < 10 ? '0${scholarship.comments.length}' : scholarship.comments.length})',
                    style: AppFonts.sectionHeadingLarge,
                  ),
                  const SizedBox(height: 16),
                  ...scholarship.comments.map((comment) => _buildCommentItem(comment)),

                  const Divider(height: 48),

                  // Comment Form
                  const Text(
                    'Leave A Comment',
                    style: AppFonts.sectionHeadingLarge,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField('Full Name'),
                  const SizedBox(height: 12),
                  _buildTextField('Email'),
                  const SizedBox(height: 12),
                  _buildTextField('Linkedln'),
                  const SizedBox(height: 12),
                  _buildTextField('Write Your Comment', maxLines: 4),
                  const SizedBox(height: 24),
                  
                  // Send Message Button
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentYellow,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text('Send Message', style: AppFonts.metricValue.copyWith(color: AppColors.white)),
                  ),

                  const SizedBox(height: 64),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
          Text(
            content,
            style: AppFonts.welcomeLabel.copyWith(fontSize: 13, height: 1.5),
          ),
      ],
    );
  }

  Widget _buildListSection(String title, List<String> points) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppFonts.sectionHeading),
        const SizedBox(height: 12),
        ...points.map((point) => Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 6.0),
                child: Icon(Icons.circle, size: 6, color: AppColors.textMuted),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  point,
                  style: AppFonts.welcomeLabel.copyWith(fontSize: 13, height: 1.5),
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }

  Widget _buildSocialIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.backgroundLight,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 18, color: AppColors.textSecondary),
    );
  }

  Widget _buildCommentItem(CommentModel comment) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundImage: NetworkImage(comment.avatarUrl),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      comment.userName,
                      style: AppFonts.sectionHeading.copyWith(fontSize: 15),
                    ),
                    Text(
                      comment.date,
                      style: AppFonts.detailLabel,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  comment.comment,
                  style: AppFonts.welcomeLabel.copyWith(fontSize: 13, height: 1.4, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String hint, {int maxLines = 1}) {
    return TextField(
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppFonts.welcomeLabel.copyWith(color: AppColors.textMuted, fontSize: 13),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primaryGreen),
        ),
      ),
    );
  }
}
