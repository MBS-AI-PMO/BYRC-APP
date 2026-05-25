import 'package:flutter/material.dart';
import '../../data/services/content_api_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_fonts.dart';
import '../../models/service_model.dart';
import 'widgets/service_grid_item.dart';
import 'widgets/services_hero_section.dart';
import 'service_details_view.dart';
import '../../widgets/custom_gradient_appbar.dart';
class ServicesView extends StatefulWidget {
  final bool scrollToAllServicesOnOpen;

  const ServicesView({
    super.key,
    this.scrollToAllServicesOnOpen = false,
  });

  @override
  State<ServicesView> createState() => ServicesViewState();
}

class ServicesViewState extends State<ServicesView> {
  static const String _allServicesFilter = 'All Services';
  static const List<String> _serviceFilters = <String>[
    _allServicesFilter,
    'Counseling',
    'Scholarship',
    'Job Placement',
    'Business',
  ];

  final ContentApiService _contentApiService = ContentApiService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey _availableServicesKey = GlobalKey();
  Stream<List<ServiceModel>> _servicesStream = const Stream.empty();
  List<ServiceModel> _latestServices = const [];
  String _selectedServiceType = _allServicesFilter;
  String _titleSearchQuery = '';

  @override
  void initState() {
    super.initState();
    _servicesStream = _servicesDataStream();
    if (widget.scrollToAllServicesOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) scrollToAllServicesSection();
      });
    }
  }

  Stream<List<ServiceModel>> _servicesDataStream() async* {
    final initial = await _loadServices();
    _latestServices = initial;
    yield initial;

    while (mounted) {
      await Future.delayed(const Duration(seconds: 8));
      if (!mounted) break;
      final next = await _loadServices();
      _latestServices = next;
      yield next;
    }
  }

  Future<List<ServiceModel>> _loadServices() async {
    try {
      final response = await _contentApiService.getPublicServices();
      final dynamic dataNode = response['data'];
      final dynamic rawServices = response['services'] ??
          (dataNode is Map<String, dynamic> ? dataNode['services'] : null) ??
          (dataNode is Map<String, dynamic> ? dataNode['data'] : null) ??
          (dataNode is List ? dataNode : null);

      if (rawServices is! List) return const <ServiceModel>[];

      final mapped = <ServiceModel>[];
      for (int i = 0; i < rawServices.length; i++) {
        if (rawServices[i] is! Map) continue;
        final item = (rawServices[i] as Map).cast<String, dynamic>();
        final title = (item['title'] ?? item['name'] ?? '').toString().trim();
        final excerpt = (item['excerpt'] ?? item['description'] ?? '').toString().trim();
        if (title.isEmpty && excerpt.isEmpty) continue;

        final icon = i < appServices.length ? appServices[i].icon : Icons.miscellaneous_services_outlined;
        mapped.add(
          ServiceModel(
            identifier: (item['slug'] ?? item['id'])?.toString(),
            serviceType: (item['service_type'] ?? '').toString(),
            title: title,
            subtitle: excerpt,
            icon: icon,
            headerImage: (item['feature_image'] ?? item['image'] ?? item['featured_image'])
                ?.toString(),
            description: excerpt.isNotEmpty
                ? excerpt
                : (i < appServices.length ? appServices[i].description : ''),
            helpPoints: i < appServices.length ? appServices[i].helpPoints : const [],
          ),
        );
      }
      return mapped;
    } catch (_) {
      return const <ServiceModel>[];
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesTitleSearch(ServiceModel service, String query) {
    if (query.trim().isEmpty) return true;
    return service.title.toLowerCase().contains(query.trim().toLowerCase());
  }

  void _openServiceDetail(ServiceModel service) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ServiceDetailsView(service: service)),
    );
  }

  Future<void> _handleServiceSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      setState(() => _titleSearchQuery = '');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _titleSearchQuery = query);

    final pool = _latestServices.where((s) => _matchesFilter(s, _selectedServiceType)).toList();
    final matches = pool.where((s) => _matchesTitleSearch(s, query)).toList();

    if (matches.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No service found matching "$query"')),
      );
      scrollToAllServicesSection();
      return;
    }

    if (matches.length == 1) {
      _openServiceDetail(matches.first);
      return;
    }

    final selected = await showModalBottomSheet<ServiceModel>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  '${matches.length} services found',
                  style: AppFonts.sectionHeading.copyWith(fontSize: 15),
                ),
              ),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: matches.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final service = matches[index];
                    return ListTile(
                      leading: Icon(service.icon, color: AppColors.primaryGreen),
                      title: Text(
                        service.title,
                        style: AppFonts.sectionHeading.copyWith(fontSize: 14),
                      ),
                      subtitle: service.subtitle.isNotEmpty
                          ? Text(
                              service.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppFonts.detailLabel.copyWith(fontSize: 11),
                            )
                          : null,
                      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                      onTap: () => Navigator.pop(context, service),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selected != null && mounted) {
      _openServiceDetail(selected);
    } else {
      scrollToAllServicesSection();
    }
  }

  void _openScholarshipService() {
    if (_latestServices.isEmpty) return;
    final scholarshipServices = _latestServices.where((service) => _matchesFilter(service, 'Scholarship')).toList();
    final match = scholarshipServices.isNotEmpty ? scholarshipServices.first : _latestServices.first;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ServiceDetailsView(service: match)),
    );
  }

  String _serviceSearchText(ServiceModel service) {
    return [
      service.title,
      service.subtitle,
      service.serviceType ?? '',
      service.identifier ?? '',
    ].join(' ').toLowerCase();
  }

  bool _matchesFilter(ServiceModel service, String filter) {
    if (filter == _allServicesFilter) return true;

    final text = _serviceSearchText(service);
    switch (filter) {
      case 'Counseling':
        return text.contains('counsel') ||
            text.contains('career') ||
            text.contains('carrer') ||
            text.contains('guidance') ||
            text.contains('mentor') ||
            text.contains('behavio');
      case 'Scholarship':
        return text.contains('scholar') || text.contains('fellow');
      case 'Job Placement':
        return text.contains('job') ||
            text.contains('placement') ||
            text.contains('intern') ||
            text.contains('employment');
      case 'Business':
        return text.contains('business') ||
            text.contains('entrepreneur') ||
            text.contains('startup') ||
            text.contains('start-up');
      default:
        return true;
    }
  }

  void scrollToAllServicesSection() {
    final context = _availableServicesKey.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    } else {
      _scrollController.animateTo(
        500,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const CustomGradientAppBar(title: 'SERVICES'),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(AppSizes.p16),
        child: Column(
          children: [
            ServicesHeroSection(
              onBookSessionTap: scrollToAllServicesSection,
              onScholarshipsTap: _openScholarshipService,
              serviceTypeChips: _serviceFilters,
              selectedServiceType: _selectedServiceType,
              onServiceTypeSelected: (type) => setState(() {
                _selectedServiceType = type;
                _titleSearchQuery = '';
                _searchController.clear();
              }),
              searchController: _searchController,
              onSearch: _handleServiceSearch,
            ),
            const SizedBox(height: AppSizes.p24),
            Row(
              key: _availableServicesKey,
              children: [
                const Icon(Icons.category_outlined, color: AppColors.primaryGreen, size: 20),
                const SizedBox(width: 10),
                Text('Available Services', style: AppFonts.sectionHeadingLarge.copyWith(fontSize: 16)),
              ],
            ),
            const SizedBox(height: AppSizes.p16),
            StreamBuilder<List<ServiceModel>>(
              stream: _servicesStream,
              initialData: const <ServiceModel>[],
              builder: (context, snapshot) {
                final services = snapshot.data ?? const <ServiceModel>[];
                if (services.isEmpty) return const SizedBox.shrink();
                final filteredServices = services
                    .where((service) => _matchesFilter(service, _selectedServiceType))
                    .where((service) => _matchesTitleSearch(service, _titleSearchQuery))
                    .toList();
                if (filteredServices.isEmpty) {
                  if (_titleSearchQuery.isNotEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'No services match "$_titleSearchQuery"',
                        style: AppFonts.detailLabel.copyWith(color: AppColors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: filteredServices.length,
                  itemBuilder: (context, index) {
                    return ServiceGridItem(service: filteredServices[index]);
                  },
                );
              },
            ),
            const SizedBox(height: AppSizes.p32),
          ],
        ),
      ),
    );
  }
}
