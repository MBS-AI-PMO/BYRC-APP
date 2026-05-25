import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_fonts.dart';
import '../utils/scholarship_filters.dart';

/// Multi-select filter field with search (website ScholarshipFilterMultiSelect).
class ScholarshipFilterField extends StatelessWidget {
  final String label;
  final List<dynamic> options;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;
  final bool compact;

  const ScholarshipFilterField({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.compact = false,
  });

  String _displayLabel() {
    if (selected.isEmpty) return 'Select $label';
    if (selected.length <= 2) return selected.join(', ');
    return '${selected.length} selected';
  }

  void _openSheet(BuildContext context) {
    final searchController = TextEditingController();
    var localSelected = List<String>.from(selected);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final query = searchController.text.trim().toLowerCase();
            final filtered = options.where((item) {
              final optionLabel = ScholarshipFilters.optionLabel(item).toLowerCase();
              return query.isEmpty || optionLabel.contains(query);
            }).toList();

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Text(
                        label,
                        style: AppFonts.sectionHeading,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        controller: searchController,
                        decoration: InputDecoration(
                          hintText: 'Search $label...',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          isDense: true,
                        ),
                        onChanged: (_) => setModalState(() {}),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.4,
                      ),
                      child: filtered.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(24),
                              child: Text('No matches'),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final item = filtered[index];
                                final value = ScholarshipFilters.optionValue(item);
                                final isSelected = localSelected.any(
                                  (v) => v.toLowerCase() == value.toLowerCase(),
                                );
                                return ListTile(
                                  title: Text(ScholarshipFilters.optionLabel(item)),
                                  trailing: isSelected
                                      ? const Icon(Icons.check_circle,
                                          color: AppColors.primaryGreen)
                                      : null,
                                  onTap: () {
                                    setModalState(() {
                                      if (isSelected) {
                                        localSelected.removeWhere(
                                          (v) => v.toLowerCase() == value.toLowerCase(),
                                        );
                                      } else {
                                        localSelected.add(value);
                                      }
                                    });
                                  },
                                );
                              },
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            onChanged(localSelected);
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryGreen,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Done'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final field = InkWell(
      onTap: () => _openSheet(context),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 16,
          vertical: compact ? 10 : 12,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                compact && selected.isEmpty ? label : _displayLabel(),
                style: AppFonts.welcomeLabel.copyWith(
                  fontSize: compact ? 12 : 13,
                  fontWeight: compact ? FontWeight.w600 : FontWeight.normal,
                ),
                maxLines: compact ? 1 : 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down,
              color: Colors.grey,
              size: compact ? 18 : 24,
            ),
          ],
        ),
      ),
    );

    if (compact) {
      return field;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppFonts.detailLabel.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        field,
        if (selected.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: selected.map((val) {
              return Chip(
                label: Text(val, style: const TextStyle(fontSize: 11)),
                deleteIcon: const Icon(Icons.close, size: 16),
                onDeleted: () {
                  onChanged(
                    selected.where((v) => v != val).toList(),
                  );
                },
                backgroundColor: const Color(0xFFEDE9FE),
                labelStyle: const TextStyle(color: Color(0xFF4B3BC8)),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}
