import 'package:flutter/material.dart';
import '../../data/services/content_api_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import '../../utils/app_sizes.dart';
import '../../utils/scholarship_filters.dart';
import '../../widgets/base_scaffold.dart';
import '../../widgets/scholarship_filter_row.dart';
import 'widgets/scholarship_list_item.dart';

/// Full scholarship list for a service (website ServiceScholarshipsPage).
class ServiceScholarshipsView extends StatefulWidget {
  final String serviceSlug;
  final String serviceTitle;
  final String sectionTitle;
  final Map<String, List<String>> initialSelectedFilters;
  final bool initialFiltersApplied;

  const ServiceScholarshipsView({
    super.key,
    required this.serviceSlug,
    required this.serviceTitle,
    this.sectionTitle = 'Scholarships',
    this.initialSelectedFilters = const {},
    this.initialFiltersApplied = false,
  });

  @override
  State<ServiceScholarshipsView> createState() => _ServiceScholarshipsViewState();
}

class _ServiceScholarshipsViewState extends State<ServiceScholarshipsView> {
  final ContentApiService _api = ContentApiService();

  bool _loading = true;
  String _sectionTitle = 'Scholarships';
  String _serviceTitle = '';
  List<Map<String, dynamic>> _allCards = [];
  List<Map<String, dynamic>> _displayCards = [];
  List<Map<String, dynamic>> _filterDefinitions =
      ScholarshipFilters.getDefaultFilterDefinitions();
  Map<String, List<String>> _selectedFilterValues = {};
  bool _filtersApplied = false;

  @override
  void initState() {
    super.initState();
    _sectionTitle = widget.sectionTitle;
    _serviceTitle = widget.serviceTitle;
    _selectedFilterValues = Map.from(widget.initialSelectedFilters);
    _filtersApplied = widget.initialFiltersApplied;
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      Map<String, dynamic>? serviceData;
      try {
        final serviceRes = await _api.getPublicServiceDetails(widget.serviceSlug);
        if (serviceRes['data'] is Map<String, dynamic>) {
          serviceData = serviceRes['data'] as Map<String, dynamic>;
        }
      } catch (_) {
        serviceData = null;
      }

      final availableFilters = <Map<String, dynamic>>[];
      try {
        final filtersRes = await _api.getActiveFilters();
        final rawFilters = filtersRes['data'];
        if (rawFilters is List) {
          for (final item in rawFilters) {
            if (item is Map) availableFilters.add(item.cast<String, dynamic>());
          }
        }
      } catch (_) {}

      if (serviceData == null) {
        setState(() {
          _allCards = [];
          _displayCards = [];
          _filterDefinitions = ScholarshipFilters.getDefaultFilterDefinitions();
          _loading = false;
        });
        return;
      }

      _serviceTitle = (serviceData['title'] ?? widget.serviceTitle).toString();
      _sectionTitle =
          (serviceData['filter_section_title'] ?? widget.sectionTitle).toString();

      final resolved = ScholarshipFilters.resolveServiceFilters(
        serviceData,
        availableFilters,
      );
      _filterDefinitions =
          ScholarshipFilters.effectiveFilterDefinitions(resolved);

      _allCards = ScholarshipFilters.parseFilterCards(serviceData['filter_cards']);
      _applyDisplay();
    } catch (_) {
      if (mounted) {
        setState(() {
          _allCards = [];
          _displayCards = [];
          _filterDefinitions = ScholarshipFilters.getDefaultFilterDefinitions();
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyDisplay() {
    if (!_filtersApplied ||
        _selectedFilterValues.values.every((v) => v.isEmpty)) {
      _displayCards = _allCards;
      return;
    }
    _displayCards = ScholarshipFilters.filterScholarshipCards(
      _allCards,
      _selectedFilterValues,
      _filterDefinitions,
    );
  }

  void _onApplyFilters() {
    setState(() {
      _filtersApplied = true;
      _applyDisplay();
    });
  }

  void _onClearFilters() {
    setState(() {
      _selectedFilterValues = {};
      _filtersApplied = false;
      _applyDisplay();
    });
  }

  String _filterSummary() {
    if (!_filtersApplied) return '';
    final parts = <String>[];
    for (final entry in _selectedFilterValues.entries) {
      if (entry.value.isEmpty) continue;
      final label = ScholarshipFilters.filterLabelForKey(
        entry.key,
        _filterDefinitions,
      );
      parts.add('$label: ${entry.value.join(', ')}');
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final summary = _filterSummary();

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
        title: Text(
          _sectionTitle,
          style: AppFonts.appBarTitle,
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryGreen),
            )
          : RefreshIndicator(
              onRefresh: _load,
              color: AppColors.primaryGreen,
              child: ListView(
                padding: const EdgeInsets.all(AppSizes.p16),
                children: [
                  if (_serviceTitle.isNotEmpty) ...[
                    Text(
                      _serviceTitle,
                      style: AppFonts.welcomeLabel.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    _sectionTitle,
                    style: AppFonts.sectionHeadingLarge.copyWith(fontSize: 20),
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
                    showSearch: false,
                    showApplyClear: true,
                    onApply: _onApplyFilters,
                    onClear: _onClearFilters,
                  ),
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      summary,
                      style: AppFonts.welcomeLabel.copyWith(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSizes.p24),
                  if (_filtersApplied && _displayCards.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Text(
                          'No scholarships match your filters.',
                          style: AppFonts.welcomeLabel.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    )
                  else
                    ..._displayCards.map(
                      (card) => ScholarshipListItem(
                        card: card,
                        serviceTitle: _serviceTitle,
                      ),
                    ),
                  const SizedBox(height: AppSizes.p32),
                ],
              ),
            ),
    );
  }
}
