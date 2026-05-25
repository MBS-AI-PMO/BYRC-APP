import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/network/api_exception.dart';
import '../../../data/services/content_api_service.dart';
import '../../../data/services/profile_api_service.dart';
import '../../../providers/profile_provider.dart';
import '../../../widgets/custom_input_field.dart';
import '../../../widgets/custom_dropdown_field.dart';
import '../../../utils/app_buttons.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_fonts.dart';
import '../../../utils/media_url_resolver.dart';
import '../../../widgets/user_avatar.dart';

class PersonalDetailsSection extends StatefulWidget {
  final int personalProgress;

  const PersonalDetailsSection({
    super.key,
    this.personalProgress = 0,
  });

  @override
  State<PersonalDetailsSection> createState() => _PersonalDetailsSectionState();
}

class _PersonalDetailsSectionState extends State<PersonalDetailsSection> {
  final ContentApiService _contentApiService = ContentApiService();
  final ProfileApiService _profileApiService = ProfileApiService();

  late final TextEditingController _nameController;
  late final TextEditingController _cnicController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _dobController;
  late final TextEditingController _permanentAddressController;
  late final TextEditingController _temporaryAddressController;
  late final TextEditingController _nationalityController;

  List<Map<String, dynamic>> _provinces = [];
  List<Map<String, dynamic>> _districts = [];
  bool _isSaving = false;
  bool _isLoadingLocations = false;

  String? _selectedGender;
  String? _selectedProvince;
  String? _selectedDistrict;
  DateTime? _selectedDob;
  String? _selectedProfileImagePath;
  String? _selectedProfileImageName;
  bool _hydratedFromServer = false;
  ProfileProvider? _profileProvider;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _cnicController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _dobController = TextEditingController();
    _permanentAddressController = TextEditingController();
    _temporaryAddressController = TextEditingController();
    _nationalityController = TextEditingController(text: 'Pakistan');

