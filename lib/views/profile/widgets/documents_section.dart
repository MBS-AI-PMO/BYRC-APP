import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../utils/media_url_resolver.dart';
import '../../../data/services/profile_api_service.dart';
import '../../../providers/profile_provider.dart';
import '../../../utils/app_buttons.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_fonts.dart';

class DocumentsSection extends StatefulWidget {
  final int documentsProgress;
  final List<Map<String, dynamic>> documents;

  const DocumentsSection({
    super.key,
    this.documentsProgress = 0,
    this.documents = const [],
  });

  @override
  State<DocumentsSection> createState() => _DocumentsSectionState();
}

class _DocumentsSectionState extends State<DocumentsSection> {
  final ProfileApiService _profileApiService = ProfileApiService();
  bool _isUploading = false;

  static const List<String> _mandatoryTypes = [
    'cnic_front',
    'cnic_back',
  ];

  static const List<String> _optionalTypes = [
    'passport',
    'resume',
    'degree',
    'transcripts',
    'ielts',
    'recommendation',
    'experience',
    'other',
  ];

  String _labelForType(String type) {
    switch (type) {
      case 'cnic_front':
        return 'CNIC (Front)';
      case 'cnic_back':
        return 'CNIC (Back)';
      case 'passport':
        return 'Passport';
      case 'resume':
        return 'Resume / CV';
      case 'degree':
        return 'Degree Certificate';
      case 'transcripts':
        return 'Academic Transcripts';
      case 'ielts':
        return 'IELTS / TOEFL';
      case 'recommendation':
        return 'Recommendation Letters';
      case 'experience':
        return 'Experience Certificates';
      case 'other':
        return 'Other Certifications';
      default:
        return type;
    }
  }

  List<Map<String, dynamic>> _byType(String type) {
    return widget.documents.where((doc) => doc['type']?.toString() == type).toList();
  }

  String _documentUrl(String filePath) =>
      MediaUrlResolver.getServeDocumentUrl(filePath);

  Future<void> _openDocument(String filePath) async {
    final uri = Uri.parse(_documentUrl(filePath));
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open document')),
      );
    }
  }

  Future<void> _uploadDocument(String type) async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result == null || result.files.isEmpty) return;
    final path = result.files.single.path;
    if (path == null || path.isEmpty) return;

    setState(() => _isUploading = true);
    try {
      final response = await _profileApiService.uploadStudentDocumentFile(
        filePath: path,
        type: type,
        title: _labelForType(type),
      );
      final provider = context.read<ProfileProvider>();
      final uploaded = response['document'];
      if (uploaded is Map) {
        provider.applyUploadedDocument(uploaded.cast<String, dynamic>());
      }
      await provider.refreshCompletion();
      await provider.refreshProfile();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_labelForType(type)} uploaded successfully.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  Widget _statusRow({
    required String type,
    required String label,
    required bool uploaded,
    int count = 0,
  }) {
    final docs = _byType(type);
    final latestPath = docs.isNotEmpty ? docs.last['file_path']?.toString() ?? '' : '';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Icon(
            uploaded ? Icons.check_circle : Icons.radio_button_unchecked,
            color: uploaded ? AppColors.primaryGreen : AppColors.textMuted,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: AppFonts.welcomeLabel.copyWith(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                uploaded ? (count > 1 ? '$count uploaded' : 'Uploaded') : 'Not uploaded',
                style: AppFonts.detailLabel.copyWith(
                  color: uploaded ? AppColors.primaryGreen : AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 4),
              InkWell(
                onTap: _isUploading
                    ? null
                    : () async {
                        if (uploaded && latestPath.isNotEmpty) {
                          await _openDocument(latestPath);
                        } else {
                          await _uploadDocument(type);
                        }
                      },
                child: Text(
                  uploaded ? 'View' : 'Upload',
                  style: AppFonts.detailLabel.copyWith(
                    color: AppColors.primaryGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _uploadAllButton(List<String> types) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton(
        onPressed: _isUploading
            ? null
            : () async {
                for (final type in types) {
                  await _uploadDocument(type);
                }
              },
        style: AppButtons.compactGreen,
        child: Text(
          _isUploading ? 'Uploading...' : 'Upload Documents',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: AppFonts.sectionHeading.copyWith(fontSize: 13),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header & Progress
        Text(
          'DOCUMENTS & CERTIFICATIONS',
          style: AppFonts.sectionHeading.copyWith(fontSize: 12, letterSpacing: 0.5),
        ),
        const SizedBox(height: 4),
        Text(
          'Documents Progress',
          style: AppFonts.detailLabel.copyWith(fontSize: 10),
        ),
        const SizedBox(height: 8),
        Text(
          '${widget.documentsProgress}%',
          style: AppFonts.sectionHeading.copyWith(color: AppColors.primaryGreen, fontSize: 13),
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: (widget.documentsProgress.clamp(0, 100) / 100).toDouble(),
          backgroundColor: AppColors.cardBorder,
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryGreen),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
        const SizedBox(height: 12),
        Text(
          'Upload CNIC front or back image/PDF here for document completion. '
          'CNIC number alone in Personal tab does not count.',
          style: AppFonts.detailLabel.copyWith(
            fontSize: 11,
            color: AppColors.textSecondary,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 16),

        _sectionTitle('Mandatory Documents'),
        ..._mandatoryTypes.map((type) {
          final docs = _byType(type);
          return _statusRow(
            type: type,
            label: _labelForType(type),
            uploaded: docs.isNotEmpty,
            count: docs.length,
          );
        }),

        const SizedBox(height: 8),
        const Divider(),
        const SizedBox(height: 16),

        _sectionTitle('Optional Documents'),
        ..._optionalTypes.map((type) {
          final docs = _byType(type);
          return _statusRow(
            type: type,
            label: _labelForType(type),
            uploaded: docs.isNotEmpty,
            count: docs.length,
          );
        }),

        const SizedBox(height: 12),
        _uploadAllButton([..._mandatoryTypes, ..._optionalTypes]),
        const SizedBox(height: 10),
        Text(
          widget.documents.isEmpty
              ? 'No documents uploaded yet.'
              : 'Total uploaded documents: ${widget.documents.length}',
          style: AppFonts.detailLabel.copyWith(fontSize: 11),
        ),
      ],
    );
  }
}
