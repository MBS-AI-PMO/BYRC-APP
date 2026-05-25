import '../config/app_api_config.dart';

/// API media URLs — aligned with website `BaseURL` + `IMAGE_BASE_URL`.
class MediaUrlResolver {
  MediaUrlResolver._();

  /// `https://…/public/api` — for `/serve-image`, `/serve-document`.
  static String get apiBase =>
      AppApiConfig.baseUrl.replaceAll(RegExp(r'/+$'), '');

  /// `https://…/public` — for direct `/storage/…` files.
  static String get publicRoot {
    final uri = Uri.parse(AppApiConfig.baseUrl);
    final segments = [...uri.pathSegments];
    if (segments.isNotEmpty && segments.last == 'api') {
      segments.removeLast();
    }
    return uri
        .replace(pathSegments: segments)
        .toString()
        .replaceAll(RegExp(r'/+$'), '');
  }

  /// Profile & public images via `serve-image` API route.
  static String getServeImageUrl(String? path) {
    if (path == null || path.trim().isEmpty) return '';
    var trimmed = path.trim().replaceAll('\\', '/');
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      // Rebuild via apiBase — backend may return `/api/serve-image/` without `/public/api`.
      final serveMatch = RegExp(
        r'/serve-image/?(.+)$',
        caseSensitive: false,
      ).firstMatch(trimmed);
      if (serveMatch != null) {
        return getServeImageUrl(serveMatch.group(1));
      }
      final storageMatch =
          RegExp(r'/storage/(.+)$', caseSensitive: false).firstMatch(trimmed);
      if (storageMatch != null) {
        return getServeImageUrl(storageMatch.group(1));
      }
      return trimmed;
    }

    var clean = trimmed.replaceFirst(RegExp(r'^/+'), '');

    if (clean.startsWith('storage/services/')) {
      clean = clean.replaceFirst('storage/services/', 'services/');
    } else if (clean.startsWith('storage/posts/')) {
      clean = clean.replaceFirst('storage/posts/', 'posts/');
    } else if (clean.startsWith('storage/profile_images/')) {
      clean = clean.replaceFirst('storage/profile_images/', 'profile_images/');
    } else if (clean.startsWith('storage/success_stories/')) {
      clean = clean.replaceFirst('storage/success_stories/', 'success_stories/');
    } else if (clean.startsWith('storage/feedbacks/')) {
      clean = clean.replaceFirst('storage/feedbacks/', 'feedbacks/');
    } else if (clean.startsWith('uploads/services/')) {
      clean = clean.replaceFirst('uploads/services/', 'services/');
    } else if (clean.startsWith('uploads/posts/')) {
      clean = clean.replaceFirst('uploads/posts/', 'posts/');
    } else if (clean.startsWith('storage/')) {
      clean = clean.replaceFirst(RegExp(r'^storage/'), '');
    }

    if (clean.startsWith('/uploads/')) {
      return '$apiBase/serve-image$clean';
    }

    return '$apiBase/serve-image/$clean';
  }

  static String getProfileAvatarUrl(String? path) => getServeImageUrl(path);

  /// Service detail hero — same rules as website `Behave.jsx` `getServiceImage`.
  static String getServiceFeatureImageUrl(String? path) {
    if (path == null || path.trim().isEmpty) return '';
    var imageUrl = path.trim().replaceAll('\\', '/');
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return imageUrl;
    }

    if (imageUrl.startsWith('storage/services/')) {
      final cleaned = imageUrl.replaceFirst('storage/services/', 'services/');
      return '$apiBase/serve-image/$cleaned';
    }
    if (imageUrl.startsWith('services/')) {
      return '$apiBase/serve-image/$imageUrl';
    }
    if (imageUrl.startsWith('/uploads/')) {
      return '$apiBase/serve-image$imageUrl';
    }

    if (imageUrl.contains('/') || imageUrl.startsWith('storage/')) {
      return getServeImageUrl(imageUrl);
    }

    // Bare filename from DB — try serve-image under services/ first
    return '$apiBase/serve-image/services/$imageUrl';
  }

  static String? pickServiceFeatureImagePath(Map<String, dynamic>? service) {
    if (service == null) return null;
    for (final key in [
      'feature_image',
      'featured_image',
      'featureImage',
      'image',
      'header_image',
    ]) {
      final value = service[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return null;
  }

  /// Student documents (`user_documents/…`) via `serve-document`.
  static String getServeDocumentUrl(String? path) {
    if (path == null || path.trim().isEmpty) return '';
    var trimmed = path.trim().replaceAll('\\', '/');
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      if (trimmed.contains('/serve-document/')) return trimmed;
      final storageMatch =
          RegExp(r'/storage/(.+)$', caseSensitive: false).firstMatch(trimmed);
      if (storageMatch != null) {
        final inner = storageMatch.group(1)!.replaceFirst(RegExp(r'^/+'), '');
        return '$apiBase/serve-document/$inner';
      }
      return trimmed;
    }

    var clean = trimmed.replaceFirst(RegExp(r'^/+'), '');
    if (clean.startsWith('storage/')) {
      clean = clean.replaceFirst(RegExp(r'^storage/'), '');
    }
    return '$apiBase/serve-document/$clean';
  }

  /// Direct public storage URL (website `IMAGE_BASE_URL` fallback).
  static String getPublicStorageUrl(String? path) {
    if (path == null || path.trim().isEmpty) return '';
    var normalized = path.trim().replaceAll('\\', '/').replaceFirst(RegExp(r'^/+'), '');
    if (normalized.startsWith('storage/')) {
      return '$publicRoot/$normalized';
    }
    return '$publicRoot/storage/$normalized';
  }
}
