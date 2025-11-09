class NotificationConstants {
  NotificationConstants._();

  // Android Channel
  static const String channelId = 'daily_quote_channel';
  static const String channelName = 'Daily Quote Notifications';
  static const String channelDescription =
      'Receive daily inspirational quotes to motivate your day';

  // Notification IDs
  static const int dailyNotificationId = 1;
  static const int fcmNotificationId = 2;

  // Default notification time (9:00 AM)
  static const int defaultNotificationHour = 9;
  static const int defaultNotificationMinute = 0;

  // Payload Keys
  static const String quoteIdKey = 'quote_id';
  static const String actionKey = 'action';

  // Actions
  static const String actionOpenQuote = 'open_quote';
  static const String actionOpenApp = 'open_app';
}
