/// Scholarship filter + URL helpers (aligned with website `scholarshipHelpers.js`).
class ScholarshipFilters {
  ScholarshipFilters._();

  static List<String> toFilterValueArray(dynamic value) {
    if (value is List) {
      return value
          .where((v) => v != null && v.toString().trim().isNotEmpty)
          .map((v) => v.toString().trim())
          .toList();
    }
    if (value != null && value.toString().trim().isNotEmpty) {
      return [value.toString().trim()];
    }
    return [];
  }

  static String cardToSlug(Map<String, dynamic> card) {
    final slug = card['slug']?.toString().trim();
    if (slug != null && slug.isNotEmpty) return slug;
    final title = card['title']?.toString() ?? '';
    return title
        .replaceAll(RegExp(r'[:.]'), '')
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '-');
  }

  static String getTitleAvatarInitial(String? title) {
    if (title == null || title.trim().isEmpty) return '?';
    final firstWord = title.trim().split(RegExp(r'\s+')).first;
    return firstWord.isNotEmpty ? firstWord[0].toUpperCase() : '?';
  }

  static String stripHtml(String? html) {
    if (html == null || html.trim().isEmpty) return '';
    var text = html
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</div>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</li>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '• ')
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");

    // Collapse spaces on each line but keep paragraph breaks.
    text = text
        .split('\n')
        .map((line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
        .where((line) => line.isNotEmpty)
        .join('\n');

    return text.trim();
  }

  static String getCardDescription(Map<String, dynamic> card) {
    return stripHtml(
      card['description']?.toString() ??
          card['content']?.toString() ??
          card['excerpt']?.toString(),
    );
  }

  static List<Map<String, dynamic>> parseFilterCards(dynamic raw) {
    if (raw is! List) return [];
    final cards = <Map<String, dynamic>>[];
    for (final item in raw) {
      if (item is Map) {
        final map = item.cast<String, dynamic>();
        final title = map['title']?.toString().trim() ?? '';
        if (title.isNotEmpty) cards.add(map);
      } else if (item is String && item.trim().isNotEmpty) {
        cards.add({'title': item.trim()});
      }
    }
    return cards;
  }

  static List<Map<String, dynamic>> resolveServiceFilters(
    Map<String, dynamic>? service,
    List<Map<String, dynamic>> availableFilters,
  ) {
    final selected = service?['filter_selected_filters'];
    if (selected is! List || selected.isEmpty) return [];

    final resolved = <Map<String, dynamic>>[];
    for (final item in selected) {
      if (item is Map) {
        final map = item.cast<String, dynamic>();
        final hasMeta = map['name'] != null ||
            map['data'] != null ||
            map['options'] != null ||
            map['values'] != null;
        if (hasMeta) {
          resolved.add(map);
          continue;
        }
      }

      final id = item is Map ? item['id'] : item;
      final parsedId = id is int ? id : int.tryParse(id.toString());
      if (parsedId == null) continue;
      for (final filter in availableFilters) {
        if (filter['id'] == parsedId ||
            filter['id'].toString() == parsedId.toString()) {
          resolved.add(filter);
          break;
        }
      }
    }
    return resolved;
  }

  static List<Map<String, dynamic>> getDefaultFilterDefinitions() {
    return [
      {
        'id': 'country',
        'name': 'Country',
        'data': ['Pakistan', 'International'],
      },
      {
        'id': 'discipline',
        'name': 'Discipline',
        'data': ['Engineering', 'Medical', 'Business'],
      },
      {
        'id': 'program',
        'name': 'Program',
        'data': ['Bachelors', 'Masters', 'PhD'],
      },
    ];
  }

  static List<dynamic> filterOptionsFromDefinition(Map<String, dynamic> filter) {
    for (final key in ['data', 'options', 'values', 'filter_options', 'items']) {
      final raw = filter[key];
      if (raw is List && raw.isNotEmpty) return raw;
    }
    return [];
  }

  static List<Map<String, dynamic>> effectiveFilterDefinitions(
    List<Map<String, dynamic>> definitions,
  ) {
    if (definitions.isNotEmpty) return definitions;
    return getDefaultFilterDefinitions();
  }

  static String optionLabel(dynamic item) {
    if (item is Map) {
      return (item['label'] ?? item['value'] ?? '').toString();
    }
    return item.toString();
  }

  static String optionValue(dynamic item) {
    if (item is Map) {
      return (item['value'] ?? item['label'] ?? '').toString();
    }
    return item.toString();
  }

  static List<Map<String, dynamic>> filterScholarshipCards(
    List<Map<String, dynamic>> cards,
    Map<String, List<String>> selectedFilterValues,
    List<Map<String, dynamic>> selectedFilters,
  ) {
    final active = selectedFilterValues.entries
        .where((e) => toFilterValueArray(e.value).isNotEmpty)
        .toList();
    if (active.isEmpty) return cards;

    return cards.where((card) {
      final filterValues = card['filterValues'];
      if (filterValues is! Map) return false;

      return active.every((entry) {
        var filterName = entry.key;
        final filterId = int.tryParse(entry.key);
        if (filterId != null) {
          for (final f in selectedFilters) {
            if (f['id'] == filterId || f['id'].toString() == entry.key) {
              filterName = f['name']?.toString() ?? entry.key;
              break;
            }
          }
        }

        final cardValues = toFilterValueArray(filterValues[filterName]);
        if (cardValues.isEmpty) return false;

        final userValues = toFilterValueArray(entry.value);
        return userValues.any(
          (userVal) => cardValues.any(
            (cardVal) =>
                cardVal.trim().toLowerCase() == userVal.trim().toLowerCase(),
          ),
        );
      });
    }).toList();
  }

  static String filterKeyForDefinition(Map<String, dynamic> filter) {
    final id = filter['id'];
    if (id == 'country' || id == 'discipline' || id == 'program') {
      return id.toString();
    }
    return id.toString();
  }

  static String filterLabelForKey(
    String key,
    List<Map<String, dynamic>> filterDefinitions,
  ) {
    for (final f in filterDefinitions) {
      if (filterKeyForDefinition(f) == key) {
        return f['name']?.toString() ?? key;
      }
    }
    if (key == 'country') return 'Country';
    if (key == 'discipline') return 'Discipline';
    if (key == 'program') return 'Program';
    return key;
  }
}
