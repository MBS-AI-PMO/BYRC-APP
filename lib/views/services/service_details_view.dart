import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../utils/media_url_resolver.dart';
import '../../data/services/content_api_service.dart';
import '../../data/services/profile_api_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_fonts.dart';
import '../../utils/app_images.dart';
import '../../models/service_model.dart';
import 'widgets/scholarship_list_item.dart';
import 'widgets/guidance_video_card.dart';
import 'service_scholarships_view.dart';
import '../../utils/scholarship_filters.dart';
import '../../widgets/scholarship_filter_row.dart';
import '../../widgets/base_scaffold.dart';
import '../booking/book_counsellor_view.dart';
import '../auth/sign_in_view.dart';
import '../dashboard/dashboard_view.dart';
import '../../providers/auth_provider.dart';
import 'package:provider/provider.dart';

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
  final ContentApiService _contentApiService = ContentApiService();
  final ProfileApiService _profileApiService = ProfileApiService();

  bool _loading = true;
  Map<String, dynamic>? _serviceData;
  List<Map<String, dynamic>> _filterDefinitions =
      ScholarshipFilters.getDefaultFilterDefinitions();
  Map<String, List<String>> _selectedFilterValues = {};
  bool _searchPerformed = false;
  List<Map<String, dynamic>> _filteredCards = [];

  String selectedLinkTab = 'national';

  static const int _maxScholarshipsOnDetail = 5;

  @override
  void initState() {
    super.initState();
    _loadServiceDetails();
  }

  bool _isFilterSectionVisible(Map<String, dynamic> service) {
    final active = service['filter_section_active'];
    if (active == false ||
        active == 0 ||
        active == '0' ||
        active.toString().trim().toLowerCase() == 'false') {
      return false;
    }
    return true;
  }

  bool _asEnabled(dynamic value, {bool defaultValue = true}) {
    if (value == null) return defaultValue;
    if (value is bool) return value;
    if (value is num) return value == 1;
    final normalized = value.toString().trim().toLowerCase();
    if (normalized == '1' || normalized == 'true') return true;
    if (normalized == '0' || normalized == 'false') return false;
    return defaultValue;
  }

  String _stripHtml(String input) {
    if (input.isEmpty) return input;
    var text = input
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return text;
  }

  String _featureImageUrl(Map<String, dynamic> service) {
    final fromApi = MediaUrlResolver.pickServiceFeatureImagePath(service);
    final fromList = widget.service.headerImage?.trim();
    final raw = (fromApi != null && fromApi.isNotEmpty) ? fromApi : fromList;
    return MediaUrlResolver.getServiceFeatureImageUrl(raw);
  }

  Future<void> _loadServiceDetails() async {
    setState(() => _loading = true);
    try {
      String? identifier = widget.service.identifier?.trim();
      if (identifier == null || identifier.isEmpty) {
        identifier = widget.service.title
            .trim()
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9\s-]'), '')
            .replaceAll(RegExp(r'\s+'), '-');
      }
      if (identifier.isEmpty) {
        setState(() {
          _serviceData = null;
          _loading = false;
        });
        return;
      }
      Map<String, dynamic>? serviceData;
      try {
        final response =
            await _contentApiService.getPublicServiceDetails(identifier);
        final data = response['data'];
        if (data is Map<String, dynamic>) serviceData = data;
      } catch (_) {
        serviceData = null;
      }

      final availableFilters = <Map<String, dynamic>>[];
      try {
        final filtersResponse = await _contentApiService.getActiveFilters();
        final rawFilters = filtersResponse['data'];
        if (rawFilters is List) {
          for (final item in rawFilters) {
            if (item is Map) availableFilters.add(item.cast<String, dynamic>());
          }
        }
      } catch (_) {
        // Keep default filters if active-filters API fails.
      }

      final filterDefs = serviceData != null
          ? ScholarshipFilters.resolveServiceFilters(serviceData, availableFilters)
          : <Map<String, dynamic>>[];

      setState(() {
        _serviceData = serviceData;
        _filterDefinitions = ScholarshipFilters.effectiveFilterDefinitions(filterDefs);
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _serviceData = null;
        _filterDefinitions = ScholarshipFilters.getDefaultFilterDefinitions();
        _loading = false;
      });
    }
  }

  Future<void> _openExternalLink(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _handleBookAction() async {
    try {
      final servicePayload = _serviceData ?? const <String, dynamic>{};
      final completion = await _profileApiService.checkProfileCompletion();
      final isComplete = completion['is_complete'] == true;
      final percentages = completion['completion_percentages'];
      final overall = percentages is Map<String, dynamic> ? (percentages['overall'] ?? 0) : 0;
      final overallValue = overall is num ? overall.toInt() : int.tryParse(overall.toString()) ?? 0;

      if (!isComplete || overallValue < 100) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please complete your profile 100% before applying.'),
          ),
        );
        return;
      }

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BookCounsellorView(
            serviceIdentifier:
                (servicePayload['slug'] ?? servicePayload['identifier'] ?? widget.service.identifier)?.toString(),
            serviceTitle: (servicePayload['title'] ?? widget.service.title).toString(),
            serviceType: (servicePayload['service_type'] ?? widget.service.serviceType)?.toString(),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to verify profile completion. Please try again.'),
        ),
      );
    }
  }

  String _serviceSlug() {
    final service = _serviceData ?? const <String, dynamic>{};
    final slug = service['slug']?.toString().trim();
    if (slug != null && slug.isNotEmpty) return slug;
    final id = widget.service.identifier?.trim();
    if (id != null && id.isNotEmpty) return id;
    return widget.service.title
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s-]'), '')
        .replaceAll(RegExp(r'\s+'), '-');
  }

  List<Map<String, dynamic>> _allScholarshipCards(Map<String, dynamic> service) {
    return ScholarshipFilters.parseFilterCards(service['filter_cards']);
  }

  List<Map<String, dynamic>> _scholarshipCardsToShow(Map<String, dynamic> service) {
    final all = _allScholarshipCards(service);
    final cards = _searchPerformed
        ? ScholarshipFilters.filterScholarshipCards(
            all,
            _selectedFilterValues,
            _filterDefinitions,
          )
        : all;
    if (cards.length <= _maxScholarshipsOnDetail) return cards;
    return cards.sublist(0, _maxScholarshipsOnDetail);
  }

  void _handleScholarshipSearch() {
    final service = _serviceData;
    if (service == null) return;
    final all = _allScholarshipCards(service);
    setState(() {
      _searchPerformed = true;
      _filteredCards = ScholarshipFilters.filterScholarshipCards(
        all,
        _selectedFilterValues,
        _filterDefinitions,
      );
    });
  }

  void _openViewAllScholarships(Map<String, dynamic> service) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ServiceScholarshipsView(
          serviceSlug: _serviceSlug(),
          serviceTitle: (service['title'] ?? widget.service.title).toString(),
          sectionTitle:
              (service['filter_section_title'] ?? 'Scholarships').toString(),
          initialSelectedFilters: Map.from(_selectedFilterValues),
          initialFiltersApplied: _searchPerformed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;
    final service = _serviceData ?? const <String, dynamic>{};
    final title = (service['title'] ?? widget.service.title).toString();
    final subtitle = (service['excerpt'] ?? widget.service.subtitle).toString();
    final description = _stripHtml((service['description'] ?? widget.service.description).toString());
    final featureImage = _featureImageUrl(service);
    final filterSectionEnabled = _isFilterSectionVisible(service);
    final linksSectionEnabled = _asEnabled(service['links_section_active'], defaultValue: false);
    final allScholarshipCards = _allScholarshipCards(service);
    final scholarshipCardsToShow = _scholarshipCardsToShow(service);
    final hasMoreScholarships = _searchPerformed
        ? _filteredCards.length > _maxScholarshipsOnDetail
        : allScholarshipCards.length > _maxScholarshipsOnDetail;
    final dynamic videosRaw = service['service_videos'] ?? service['videos'];
    final List<Map<String, dynamic>> videos = videosRaw is List
        ? videosRaw
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .where((video) => _asEnabled(video['status'], defaultValue: true))
            .toList()
        : const [];
    final dynamic linksRaw = service['service_links'] ?? service['links'];
    final List<Map<String, dynamic>> links = linksRaw is List
        ? linksRaw
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .where((link) => _asEnabled(link['status'], defaultValue: true))
            .where((link) {
              final hasHeading = (link['heading'] ?? link['title'] ?? '').toString().trim().isNotEmpty;
              final hasUrl = (link['url'] ?? link['primary_btn_url'] ?? '').toString().trim().isNotEmpty;
              return hasHeading && hasUrl;
            })
            .toList()
        : const [];
    final nationalLinks = links.where((link) => (link['type']?.toString().toLowerCase() == 'national')).toList();
    final internationalLinks =
        links.where((link) => (link['type']?.toString().toLowerCase() == 'international')).toList();
    final hasLinkData = nationalLinks.isNotEmpty || internationalLinks.isNotEmpty;
    final showLinksSection =
        linksSectionEnabled && hasLinkData && (service['service_links'] != null || service['links'] != null);
    final hasBothLinkTabs = nationalLinks.isNotEmpty && internationalLinks.isNotEmpty;
    final effectiveTab = selectedLinkTab == 'international' && internationalLinks.isNotEmpty
        ? 'international'
        : (nationalLinks.isNotEmpty ? 'national' : 'international');
    final visibleLinks = effectiveTab == 'international' ? internationalLinks : nationalLinks;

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
          // IconButton(
          //   icon: const Icon(Icons.share_outlined, color: AppColors.textPrimary),
          //   onPressed: () {},
          // ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 30),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primaryGreen),
                ),
              ),
            // Header Image
            Container(
              height: 220,
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    featureImage.isEmpty
                        ? Image.asset(
                            AppImages.homeHero,
                            fit: BoxFit.cover,
                          )
                        : Image.network(
                            featureImage,
                            key: ValueKey(featureImage),
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return Container(
                                color: AppColors.backgroundGrey,
                                alignment: Alignment.center,
                                child: const CircularProgressIndicator(
                                  color: AppColors.primaryGreen,
                                  strokeWidth: 2,
                                ),
                              );
                            },
                            errorBuilder: (_, __, ___) => Image.asset(
                              AppImages.homeHero,
                              fit: BoxFit.cover,
                            ),
                          ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                        ),
                      ),
                    ),
                    Container(
                padding: const EdgeInsets.all(AppSizes.p20),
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
                      title.split(' ').isNotEmpty ? title.split(' ').first : 'Service',
                      style: AppFonts.heroTitle.copyWith(fontSize: 28),
                    ),
                  ],
                ),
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
                          title,
                          style: AppFonts.sectionHeadingLarge.copyWith(fontSize: 22),
                        ),
                      ),
                      // Container(
                      //   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      //   decoration: BoxDecoration(
                      //     color: Colors.blue.withOpacity(0.1),
                      //     borderRadius: BorderRadius.circular(20),
                      //   ),
                      //   child: Row(
                      //     children: [
                      //       // const Icon(Icons.star, color: Colors.blue, size: 14),
                      //       // const SizedBox(width: 4),
                      //       // Text(
                      //       //   '4.9',
                      //       //   style: AppFonts.badgeText.copyWith(color: AppColors.primaryBlue),
                      //       // ),
                      //     ],
                      //   ),
                      // ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: AppFonts.welcomeLabel.copyWith(color: AppColors.textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: AppSizes.p20),
                  const Text(
                    'Unlock Global Education Opportunities',
                    style: AppFonts.sectionHeading,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: AppFonts.welcomeLabel.copyWith(color: AppColors.textSecondary, fontSize: 13, height: 1.5),
                  ),
                  if (showLinksSection) ...[
                    const SizedBox(height: AppSizes.p20),
                    Text(
                      (service['links_section_title'] ??
                              'Youth of Balochistan can Online Booking Session for $title Nationally and Internationally')
                          .toString(),
                      style: AppFonts.infoNotice.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ],
              ),
            ),

            if (filterSectionEnabled) const Divider(height: 48),

            if (filterSectionEnabled)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (service['filter_section_title'] ?? 'Available Scholarship')
                          .toString(),
                      style: AppFonts.sectionHeading,
                    ),
                    const SizedBox(height: AppSizes.p16),
                    ScholarshipFilterRow(
                      filterDefinitions: _filterDefinitions,
                      selectedFilterValues: _selectedFilterValues,
                      onFilterChanged: (key, values) {
                        setState(() {
                          if (values.isEmpty) {
                            _selectedFilterValues.remove(key);
                          } else {
                            _selectedFilterValues[key] = values;
                          }
                        });
                      },
                      onSearch: _handleScholarshipSearch,
                      onViewAll: () => _openViewAllScholarships(service),
                      showViewAll: true,
                    ),
                    const SizedBox(height: AppSizes.p24),
                    if (allScholarshipCards.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'No scholarships listed yet.',
                          style: AppFonts.welcomeLabel.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    else if (_searchPerformed && scholarshipCardsToShow.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'No results found for the selected filters.',
                            style: AppFonts.welcomeLabel.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      )
                    else
                      ...scholarshipCardsToShow.map(
                        (card) => ScholarshipListItem(
                          card: card,
                          serviceTitle: title,
                        ),
                      ),
                    if (hasMoreScholarships && scholarshipCardsToShow.isNotEmpty) ...[
                      const SizedBox(height: AppSizes.p8),
                      Center(
                        child: TextButton(
                          onPressed: () => _openViewAllScholarships(service),
                          child: Text(
                            'View all ${allScholarshipCards.length} scholarships',
                            style: AppFonts.welcomeLabel.copyWith(
                              color: AppColors.primaryGreen,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            if (videos.isNotEmpty) const Divider(height: 48),

            // Video Section
            if (videos.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
                child: Text(
                  'Guidance Videos for $title',
                  style: AppFonts.sectionHeading,
                ),
              ),
            if (videos.isNotEmpty) const SizedBox(height: AppSizes.p8),
            ...videos.map(
              (video) => GuidanceVideoCard(
                title: (video['heading'] ?? 'Guidance Video').toString(),
                description: _stripHtml((video['description'] ?? 'No description available').toString()),
                views: 'BYRC',
                timeAgo: '',
              ),
            ),

            if (showLinksSection) const Divider(height: 48),
            if (showLinksSection)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
                child: Text(
                  (service['links_section_title'] ??
                          'Youth of Balochistan can Online Booking Session for $title Nationally and Internationally')
                      .toString(),
                  style: AppFonts.sectionHeading,
                ),
              ),
            if (showLinksSection) const SizedBox(height: 12),
            if (showLinksSection && hasBothLinkTabs)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => selectedLinkTab = 'national'),
                        style: OutlinedButton.styleFrom(
                          backgroundColor:
                              effectiveTab == 'national' ? AppColors.primaryGreen : Colors.white,
                          side: const BorderSide(color: AppColors.cardBorder),
                        ),
                        child: Text(
                          'National',
                          style: AppFonts.welcomeLabel.copyWith(
                            color: effectiveTab == 'national' ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => selectedLinkTab = 'international'),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: effectiveTab == 'international'
                              ? AppColors.primaryGreen
                              : Colors.white,
                          side: const BorderSide(color: AppColors.cardBorder),
                        ),
                        child: Text(
                          'International',
                          style: AppFonts.welcomeLabel.copyWith(
                            color: effectiveTab == 'international' ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (showLinksSection) const SizedBox(height: 14),
            if (showLinksSection)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
                child: Column(
                  children: visibleLinks.map((link) {
                    final heading = (link['heading'] ?? link['title'] ?? 'Link').toString();
                    final description = _stripHtml((link['description'] ?? '').toString());
                    final url = (link['url'] ?? link['primary_btn_url'] ?? '').toString();
                    final btnText = (link['primary_btn_text'] ?? 'View').toString();
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.cardBorder),
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.white,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(heading, style: AppFonts.sectionHeading.copyWith(fontSize: 14)),
                                if (description.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    description,
                                    style: AppFonts.welcomeLabel
                                        .copyWith(fontSize: 12, color: AppColors.textSecondary),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: url.isEmpty ? null : () => _openExternalLink(url),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryGreen,
                              foregroundColor: Colors.white,
                            ),
                            child: Text(
                              btnText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),

            const SizedBox(height: AppSizes.p24),
            const SizedBox(height: AppSizes.p8),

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
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => isLoggedIn ? const DashboardView() : const SignInView(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primaryGreen,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: Text(
                      isLoggedIn ? 'Go to Dashboard' : 'Sign In Now',
                      style: AppFonts.welcomeLabel.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen,
                      ),
                    ),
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
                  onPressed: _handleBookAction,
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
                      Text(
                        (service['primary_btn_text'] ?? 'Book Counsellor').toString(),
                        style: AppFonts.metricValue.copyWith(color: AppColors.white, fontSize: 16),
                      ),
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

}
