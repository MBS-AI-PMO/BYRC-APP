class ApiEndpoints {
  // Mobile secured routes (require X-App-Id and X-App-Key).
  static const String mobileLogin = '/mobile/login';
  static const String mobileRegister = '/mobile/register';
  static const String mobileServices = '/mobile/services';
  static String mobileServiceDetails(String identifier) => '/mobile/services/$identifier';

  // Public routes.
  static const String login = '/login';
  static const String register = '/register';
  static String emailVerify(String id, String hash) => '/email/verify/$id/$hash';
  static const String emailVerificationNotification = '/email/verification-notification';
  static const String verifyCode = '/verify-code';
  static const String resendVerificationCode = '/resend-verification-code';
  static String serveImage(String path) => '/serve-image/$path';
  static String serveDocument(String path) => '/serve-document/$path';
  static const String uploadImage = '/upload-image';
  static const String allPosts = '/all-posts';
  static String showPost(String slug) => '/show-post/$slug';
  static const String services = '/services';
  static String serviceDetails(String identifier) => '/services/$identifier';
  static String serviceLinks(String serviceId) => '/services/$serviceId/links';
  static String serviceVideos(String serviceId) => '/services/$serviceId/videos';
  static const String contactForm = '/contact-form';
  static const String socialLinks = '/social-links';
  static const String publicSuccessStories = '/public/success-stories';
  static const String publicFeedbacks = '/public/feedbacks';
  static String publicComments(String identifier) => '/public/comments/$identifier';
  static const String publicContactInfo = '/public/contact-info';
  static const String publicCounselors = '/public/counselors';
  static const String provinces = '/provinces';
  static String districtsByProvince(String provinceId) => '/provinces/$provinceId/districts';
  static const String publicBookedSlots = '/public/booked-slots';
  static const String publicCheckProfile = '/public/check-profile';
  static const String publicActiveFilters = '/public/filters/active';
  static const String trackVisit = '/track-visit';
  static const String visitorStatistics = '/visitor-statistics';
  static const String visitorDailyCount = '/visitor-daily-count';
  static const String visitorTotalCount = '/visitor-total-count';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String resendResetCode = '/resend-reset-code';

  // Authenticated user routes.
  static const String logout = '/logout';
  static const String updateProfile = '/profile-update';
  static const String studentProfile = '/student/profile';
  static const String studentUploadDocument = '/student/upload-document';
  static String studentDeleteDocument(String documentId) => '/student/document/$documentId';
  static const String comments = '/comments';
  static const String bookings = '/bookings';
  static String updateBooking(String bookingId) => '/bookings/$bookingId';
  static String cancelBooking(String bookingId) => '/bookings/$bookingId/cancel';
  static const String applicationsAll = '/applications/getall';
  static String applicationsByCounselor(String counselorId) => '/applications/counselor/$counselorId';
  static String approveApplication(String applicationId) => '/applications/$applicationId/approve';
  static String rejectApplication(String applicationId) => '/applications/$applicationId/reject';
  static String doneApplication(String applicationId) => '/applications/$applicationId/done';
  static String unlockFeedback(String bookingId) => '/bookings/$bookingId/unlock-feedback';
  static String submitStudentFeedback(String bookingId) => '/bookings/$bookingId/student-feedback';
  static String completeSession(String bookingId) => '/bookings/$bookingId/complete-session';
  static const String notifyStudentsUnavailable = '/notify-students-unavailable';
  static const String notifications = '/notifications';
  static const String unreadNotificationCount = '/notifications/unread-count';
  static String markNotificationRead(String id) => '/notifications/$id/read';
  static const String markAllNotificationsRead = '/notifications/read-all';
  static String deleteNotification(String id) => '/notifications/$id';
  static const String emailPreferences = '/email-preferences';
  static const String saveEmailPreferences = '/email-preferences/save';
  static const String changePassword = '/change-password';
  static const String userPermissions = '/user/permissions';

  // Admin routes (auth + admin middleware).
  static const String positions = '/positions';
  static String positionDetails(String id) => '/positions/$id';
  static String assignPositionPermissions(String id) => '/positions/$id/permissions';

  static const String users = '/users';
  static const String addUser = '/add-user';
  static String updateUser(String id) => '/update-user/$id';
  static String destroyUser(String id) => '/destroy-user/$id';

  static const String addPost = '/add-post';
  static String updatePost(String id) => '/update-post/$id';
  static String deletePost(String id) => '/delete-post/$id';

  static const String emailConfig = '/email-config';
  static const String saveEmailConfig = '/email-config/save';
  static const String testEmailConfig = '/email-config/test';
  static const String saveSocialLinks = '/social-links/save';

  static const String documentWatermark = '/document-watermark';
  static const String saveDocumentWatermark = '/document-watermark/save';

  static const String contactInfo = '/contact-info';
  static const String saveContactInfo = '/contact-info/save';

  static const String successStories = '/success-stories';
  static String updateSuccessStory(String id) => '/success-stories/$id';
  static String deleteSuccessStory(String id) => '/success-stories/$id';

  static const String feedbacks = '/feedbacks';
  static String updateFeedback(String id) => '/feedbacks/$id';
  static String deleteFeedback(String id) => '/feedbacks/$id';
  static String updateFeedbackStatus(String id) => '/feedbacks/$id/status';
  static const String visitors = '/visitors';

  // Role & permission management.
  static const String rolePermissions = '/role-permissions';
  static const String rolePermissionsGetAll = '/role-permissions/getall';
  static const String bulkPermissions = '/role-permissions/bulk-permissions';
  static String rolePermissionDetails(String id) => '/role-permissions/$id';
  static String rolePermissionToggleStatus(String id) => '/role-permissions/$id/toggle-status';
  static String assignRolePermissions(String roleId) => '/role-permissions/$roleId/assign-permissions';

  // Provinces & districts management.
  static const String provincesDistricts = '/provinces-districts';
  static String provinceManagementDetails(String id) => '/provinces-districts/provinces/$id';
  static const String createProvince = '/provinces-districts/provinces';
  static String updateProvince(String id) => '/provinces-districts/provinces/$id';
  static String deleteProvince(String id) => '/provinces-districts/provinces/$id';
  static const String createDistrict = '/provinces-districts/districts';
  static String updateDistrict(String id) => '/provinces-districts/districts/$id';
  static String deleteDistrict(String id) => '/provinces-districts/districts/$id';

  // Filters management.
  static const String filters = '/filters';
  static const String filtersActive = '/filters/active';
  static String filterDetails(String id) => '/filters/$id';
  static String filterToggleStatus(String id) => '/filters/$id/toggle-status';

  // Mobile app credential management.
  static const String mobileAppCredentials = '/mobile-app-credentials';
  static const String generateMobileAppCredentials = '/mobile-app-credentials/generate';
  static String toggleMobileAppCredential(String id) => '/mobile-app-credentials/$id/toggle-status';
  static String deleteMobileAppCredential(String id) => '/mobile-app-credentials/$id';

  // Authenticated service management.
  static const String createService = '/services';
  static String updateService(String id) => '/services/$id';
  static String deleteService(String id) => '/services/$id';
  static String toggleServiceStatus(String id) => '/services/$id/toggle-status';
  static String createServiceLink(String serviceId) => '/services/$serviceId/links';
  static String updateServiceLink(String serviceId, String linkId) => '/services/$serviceId/links/$linkId';
  static String deleteServiceLink(String serviceId, String linkId) => '/services/$serviceId/links/$linkId';
  static String createServiceVideo(String serviceId) => '/services/$serviceId/videos';
  static String updateServiceVideo(String serviceId, String videoId) => '/services/$serviceId/videos/$videoId';
  static String deleteServiceVideo(String serviceId, String videoId) => '/services/$serviceId/videos/$videoId';
}