    WidgetsBinding.instance.addPostFrameCallback((_) => _attachProfileProvider());
    _loadProvinces();
  }

  void _attachProfileProvider() {
    if (!mounted) return;
    final provider = context.read<ProfileProvider>();
    _profileProvider = provider;
    provider.addListener(_onProfileProviderChanged);

    if (provider.loaded && provider.profile != null && !_hydratedFromServer) {
      _hydrateFromMaps(provider.user, provider.youthProfile);
      _hydratedFromServer = true;
      if (mounted) setState(() {});
    }
  }

  void _onProfileProviderChanged() {
    if (!mounted || _isSaving || _hydratedFromServer) return;
    final provider = _profileProvider;
    if (provider == null || !provider.loaded || provider.profile == null) return;

    _hydrateFromMaps(provider.user, provider.youthProfile);
    _hydratedFromServer = true;
    if (_provinces.isNotEmpty && _selectedProvince != null) {
      _loadDistrictsByProvinceName(_selectedProvince!);
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _profileProvider?.removeListener(_onProfileProviderChanged);
    _nameController.dispose();

    _cnicController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    _permanentAddressController.dispose();
    _temporaryAddressController.dispose();
    _nationalityController.dispose();
    super.dispose();
  }

  void _hydrateFromMaps(Map<String, dynamic> user, Map<String, dynamic> youth) {

    _nameController.text = (user['name'] ?? '').toString();
    _cnicController.text = (user['cnic'] ?? youth['cnic'] ?? '').toString();
    _emailController.text = (user['email'] ?? '').toString();
    _phoneController.text = (user['contact'] ?? '').toString();
    _permanentAddressController.text = (youth['permanent_address'] ?? '').toString();
    _temporaryAddressController.text = (youth['temporary_address'] ?? '').toString();
    _nationalityController.text = 'Pakistan';

    final gender = youth['gender']?.toString().toLowerCase();
    if (['male', 'female', 'other'].contains(gender)) {
      _selectedGender = gender;
    }

    _selectedProvince = _emptyToNull(youth['province']?.toString());
    _selectedDistrict = _emptyToNull(youth['district']?.toString());

    final rawDob = youth['dob']?.toString();
    if (rawDob != null && rawDob.isNotEmpty) {
      final parsed = DateTime.tryParse(rawDob);
      if (parsed != null) {
        _selectedDob = parsed;
        _dobController.text = _displayDate(parsed);
      } else {
        _dobController.text = rawDob;
      }
    } else {
      _selectedDob = null;
      _dobController.clear();
    }
  }

  void _mergeAfterSave(Map<String, dynamic> user, Map<String, dynamic> youth) {
    if ((user['name'] ?? '').toString().trim().isNotEmpty) {
      _nameController.text = user['name'].toString();
    }
    final cnic = (user['cnic'] ?? youth['cnic'] ?? '').toString();
    if (cnic.trim().isNotEmpty) {
      _cnicController.text = cnic;
    }
    if ((user['contact'] ?? '').toString().trim().isNotEmpty) {
      _phoneController.text = user['contact'].toString();
    }

    final gender = youth['gender']?.toString().toLowerCase();
    if (['male', 'female', 'other'].contains(gender)) {
      _selectedGender = gender;
    }

    final rawDob = youth['dob']?.toString();
    if (rawDob != null && rawDob.isNotEmpty) {
      final parsed = DateTime.tryParse(rawDob);
      if (parsed != null) {
        _selectedDob = parsed;
        _dobController.text = _displayDate(parsed);
      }
    }

    final permanent = youth['permanent_address']?.toString();
    if (permanent != null && permanent.trim().isNotEmpty) {
      _permanentAddressController.text = permanent;
    }

    final temporary = youth['temporary_address']?.toString();
    if (temporary != null && temporary.trim().isNotEmpty) {
      _temporaryAddressController.text = temporary;
    }

    final province = _emptyToNull(youth['province']?.toString());
    if (province != null) {
      _selectedProvince = province;
    }

    final district = _emptyToNull(youth['district']?.toString());
    if (district != null) {
      _selectedDistrict = district;
    }
  }

  String? _emptyToNull(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String _displayDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString();
    return '$d/$m/$y';
  }

  String _apiDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString();
    return '$y-$m-$d';
  }

  Future<void> _loadProvinces() async {
    setState(() => _isLoadingLocations = true);
    try {
      final response = await _contentApiService.getProvinces();
      final raw = response['provinces'] ?? (response['data'] is Map ? response['data']['provinces'] : null);
      if (raw is List) {
        _provinces = raw
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList();
      } else {
        _provinces = [];
      }

      if (_selectedProvince != null) {
        await _loadDistrictsByProvinceName(_selectedProvince!);
      }
    } catch (e) {
      _provinces = [];
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load provinces: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingLocations = false);
      }
    }
  }

  Future<void> _loadDistrictsByProvinceName(String provinceName) async {
    final province = _provinces.firstWhere(
      (p) => (p['name']?.toString() ?? '').trim().toLowerCase() == provinceName.trim().toLowerCase(),
      orElse: () => const {},
    );
    final provinceId = province['id']?.toString();
    if (provinceId == null || provinceId.isEmpty) {
      setState(() => _districts = []);
      return;
    }

    try {
      final response = await _contentApiService.getDistrictsByProvince(provinceId);
      final raw = response['districts'] ?? (response['data'] is Map ? response['data']['districts'] : null);
      final list = raw is List
          ? raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
          : <Map<String, dynamic>>[];
      setState(() {
        _districts = list;
        if (_selectedDistrict != null) {
          final saved = _selectedDistrict!.trim().toLowerCase();
          for (final district in _districts) {
            final name = district['name']?.toString().trim().toLowerCase() ?? '';
            if (name == saved) {
              _selectedDistrict = district['name']?.toString();
              break;
            }
          }
        }
      });
    } catch (e) {
      setState(() {
        _districts = [];
        _selectedDistrict = null;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load districts: $e')),
        );
      }
    }
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final initialDate = _selectedDob ?? DateTime(now.year - 18, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1950, 1, 1),
      lastDate: now,
      helpText: 'Select DOB',
    );
    if (picked != null) {
      setState(() {
        _selectedDob = picked;
        _dobController.text = _displayDate(picked);
      });
    }
  }

  String _digitsOnly(String value) => value.replaceAll(RegExp(r'\D'), '');

  String _normalizeContact(String raw) {
    var digits = _digitsOnly(raw);
    if (digits.startsWith('92') && digits.length > 11) {
      digits = digits.substring(digits.length - 11);
    }
    if (digits.length > 20) {
      digits = digits.substring(0, 20);
    }
    return digits;
  }

  String? _validateBeforeSave() {
    final missing = <String>[];
    if (_nameController.text.trim().isEmpty) missing.add('Full Name');
    if (_phoneController.text.trim().isEmpty) missing.add('Phone Number');
    if (_cnicController.text.trim().isEmpty) missing.add('CNIC');
    if (_selectedDob == null) missing.add('Date of Birth');
    if (_selectedGender == null || _selectedGender!.isEmpty) missing.add('Gender');
    if (_permanentAddressController.text.trim().isEmpty) missing.add('Permanent Address');
    if (_temporaryAddressController.text.trim().isEmpty) missing.add('Temporary Address');
    if (_selectedProvince == null || _selectedProvince!.isEmpty) missing.add('Province');
    if (_selectedDistrict == null || _selectedDistrict!.isEmpty) missing.add('District');

    if (missing.isNotEmpty) {
      return 'Please fill: ${missing.join(', ')}';
    }

    final cnic = _digitsOnly(_cnicController.text);
    if (!RegExp(r'^5[0-9]{12}$').hasMatch(cnic)) {
      return 'CNIC must be 13 digits starting with 5 (Balochistan format).';
    }

    final contact = _normalizeContact(_phoneController.text);
    if (contact.isEmpty) {
      return 'Please enter a valid phone number.';
    }
    if (contact.length > 20) {
      return 'Phone number is too long (max 20 characters).';
    }

    return null;
  }

  Map<String, dynamic> _buildPersonalPayload() {
    final cnic = _digitsOnly(_cnicController.text);
    final contact = _normalizeContact(_phoneController.text);

    final payload = <String, dynamic>{
      'name': _nameController.text.trim(),
      'contact': contact,
      'nationality': 'Pakistan',
    };

    if (cnic.isNotEmpty) payload['cnic'] = cnic;

    if (_selectedGender != null && _selectedGender!.isNotEmpty) {
      payload['gender'] = _selectedGender!;
    }
    if (_selectedDob != null) {
      payload['dob'] = _apiDate(_selectedDob!);
    }

    final permanent = _permanentAddressController.text.trim();
    if (permanent.isNotEmpty) payload['permanent_address'] = permanent;

    final temporary = _temporaryAddressController.text.trim();
    if (temporary.isNotEmpty) payload['temporary_address'] = temporary;

    if (_selectedProvince != null && _selectedProvince!.isNotEmpty) {
      payload['province'] = _selectedProvince!;
    }
    if (_selectedDistrict != null && _selectedDistrict!.isNotEmpty) {
      payload['district'] = _selectedDistrict!;
    }

    return payload;
  }

  String _errorMessage(Object error) {
    if (error is ApiException) return error.message;
    final text = error.toString();
    if (text.startsWith('Exception: ')) {
      return text.substring('Exception: '.length);
    }
    return text;
  }

  Future<void> _savePersonalInfo() async {
    final validationError = _validateBeforeSave();
    if (validationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(validationError)),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final payload = _buildPersonalPayload();
      final response = await _profileApiService.saveStudentProfile(
        payload: payload,
        profileImagePath: _selectedProfileImagePath,
      );
      _selectedProfileImagePath = null;
      _selectedProfileImageName = null;
      if (!mounted) return;

      final provider = _profileProvider ?? context.read<ProfileProvider>();
      provider.applyProfileUpdate(response);
      _mergeAfterSave(
        provider.user,
        Map<String, dynamic>.from(provider.youthProfile),
      );
      if (_selectedProvince != null && _provinces.isNotEmpty) {
        await _loadDistrictsByProvinceName(_selectedProvince!);
      }
      if (mounted) setState(() {});

      try {
        await provider.refreshCompletion();
      } catch (_) {
        // Profile saved; completion refresh is non-blocking.
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Personal information updated successfully.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update failed: ${_errorMessage(e)}')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _pickProfileImage() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.single;
    if (file.path == null || file.path!.isEmpty) return;

    setState(() {
      _selectedProfileImagePath = file.path;
      _selectedProfileImageName = file.name;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provinceItems = _provinces.map((p) => p['name']?.toString() ?? '').where((e) => e.isNotEmpty).toList();
    final districtItems = _districts.map((d) => d['name']?.toString() ?? '').where((e) => e.isNotEmpty).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header & Progress
        Text(
          'PERSONAL DETAILS',
          style: AppFonts.sectionHeading.copyWith(fontSize: 12, letterSpacing: 0.5),
        ),
        const SizedBox(height: 12),
        Center(
          child: Consumer<ProfileProvider>(
            builder: (context, profile, _) {
              final name = _nameController.text.trim().isEmpty
                  ? (profile.displayName.trim().isEmpty ? 'User' : profile.displayName.trim())
                  : _nameController.text.trim();
              final networkUrl =
                  MediaUrlResolver.getProfileAvatarUrl(profile.profileImagePath);
              return UserAvatar(
                name: name,
                localFilePath: _selectedProfileImagePath,
                imageUrl: networkUrl.isEmpty ? null : networkUrl,
                size: 72,
                fontSize: 26,
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _isSaving ? null : _pickProfileImage,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.cardBorder),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(
              _selectedProfileImageName == null
                  ? 'Upload Profile Image'
                  : 'Selected: $_selectedProfileImageName',
              style: AppFonts.metricValue.copyWith(
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Personal Information Progress',
          style: AppFonts.detailLabel.copyWith(fontSize: 10),
        ),
        const SizedBox(height: 8),
        Text(
          '${widget.personalProgress}%',
          style: AppFonts.sectionHeading.copyWith(color: AppColors.primaryGreen, fontSize: 13),
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: (widget.personalProgress.clamp(0, 100) / 100).toDouble(),
          backgroundColor: AppColors.cardBorder,
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryGreen),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
        const SizedBox(height: 24),
        
        // Form Fields
        CustomInputField(
          label: 'Full Name',
          hintText: 'Enter full name',
          controller: _nameController,
          isRequired: true,
        ),
        const SizedBox(height: 16),
        CustomInputField(
          label: 'CNIC Number',
          hintText: 'Enter CNIC',
          controller: _cnicController,
          isRequired: true,
        ),
        const SizedBox(height: 16),
        CustomInputField(
          label: 'Email Address',
          hintText: 'Email address',
          controller: _emailController,
          readOnly: true,
          isRequired: true,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),
        CustomInputField(
          label: 'Phone Number',
          hintText: 'Enter phone number',
          controller: _phoneController,
          isRequired: true,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: _pickDob,
          child: AbsorbPointer(
            child: CustomInputField(
              label: 'Date of Birth',
              hintText: 'Select DOB',
              controller: _dobController,
              isRequired: true,
              keyboardType: TextInputType.datetime,
            ),
          ),
        ),
        const SizedBox(height: 16),
        CustomDropdownField(
          label: 'Gender',
          hintText: 'Select Gender',
          items: const ['male', 'female', 'other'],
          value: _selectedGender,
          onChanged: (value) => setState(() => _selectedGender = value),
          isRequired: true,
        ),
        const SizedBox(height: 16),
        CustomInputField(
          label: 'Permanent Address',
          hintText: 'Enter permanent address',
          controller: _permanentAddressController,
          isRequired: true,
        ),
        const SizedBox(height: 16),
        CustomInputField(
          label: 'Temporary Address',
          hintText: 'Enter temporary address',
          controller: _temporaryAddressController,
          isRequired: true,
        ),
        const SizedBox(height: 16),
        CustomDropdownField(
          label: 'Province',
          hintText: _isLoadingLocations ? 'Loading provinces...' : 'Select Province',
          items: provinceItems,
          value: _selectedProvince != null &&
                  provinceItems.any(
                    (name) => name.trim().toLowerCase() == _selectedProvince!.trim().toLowerCase(),
                  )
              ? provinceItems.firstWhere(
                  (name) => name.trim().toLowerCase() == _selectedProvince!.trim().toLowerCase(),
                )
              : null,
          onChanged: (value) async {
            setState(() {
              _selectedProvince = value;
              _selectedDistrict = null;
              _districts = [];
            });
            if (value == null || value.isEmpty) return;
            if (_provinces.isEmpty) {
              await _loadProvinces();
            }
            await _loadDistrictsByProvinceName(value);
          },
          isRequired: true,
        ),
        const SizedBox(height: 16),
        CustomDropdownField(
          label: 'District',
          hintText: _selectedProvince == null ? 'Select Province First' : 'Select District',
          items: districtItems,
          value: _selectedDistrict != null &&
                  districtItems.any(
                    (name) => name.trim().toLowerCase() == _selectedDistrict!.trim().toLowerCase(),
                  )
              ? districtItems.firstWhere(
                  (name) => name.trim().toLowerCase() == _selectedDistrict!.trim().toLowerCase(),
                )
              : null,
          onChanged: (value) => setState(() => _selectedDistrict = value),
          isRequired: true,
        ),
        const SizedBox(height: 16),
        CustomInputField(
          label: 'Nationality',
          hintText: 'Pakistan',
          controller: _nationalityController,
          readOnly: true,
          isRequired: true,
        ),
        const SizedBox(height: 24),
        
        // Save Button
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _savePersonalInfo,
            style: AppButtons.compactGreen,
            child: Text(
              _isSaving ? 'Saving...' : 'Save Personal Information',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
