import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/services/profile_api_service.dart';
import '../../../providers/profile_provider.dart';
import '../../../widgets/custom_dropdown_field.dart';
import '../../../widgets/custom_input_field.dart';
import '../../../utils/app_buttons.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_fonts.dart';

class EducationInformationSection extends StatefulWidget {
  final int educationProgress;

  const EducationInformationSection({
    super.key,
    this.educationProgress = 0,
  });

  @override
  State<EducationInformationSection> createState() => _EducationInformationSectionState();
}

class _EducationInformationSectionState extends State<EducationInformationSection> {
  final ProfileApiService _profileApiService = ProfileApiService();

  late final TextEditingController _fieldController;
  late final TextEditingController _instituteController;
  late final TextEditingController _countryController;
  late final TextEditingController _cityController;
  late final TextEditingController _yearController;
  late final TextEditingController _gpaController;

  String? _selectedEducationLevel;
  bool _isSaving = false;
  bool _hydratedFromServer = false;
  ProfileProvider? _profileProvider;

  static const List<String> _educationLevels = [
    'Matric',
    'Intermediate',
    'Bachelor',
    'Master',
    'MPhil',
    'PhD',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _fieldController = TextEditingController();
    _instituteController = TextEditingController();
    _countryController = TextEditingController();
    _cityController = TextEditingController();
    _yearController = TextEditingController();
    _gpaController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) => _attachProfileProvider());
  }

  void _attachProfileProvider() {
    if (!mounted) return;
    final provider = context.read<ProfileProvider>();
    _profileProvider = provider;
    provider.addListener(_onProfileProviderChanged);

    if (provider.loaded && provider.profile != null && !_hydratedFromServer) {
      _hydrateFromMaps(provider.youthProfile);
      _hydratedFromServer = true;
      if (mounted) setState(() {});
    }
  }

  void _onProfileProviderChanged() {
    if (!mounted || _isSaving || _hydratedFromServer) return;
    final provider = _profileProvider;
    if (provider == null || !provider.loaded || provider.profile == null) return;

    _hydrateFromMaps(provider.youthProfile);
    _hydratedFromServer = true;
    setState(() {});
  }

  @override
  void dispose() {
    _profileProvider?.removeListener(_onProfileProviderChanged);
    _fieldController.dispose();
    _instituteController.dispose();
    _countryController.dispose();
    _cityController.dispose();
    _yearController.dispose();
    _gpaController.dispose();
    super.dispose();
  }

  void _hydrateFromMaps(Map<String, dynamic> youth) {
    final rawLevel = _value(youth['education_level']?.toString());
    _selectedEducationLevel = rawLevel.isEmpty ? null : rawLevel;
    _fieldController.text = _value(
      youth['field_of_study']?.toString() ??
          youth['education_field']?.toString() ??
          youth['field_study']?.toString(),
    );
    _instituteController.text = _value(
      youth['institute_name']?.toString() ??
          youth['education_institute']?.toString() ??
          youth['university_name']?.toString(),
    );
    _countryController.text = _value(
      youth['country']?.toString() ?? youth['education_country']?.toString(),
    );
    _cityController.text = _value(
      youth['city']?.toString() ?? youth['education_city']?.toString(),
    );
    _yearController.text = _value(
      youth['year_of_completion']?.toString() ?? youth['education_year']?.toString(),
    );
    _gpaController.text = _value(
      youth['gpa_percentage']?.toString() ??
          youth['education_gpa']?.toString() ??
          youth['percentage']?.toString(),
    );
  }

  String _value(String? value) {
    if (value == null || value.trim().isEmpty) return '';
    return value.trim();
  }

  Future<void> _saveEducation() async {
    setState(() => _isSaving = true);
    try {
      final currentProfile = await _profileApiService.getStudentProfile();
      final currentUser = (currentProfile['user'] as Map?)?.cast<String, dynamic>() ?? const {};
      final payload = <String, dynamic>{
        'name': (currentUser['name'] ?? '').toString(),
        'contact': (currentUser['contact'] ?? '').toString(),
        'education_level': _selectedEducationLevel ?? '',
        'education_field': _fieldController.text.trim(),
        'education_institute': _instituteController.text.trim(),
        'education_country': _countryController.text.trim(),
        'education_city': _cityController.text.trim(),
        'education_year': _yearController.text.trim(),
        'education_gpa': _gpaController.text.trim(),
      };
      final response = await _profileApiService.updateStudentProfile(payload);
      final provider = context.read<ProfileProvider>();
      provider.applyProfileUpdate(response);
      await provider.refreshCompletion();
      await provider.refreshProfile();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Education information updated successfully.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update failed: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header & Progress
        Text(
          'EDUCATION INFORMATION',
          style: AppFonts.sectionHeading.copyWith(fontSize: 12, letterSpacing: 0.5),
        ),
        const SizedBox(height: 4),
        Text(
          'Education Progress',
          style: AppFonts.detailLabel.copyWith(fontSize: 10),
        ),
        const SizedBox(height: 8),
        Text(
          '${widget.educationProgress}%',
          style: AppFonts.sectionHeading.copyWith(color: AppColors.primaryGreen, fontSize: 13),
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: (widget.educationProgress.clamp(0, 100) / 100).toDouble(),
          backgroundColor: AppColors.cardBorder,
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryGreen),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
        const SizedBox(height: 24),
        
        // Form Fields
        CustomDropdownField(
          label: 'Education Level',
          hintText: 'Select Education Level',
          items: _educationLevels,
          value: _selectedEducationLevel != null && _educationLevels.contains(_selectedEducationLevel)
              ? _selectedEducationLevel
              : null,
          onChanged: (value) => setState(() => _selectedEducationLevel = value),
          isRequired: true,
        ),
        const SizedBox(height: 16),
        CustomInputField(
          label: 'Field of Study',
          hintText: 'Enter field of study',
          controller: _fieldController,
          isRequired: true,
        ),
        const SizedBox(height: 16),
        CustomInputField(
          label: 'Institute / University Name',
          hintText: 'Enter institute / university',
          controller: _instituteController,
          isRequired: true,
        ),
        const SizedBox(height: 16),
        CustomInputField(
          label: 'Country',
          hintText: 'Select Country',
          controller: _countryController,
          isRequired: true,
        ),
        const SizedBox(height: 16),
        CustomInputField(
          label: 'City',
          hintText: 'Enter city',
          controller: _cityController,
          isRequired: true,
        ),
        const SizedBox(height: 16),
        CustomInputField(
          label: 'Year of Completion',
          hintText: 'Enter completion year',
          controller: _yearController,
          isRequired: true,
        ),
        const SizedBox(height: 16),
        CustomInputField(
          label: 'GPA / Percentage',
          hintText: 'Enter GPA / Percentage',
          controller: _gpaController,
          isRequired: true,
        ),
        const SizedBox(height: 24),
        
        // Save Button
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _saveEducation,
            style: AppButtons.compactGreen,
            child: Text(
              _isSaving ? 'Saving...' : 'Save Education Information',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Cancel Button
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: _isSaving
                ? null
                : () {
                    _hydrateFromMaps(context.read<ProfileProvider>().youthProfile);
                    setState(() {});
                  },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.cardBorder),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(
              'Cancel',
              style: AppFonts.metricValue.copyWith(fontSize: 13, color: AppColors.textPrimary),
            ),
          ),
        ),
      ],
    );
  }
}
