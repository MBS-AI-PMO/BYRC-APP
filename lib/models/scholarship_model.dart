import '../utils/scholarship_filters.dart';

class ScholarshipModel {
  final String title;
  final String slug;
  final String subtitle;
  final String description;
  final String? externalUrl;
  final List<String> eligibilityCriteria;
  final List<String> howToApply;
  final List<String> benefits;

  ScholarshipModel({
    required this.title,
    required this.slug,
    this.subtitle = '',
    required this.description,
    this.externalUrl,
    this.eligibilityCriteria = const [],
    this.howToApply = const [],
    this.benefits = const [],
  });

  factory ScholarshipModel.fromFilterCard(
    Map<String, dynamic> card, {
    String? parentServiceTitle,
  }) {
    final title = (card['title'] ?? '').toString();
    final description = ScholarshipFilters.getCardDescription(card);
    final slug = ScholarshipFilters.cardToSlug(card);

    List<String> parseList(dynamic raw) {
      if (raw is List) {
        return raw.map((e) => e.toString()).where((s) => s.trim().isNotEmpty).toList();
      }
      if (raw is String && raw.trim().isNotEmpty) {
        return [raw.trim()];
      }
      return [];
    }

    return ScholarshipModel(
      title: title,
      slug: slug,
      subtitle: parentServiceTitle ?? '',
      description: description.isNotEmpty
          ? description
          : 'Scholarship details will be available soon.',
      externalUrl: card['url']?.toString(),
      eligibilityCriteria: parseList(
        card['eligibility'] ?? card['eligibility_criteria'],
      ),
      howToApply: parseList(
        card['how_to_apply'] ?? card['application_process'],
      ),
      benefits: parseList(
        card['benefits'] ?? card['scholarship_benefits'],
      ),
    );
  }
}
