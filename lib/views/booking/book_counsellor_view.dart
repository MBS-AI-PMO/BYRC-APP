import 'package:flutter/material.dart';
import '../../data/services/content_api_service.dart';
import '../../utils/media_url_resolver.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_fonts.dart';
import '../../models/counsellor_model.dart';
import '../../widgets/base_scaffold.dart';
import 'book_session_view.dart';

class BookCounsellorView extends StatefulWidget {
  final String? serviceIdentifier;
  final String? serviceTitle;
  final String? serviceType;

  const BookCounsellorView({
    super.key,
    this.serviceIdentifier,
    this.serviceTitle,
    this.serviceType,
  });

  @override
  State<BookCounsellorView> createState() => _BookCounsellorViewState();
}

class _BookCounsellorViewState extends State<BookCounsellorView> {
  final ContentApiService _contentApiService = ContentApiService();
  final TextEditingController _searchController = TextEditingController();

  Stream<List<CounsellorModel>> _counsellorsStream = const Stream.empty();
  String _selectedExpertise = 'All Expertise';

  @override
  void initState() {
    super.initState();
    _counsellorsStream = _counsellorsDataStream().asBroadcastStream();
    _searchController.addListener(_onFilterChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onFilterChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onFilterChanged() {
    if (!mounted) return;
    setState(() {});
  }

  String get _serviceHint {
    final serviceTitle = widget.serviceTitle?.trim() ?? '';
    if (serviceTitle.isNotEmpty) return serviceTitle;
    final serviceType = widget.serviceType?.trim() ?? '';
    if (serviceType.isNotEmpty) return serviceType;
    return 'selected service';
  }

  String _normalize(String value) => value.trim().toLowerCase();

  String _normalizeRoleKey(String value) {
    return value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');
  }

  String _asNetworkImage(String? raw) => MediaUrlResolver.getServeImageUrl(raw);

  List<String> _extractExpertise(dynamic raw) {
    if (raw is List) {
      return raw
          .map((item) {
            if (item is String) return item.trim();
            if (item is Map) {
              final map = item.cast<String, dynamic>();
              return (map['name'] ?? map['title'] ?? map['label'] ?? '').toString().trim();
            }
            return '';
          })
          .where((item) => item.isNotEmpty)
          .toList();
    }
    if (raw is String && raw.trim().isNotEmpty) {
      return raw
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    return const [];
  }

  List<String> _extractStringList(dynamic raw) {
    if (raw is List) {
      return raw.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
    }
    if (raw is String && raw.trim().isNotEmpty) {
      return raw
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    return const [];
  }

  CounsellorModel? _toCounsellor(dynamic item) {
    if (item is! Map) return null;
    final map = item.cast<String, dynamic>();
    final name = (map['name'] ?? map['full_name'] ?? map['username'] ?? '').toString().trim();
    if (name.isEmpty) return null;
    final title = (map['title'] ?? map['designation'] ?? map['position'] ?? 'Counsellor').toString().trim();
    final ratingRaw = map['rating'] ?? map['avg_rating'] ?? 4.8;
    final reviewsRaw = map['reviews'] ?? map['total_reviews'] ?? map['reviews_count'] ?? 0;
    final rating = ratingRaw is num ? ratingRaw.toDouble() : double.tryParse(ratingRaw.toString()) ?? 4.8;
    final reviews = reviewsRaw is num ? reviewsRaw.toInt() : int.tryParse(reviewsRaw.toString()) ?? 0;
    final imageUrl = _asNetworkImage(
      (map['image'] ?? map['image_url'] ?? map['profile_image'] ?? map['photo'] ?? '').toString(),
    );
    final expertise = <String>{
      ..._extractExpertise(map['expertise'] ?? map['service_types'] ?? map['services']),
      ..._extractStringList(map['offered_services']),
      ..._extractStringList(map['roles']),
    }.toList();
    final offeredServices = _extractStringList(map['offered_services']);
    final availabilitySlotsRaw = map['availability_slots'];
    final availabilitySlots = availabilitySlotsRaw is List
        ? availabilitySlotsRaw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
        : const <Map<String, dynamic>>[];
    return CounsellorModel(
      id: map['id']?.toString(),
      name: name,
      title: title.isEmpty ? 'Counsellor' : title,
      rating: rating,
      reviews: reviews,
      imageUrl: imageUrl.isEmpty ? 'https://via.placeholder.com/200x200.png?text=Counsellor' : imageUrl,
      expertise: expertise.isEmpty ? const ['General Guidance'] : expertise,
      offeredServices: offeredServices,
      availabilitySlots: availabilitySlots,
    );
  }

  Set<String> _expandRoleAliases(String value) {
    final text = _normalize(value);
    final keys = <String>{_normalizeRoleKey(value)};

    if (text.contains('career') || text.contains('carrer') || text.contains('counsel')) {
      keys.addAll({'careercounse', 'careercounsellor', 'counselor', 'counsellor', 'career'});
    }
    if (text.contains('behavio')) {
      keys.addAll({'behavorialcounsellor', 'behavioralcounsellor', 'behavorial', 'behavioral'});
    }
    if (text.contains('scholar') || text.contains('fellow')) {
      keys.addAll({'scholarship', 'fellowship', 'scholar'});
    }
    if (text.contains('job') || text.contains('placement') || text.contains('work')) {
      keys.addAll({'jobplacementguider', 'jobplacement', 'job', 'work'});
    }
    if (text.contains('business') || text.contains('startup') || text.contains('start-up')) {
      keys.addAll({'businesstrainer', 'businessstartups', 'businessstartup', 'business', 'startup'});
    }

    return keys.where((e) => e.isNotEmpty).toSet();
  }

  Set<String> _selectedRoleKeys() {
    final serviceType = widget.serviceType?.trim() ?? '';
    if (serviceType.isNotEmpty) {
      return _expandRoleAliases(serviceType);
    }
    final fallback = [widget.serviceTitle ?? '', widget.serviceIdentifier ?? ''].join(' ');
    return _expandRoleAliases(fallback);
  }

  Set<String> _counsellorRoleKeys(CounsellorModel counsellor) {
    final keys = <String>{};
    for (final value in counsellor.expertise) {
      keys.addAll(_expandRoleAliases(value));
    }
    return keys;
  }

  bool _matchesService(CounsellorModel counsellor) {
    final selectedRoleKeys = _selectedRoleKeys();
    if (selectedRoleKeys.isEmpty) return true;
    final counsellorRoleKeys = _counsellorRoleKeys(counsellor);
    if (counsellorRoleKeys.isEmpty) return false;
    return counsellorRoleKeys.any(selectedRoleKeys.contains);
  }

  Stream<List<CounsellorModel>> _counsellorsDataStream() async* {
    final initial = await _loadCounsellors();
    yield initial;

    while (mounted) {
      await Future.delayed(const Duration(seconds: 8));
      if (!mounted) break;
      yield await _loadCounsellors();
    }
  }

  Future<List<CounsellorModel>> _loadCounsellors() async {
    try {
      final response = await _contentApiService.getCounselors();
      final data = response['data'];
      final raw = response['counselors'] ??
          (data is Map<String, dynamic> ? data['counselors'] : null) ??
          (data is Map<String, dynamic> ? data['data'] : null) ??
          (data is List ? data : null);

      final parsed =
          raw is List ? raw.map(_toCounsellor).whereType<CounsellorModel>().toList() : <CounsellorModel>[];
      return parsed.isNotEmpty ? parsed : sampleCounsellors;
    } catch (_) {
      return sampleCounsellors;
    }
  }

  List<CounsellorModel> _filteredCounsellors(List<CounsellorModel> source) {
    final search = _normalize(_searchController.text);
    final expertiseOptions = _expertiseChipsFrom(source);
    final effectiveSelected =
        expertiseOptions.contains(_selectedExpertise) ? _selectedExpertise : 'All Expertise';
    var list = source.where(_matchesService).toList();

    if (effectiveSelected != 'All Expertise') {
      final selected = _normalize(effectiveSelected);
      list = list
          .where((c) => c.expertise.any((exp) => _normalize(exp).contains(selected)))
          .toList();
    }

    if (search.isNotEmpty) {
      list = list.where((c) {
        final haystack = _normalize([c.name, c.title, ...c.expertise].join(' '));
        return haystack.contains(search);
      }).toList();
    }

    return list;
  }

  List<String> _expertiseChipsFrom(List<CounsellorModel> source) {
    final set = <String>{'All Expertise'};
    for (final counsellor in source.where(_matchesService)) {
      set.addAll(counsellor.expertise.where((e) => e.trim().isNotEmpty));
    }
    return set.toList();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      currentIndex: 1, // Services Index
      backgroundColor: AppColors.backgroundGrey, // Light grey background like screenshot
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Book a Counsellor',
          style: AppFonts.appBarTitle,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_outlined, color: AppColors.textPrimary),
            onPressed: () {},
          ),
          const SizedBox(width: AppSizes.p8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.p16, AppSizes.p16, AppSizes.p16, 0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.primaryGreen.withOpacity(0.2)),
              ),
              child: Text(
                'Showing counsellors for: $_serviceHint',
                style: AppFonts.welcomeLabel.copyWith(
                  color: AppColors.primaryGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(AppSizes.p16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search expertise for $_serviceHint',
                  hintStyle: AppFonts.welcomeLabel.copyWith(color: AppColors.textMuted, fontSize: 13),
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ),

          // Filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
            child: StreamBuilder<List<CounsellorModel>>(
              stream: _counsellorsStream,
              initialData: const <CounsellorModel>[],
              builder: (context, snapshot) {
                final counsellors = snapshot.data ?? const <CounsellorModel>[];
                final chips = _expertiseChipsFrom(counsellors);
                final selectedChip = chips.contains(_selectedExpertise) ? _selectedExpertise : 'All Expertise';
                return Row(
                  children: chips
                      .map((chip) => _buildFilterChip(chip, chip == selectedChip, onTap: () {
                            setState(() => _selectedExpertise = chip);
                          }))
                      .toList(),
                );
              },
            ),
          ),

          const SizedBox(height: AppSizes.p16),

          // Counsellor List
          Expanded(
            child: StreamBuilder<List<CounsellorModel>>(
              stream: _counsellorsStream,
              initialData: const <CounsellorModel>[],
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.primaryGreen));
                }
                final counsellors = snapshot.data ?? const <CounsellorModel>[];
                final visibleCounsellors = _filteredCounsellors(counsellors);
                if (visibleCounsellors.isEmpty) {
                  return Center(
                    child: Text(
                      'No counsellor found for this service yet.',
                      style: AppFonts.welcomeLabel.copyWith(color: AppColors.textSecondary),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
                  itemCount: visibleCounsellors.length,
                  itemBuilder: (context, index) {
                    return _CounsellorCard(
                      counsellor: visibleCounsellors[index],
                      serviceTitle: widget.serviceTitle,
                      serviceType: widget.serviceType,
                      selectedSubService:
                          _selectedExpertise == 'All Expertise' ? null : _selectedExpertise,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE3F2FD) : Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: isSelected ? Colors.transparent : AppColors.cardBorder,
          ),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: AppFonts.welcomeLabel.copyWith(
                color: isSelected ? AppColors.primaryBlue : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CounsellorCard extends StatelessWidget {
  final CounsellorModel counsellor;
  final String? serviceTitle;
  final String? serviceType;
  final String? selectedSubService;

  const _CounsellorCard({
    required this.counsellor,
    this.serviceTitle,
    this.serviceType,
    this.selectedSubService,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Image
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  counsellor.imageUrl,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 80,
                    height: 80,
                    color: AppColors.cardBorder,
                    child: const Icon(Icons.person, color: AppColors.textSecondary, size: 40),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          counsellor.name,
                          style: AppFonts.counsellorName,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star, color: Colors.orange, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                counsellor.rating.toString(),
                                style: AppFonts.badgeText.copyWith(color: Colors.orange),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      counsellor.title,
                      style: AppFonts.expertiseTag,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${counsellor.reviews} reviews',
                      style: AppFonts.detailLabel,
                    ),
                    const SizedBox(height: 12),
                    
                    // Expertise Chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: counsellor.expertise.map((exp) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.cardBorder,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          exp,
                          style: AppFonts.expertiseTag,
                        ),
                      )).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppSizes.p20),
          
          // Book Now Button
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BookSessionView(
                    counsellor: counsellor,
                    serviceTitle: serviceTitle,
                    serviceType: serviceType,
                    initialSubService: selectedSubService,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF014D27), // BYRC Dark Green
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: Text(
              'Book Now',
              style: AppFonts.metricValue.copyWith(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
