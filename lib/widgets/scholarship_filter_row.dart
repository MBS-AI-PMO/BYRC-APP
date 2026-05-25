import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_fonts.dart';
import '../utils/app_sizes.dart';
import '../utils/scholarship_filters.dart';
import 'scholarship_filter_field.dart';

/// Filters in one row; action buttons on a second row (always visible on mobile).
class ScholarshipFilterRow extends StatelessWidget {
  final List<Map<String, dynamic>> filterDefinitions;
  final Map<String, List<String>> selectedFilterValues;
  final void Function(String key, List<String> values) onFilterChanged;
  final VoidCallback? onSearch;
  final VoidCallback? onViewAll;
  final VoidCallback? onApply;
  final VoidCallback? onClear;
  final bool showSearch;
  final bool showViewAll;
  final bool showApplyClear;

  const ScholarshipFilterRow({
    super.key,
    required this.filterDefinitions,
    required this.selectedFilterValues,
    required this.onFilterChanged,
    this.onSearch,
    this.onViewAll,
    this.onApply,
    this.onClear,
    this.showSearch = true,
    this.showViewAll = false,
    this.showApplyClear = false,
  });

  @override
  Widget build(BuildContext context) {
    final filters =
        ScholarshipFilters.effectiveFilterDefinitions(filterDefinitions);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.filter_list, color: AppColors.primaryGreen, size: 20),
            const SizedBox(width: 8),
            Text(
              'Filter',
              style: AppFonts.sectionHeading.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.p12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: filters.map((filter) {
              final key = ScholarshipFilters.filterKeyForDefinition(filter);
              final options =
                  ScholarshipFilters.filterOptionsFromDefinition(filter);
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: SizedBox(
                  width: 155,
                  child: ScholarshipFilterField(
                    compact: true,
                    label: filter['name']?.toString() ?? key,
                    options: options,
                    selected: selectedFilterValues[key] ?? [],
                    onChanged: (values) => onFilterChanged(key, values),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        if (showSearch || showViewAll || showApplyClear) ...[
          const SizedBox(height: AppSizes.p12),
          Row(
            children: [
              if (showSearch && onSearch != null)
                Expanded(
                  child: ElevatedButton(
                    onPressed: onSearch,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('SEARCH'),
                  ),
                ),
              if (showSearch && onSearch != null && (showViewAll || showApplyClear))
                const SizedBox(width: 10),
              if (showViewAll && onViewAll != null)
                Expanded(
                  child: OutlinedButton(
                    onPressed: onViewAll,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryGreen,
                      side: const BorderSide(color: AppColors.primaryGreen),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('VIEW ALL'),
                  ),
                ),
              if (showApplyClear) ...[
                if (onClear != null)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onClear,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.cardBorder),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Clear'),
                    ),
                  ),
                if (onClear != null && onApply != null) const SizedBox(width: 10),
                if (onApply != null)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onApply,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Apply'),
                    ),
                  ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
