import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import '../../utils/app_sizes.dart';
import '../../utils/scholarship_filters.dart';
import '../../models/scholarship_model.dart';
import '../../widgets/base_scaffold.dart';
class ScholarshipDetailView extends StatelessWidget {
  final ScholarshipModel scholarship;

  const ScholarshipDetailView({
    super.key,
    required this.scholarship,
  });

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final initial = ScholarshipFilters.getTitleAvatarInitial(scholarship.title);

    return BaseScaffold(
      currentIndex: 1,
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Scholarship Details',
          style: AppFonts.appBarTitle,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.p16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: const Color(0xFFEDE9FE),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Color(0xFF4B3BC8),
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        scholarship.title,
                        style: AppFonts.sectionHeadingLarge.copyWith(fontSize: 20),
                      ),
                      if (scholarship.subtitle.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          scholarship.subtitle,
                          style: AppFonts.welcomeLabel.copyWith(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p24),
            _buildDescriptionBody(scholarship.description),
            if (scholarship.eligibilityCriteria.isNotEmpty) ...[
              const SizedBox(height: AppSizes.p24),
              _buildListSection('Eligibility Criteria', scholarship.eligibilityCriteria),
            ],
            if (scholarship.howToApply.isNotEmpty) ...[
              const SizedBox(height: AppSizes.p24),
              _buildListSection('How To Apply', scholarship.howToApply),
            ],
            if (scholarship.benefits.isNotEmpty) ...[
              const SizedBox(height: AppSizes.p24),
              _buildListSection('Scholarship Benefits', scholarship.benefits),
            ],
            if (scholarship.externalUrl != null &&
                scholarship.externalUrl!.trim().isNotEmpty) ...[
              const SizedBox(height: AppSizes.p24),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _openUrl(scholarship.externalUrl!),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('Visit Official Link'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryGreen,
                    side: const BorderSide(color: AppColors.primaryGreen),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSizes.p48),
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionBody(String description) {
    final trimmed = description.trim();
    if (trimmed.isEmpty) {
      return Text(
        'No description available.',
        style: AppFonts.welcomeLabel.copyWith(
          fontSize: 14,
          height: 1.6,
          color: AppColors.textSecondary,
          fontStyle: FontStyle.italic,
        ),
      );
    }

    final paragraphs = trimmed
        .split(RegExp(r'\n+'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    if (paragraphs.isEmpty) {
      return Text(
        trimmed,
        softWrap: true,
        style: AppFonts.welcomeLabel.copyWith(
          fontSize: 14,
          height: 1.6,
          color: AppColors.textSecondary,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: paragraphs.map((paragraph) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            paragraph,
            softWrap: true,
            style: AppFonts.welcomeLabel.copyWith(
              fontSize: 14,
              height: 1.6,
              color: AppColors.textSecondary,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildListSection(String title, List<String> points) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppFonts.sectionHeading),
        const SizedBox(height: 12),
        ...points.map(
          (point) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Icon(Icons.circle, size: 6, color: AppColors.textMuted),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    point,
                    style: AppFonts.welcomeLabel.copyWith(
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
