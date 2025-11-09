import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/quote.dart';

abstract class QuoteRepository {
  Future<Either<Failure, Quote>> getDailyQuote();

  Future<Either<Failure, List<Quote>>> getQuoteHistory({
    required int page,
    required int limit,
    String? category,
  });

  Future<Either<Failure, void>> toggleFavorite(String quoteId);

  Future<Either<Failure, List<Quote>>> getFavorites();

  Future<Either<Failure, void>> registerFCMToken({
    required String token,
    required String deviceId,
  });

  Future<Either<Failure, void>> incrementView(String quoteId);

  Future<Either<Failure, void>> incrementShare(String quoteId);
}
