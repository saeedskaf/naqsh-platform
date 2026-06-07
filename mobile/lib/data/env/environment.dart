/// Application environment configuration.
///
/// Values are read from compile-time environment variables so they can be
/// overridden at build/run time without touching source, while keeping safe
/// defaults so the app still runs out of the box:
///
///   flutter run --dart-define=API_BASE_URL=https://your-backend.example.com
///   flutter run --dart-define=USE_DEV_SERVER=true
class Environment {
  Environment._();

  // ───────────────────────────────────────────────────────────────────────────
  // Server Configuration
  // ───────────────────────────────────────────────────────────────────────────

  /// When no explicit API_BASE_URL is provided, pick between these two based on
  /// the USE_DEV_SERVER flag (defaults to the production server).
  static const bool _useDevServer = bool.fromEnvironment(
    'USE_DEV_SERVER',
    defaultValue: false,
  );

  static const String _devBaseUrl = String.fromEnvironment(
    'DEV_API_BASE_URL',
    defaultValue: 'https://dev-backend.naqshalibtikar.com',
  );

  static const String _prodBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://backend.naqshalibtikar.com',
  );

  static String get baseUrl => _useDevServer ? _devBaseUrl : _prodBaseUrl;

  // ───────────────────────────────────────────────────────────────────────────
  // Auth Endpoints
  // ───────────────────────────────────────────────────────────────────────────

  static String get loginEndpoint => '$baseUrl/accounts/login/';
  static String get registerEndpoint => '$baseUrl/accounts/register/';
  static String get verifyEmailEndpoint => '$baseUrl/accounts/verify-email/';
  static String get resendVerificationEndpoint =>
      '$baseUrl/accounts/resend-verification/';
  static String get sendResetCodeEndpoint =>
      '$baseUrl/accounts/forgot-password/';
  static String get verifyResetCodeEndpoint =>
      '$baseUrl/accounts/reset-password/';

  // ───────────────────────────────────────────────────────────────────────────
  // Posts Endpoints
  // ───────────────────────────────────────────────────────────────────────────

  static String get postsEndpoint => '$baseUrl/posts/';
  static String get unreadCountEndpoint => '$baseUrl/posts/unread-count/';
  static String get pollsEndpoint => '$baseUrl/api/posts/polls/';

  // ───────────────────────────────────────────────────────────────────────────
  // Core Endpoints
  // ───────────────────────────────────────────────────────────────────────────

  static String get joinUsEndpoint => '$baseUrl/core/join-request/';
  static String get advertisementEndpoint => '$baseUrl/core/gold-advert/';

  // ───────────────────────────────────────────────────────────────────────────
  // Notifications Endpoints
  // ───────────────────────────────────────────────────────────────────────────

  static String get registerDeviceEndpoint =>
      '$baseUrl/api/notifications/devices/register/';
  static String get notificationsEndpoint => '$baseUrl/api/notifications/';
  static String get markNotificationsReadEndpoint =>
      '$baseUrl/api/notifications/mark-read/';
  static String get notificationSettingsEndpoint =>
      '$baseUrl/api/notifications/settings/';
}
