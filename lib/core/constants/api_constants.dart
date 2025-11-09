class ApiConstants {
  ApiConstants._();

  // Base URL - Replace with your actual backend URL
  static const String baseUrl = 'https://your-api-domain.com';

  // Endpoints
  static const String dailyQuote = '/api/public/quotes/daily';
  static const String quoteHistory = '/api/public/quotes/history';
  static const String registerFCM = '/api/public/fcm/register';
  static const String incrementView = '/api/public/analytics/view';
  static const String incrementShare = '/api/public/analytics/share';

  // Timeouts
  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds
}
