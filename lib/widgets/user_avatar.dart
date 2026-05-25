import 'dart:io';

import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

/// User avatar: name initials by default, network/local image when uploaded.
class UserAvatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final String? localFilePath;
  final double size;
  final double fontSize;

  const UserAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.localFilePath,
    this.size = 48,
    double? fontSize,
  }) : fontSize = fontSize ?? (size * 0.38);

  static String initialsFromName(String? name) {
    if (name == null || name.trim().isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    final word = parts.first;
    if (word.length >= 2) return word.substring(0, 2).toUpperCase();
    return word[0].toUpperCase();
  }

  bool get _hasLocalFile {
    final path = localFilePath?.trim();
    return path != null && path.isNotEmpty && File(path).existsSync();
  }

  bool get _hasNetworkImage {
    final url = imageUrl?.trim();
    return url != null && url.isNotEmpty;
  }

  Widget _initialsAvatar() {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primaryGreen.withValues(alpha: 0.12),
        border: Border.all(color: AppColors.primaryGreen.withValues(alpha: 0.35)),
      ),
      child: Text(
        initialsFromName(name),
        style: TextStyle(
          color: AppColors.primaryGreen,
          fontWeight: FontWeight.bold,
          fontSize: fontSize,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_hasLocalFile) {
      return ClipOval(
        child: Image.file(
          File(localFilePath!),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _initialsAvatar(),
        ),
      );
    }

    if (_hasNetworkImage) {
      return ClipOval(
        child: Image.network(
          imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          key: ValueKey(imageUrl),
          errorBuilder: (_, __, ___) => _initialsAvatar(),
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return SizedBox(
              width: size,
              height: size,
              child: Center(
                child: SizedBox(
                  width: size * 0.35,
                  height: size * 0.35,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    return _initialsAvatar();
  }
}
