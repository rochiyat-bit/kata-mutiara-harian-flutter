import 'package:injectable/injectable.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/quote_model.dart';
import 'api_service.dart';

abstract class QuoteRemoteDataSource {
  Future<QuoteModel> getDailyQuote();
  Future<List<QuoteModel>> getQuoteHistory(
    int page,
    int limit,
    String? category,
  );
  Future<void> registerFCMToken(String token, String deviceId);
  Future<void> incrementView(String quoteId);
  Future<void> incrementShare(String quoteId);
}

@LazySingleton(as: QuoteRemoteDataSource)
class QuoteRemoteDataSourceImpl implements QuoteRemoteDataSource {
  final ApiService apiService;

  QuoteRemoteDataSourceImpl(this.apiService);

  @override
  Future<QuoteModel> getDailyQuote() async {
    try {
      return await apiService.getDailyQuote();
    } catch (e) {
      throw ServerException('Gagal mengambil quote harian: $e');
    }
  }

  @override
  Future<List<QuoteModel>> getQuoteHistory(
    int page,
    int limit,
    String? category,
  ) async {
    try {
      return await apiService.getQuoteHistory(page, limit, category);
    } catch (e) {
      throw ServerException('Gagal mengambil riwayat quote: $e');
    }
  }

  @override
  Future<void> registerFCMToken(String token, String deviceId) async {
    try {
      await apiService.registerFCMToken({
        'fcm_token': token,
        'device_id': deviceId,
        'platform': 'android', // or 'ios' based on platform
      });
    } catch (e) {
      throw ServerException('Gagal mendaftarkan FCM token: $e');
    }
  }

  @override
  Future<void> incrementView(String quoteId) async {
    try {
      await apiService.incrementView({
        'quote_id': quoteId,
      });
    } catch (e) {
      // Silently fail for analytics
      // ignore: avoid_print
      print('Failed to increment view: $e');
    }
  }

  @override
  Future<void> incrementShare(String quoteId) async {
    try {
      await apiService.incrementShare({
        'quote_id': quoteId,
      });
    } catch (e) {
      // Silently fail for analytics
      // ignore: avoid_print
      print('Failed to increment share: $e');
    }
  }
}
