import 'package:injectable/injectable.dart';
import '../../models/quote_model.dart';
import 'hive_service.dart';
import 'shared_prefs_service.dart';

abstract class QuoteLocalDataSource {
  Future<QuoteModel?> getDailyQuote();
  Future<void> cacheDailyQuote(QuoteModel quote);
  Future<List<QuoteModel>> getQuoteHistory();
  Future<void> cacheQuoteHistory(List<QuoteModel> quotes);
  Future<void> toggleFavorite(String quoteId);
  Future<List<QuoteModel>> getFavorites();
  Future<bool> isDailyCacheValid();
}

@LazySingleton(as: QuoteLocalDataSource)
class QuoteLocalDataSourceImpl implements QuoteLocalDataSource {
  final HiveService hiveService;
  final SharedPrefsService sharedPrefsService;

  QuoteLocalDataSourceImpl(
    this.hiveService,
    this.sharedPrefsService,
  );

  @override
  Future<QuoteModel?> getDailyQuote() async {
    return await hiveService.getDailyQuote();
  }

  @override
  Future<void> cacheDailyQuote(QuoteModel quote) async {
    await hiveService.saveDailyQuote(quote);
    await sharedPrefsService.setString(
      'daily_quote_cache_time',
      DateTime.now().toIso8601String(),
    );
  }

  @override
  Future<List<QuoteModel>> getQuoteHistory() async {
    return await hiveService.getAllQuotes();
  }

  @override
  Future<void> cacheQuoteHistory(List<QuoteModel> quotes) async {
    await hiveService.saveQuotes(quotes);
  }

  @override
  Future<void> toggleFavorite(String quoteId) async {
    await hiveService.toggleFavorite(quoteId);
  }

  @override
  Future<List<QuoteModel>> getFavorites() async {
    return await hiveService.getFavorites();
  }

  @override
  Future<bool> isDailyCacheValid() async {
    final cacheTimeStr = await sharedPrefsService.getString(
      'daily_quote_cache_time',
    );

    if (cacheTimeStr == null) return false;

    try {
      final cacheTime = DateTime.parse(cacheTimeStr);
      final now = DateTime.now();

      // Cache is valid if it's from the same day
      return cacheTime.year == now.year &&
          cacheTime.month == now.month &&
          cacheTime.day == now.day;
    } catch (e) {
      return false;
    }
  }
}
