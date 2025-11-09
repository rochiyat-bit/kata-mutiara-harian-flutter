class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Kata Mutiara Harian';
  static const String packageName = 'com.yourdomain.katamutiara';

  // Pagination
  static const int pageSize = 20;
  static const int initialPage = 1;

  // Categories
  static const List<String> categories = [
    'All',
    'Motivasi',
    'Bijak',
    'Cinta',
    'Kehidupan',
    'Sukses',
    'Inspirasi',
    'Persahabatan',
  ];

  // Share Text Template
  static String getShareText(String content, String? author) {
    return '📖 $content\n\n${author != null ? '- $author\n\n' : ''}🌟 Shared from Kata Mutiara Harian App';
  }

  // URLs
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=$packageName';
  static const String appStoreUrl = 'https://apps.apple.com/app/id';
  static const String privacyPolicyUrl = 'https://your-domain.com/privacy';
  static const String termsUrl = 'https://your-domain.com/terms';

  // Cache Duration
  static const Duration cacheDuration = Duration(hours: 24);

  // Animation Durations
  static const Duration splashDuration = Duration(seconds: 3);
  static const Duration animationDuration = Duration(milliseconds: 300);
}
