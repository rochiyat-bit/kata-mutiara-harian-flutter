import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/quote.dart';
import '../../domain/repositories/quote_repository.dart';
import '../datasources/local/quote_local_datasource.dart';
import '../datasources/remote/quote_remote_datasource.dart';
import '../models/quote_model.dart';

@LazySingleton(as: QuoteRepository)
class QuoteRepositoryImpl implements QuoteRepository {
  final QuoteRemoteDataSource remoteDataSource;
  final QuoteLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  QuoteRepositoryImpl(
    this.remoteDataSource,
    this.localDataSource,
    this.networkInfo,
  );

  @override
  Future<Either<Failure, Quote>> getDailyQuote() async {
    try {
      // Check if cache is valid
      final isCacheValid = await localDataSource.isDailyCacheValid();

      if (isCacheValid) {
        final cachedQuote = await localDataSource.getDailyQuote();
        if (cachedQuote != null) {
          return Right(cachedQuote.toEntity());
        }
      }

      // Check network connectivity
      final isConnected = await networkInfo.isConnected;

      if (isConnected) {
        try {
          final quote = await remoteDataSource.getDailyQuote();
          await localDataSource.cacheDailyQuote(quote);
          return Right(quote.toEntity());
        } catch (e) {
          // If remote fails, try to return cached data
          final cachedQuote = await localDataSource.getDailyQuote();
          if (cachedQuote != null) {
            return Right(cachedQuote.toEntity());
          }
          return Left(mapExceptionToFailure(e));
        }
      } else {
        // No internet, return cached data
        final cachedQuote = await localDataSource.getDailyQuote();
        if (cachedQuote != null) {
          return Right(cachedQuote.toEntity());
        }
        return const Left(
          NetworkFailure('Tidak ada koneksi internet dan cache kosong'),
        );
      }
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<Quote>>> getQuoteHistory({
    required int page,
    required int limit,
    String? category,
  }) async {
    try {
      final isConnected = await networkInfo.isConnected;

      if (isConnected) {
        try {
          final quotes = await remoteDataSource.getQuoteHistory(
            page,
            limit,
            category,
          );

          // Cache the quotes
          if (page == 1) {
            await localDataSource.cacheQuoteHistory(quotes);
          }

          return Right(quotes.map((q) => q.toEntity()).toList());
        } catch (e) {
          // If remote fails and it's first page, return cached data
          if (page == 1) {
            final cachedQuotes = await localDataSource.getQuoteHistory();
            if (cachedQuotes.isNotEmpty) {
              return Right(cachedQuotes.map((q) => q.toEntity()).toList());
            }
          }
          return Left(mapExceptionToFailure(e));
        }
      } else {
        // No internet, return cached data for first page only
        if (page == 1) {
          final cachedQuotes = await localDataSource.getQuoteHistory();
          if (cachedQuotes.isNotEmpty) {
            return Right(cachedQuotes.map((q) => q.toEntity()).toList());
          }
        }
        return const Left(NetworkFailure());
      }
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, void>> toggleFavorite(String quoteId) async {
    try {
      await localDataSource.toggleFavorite(quoteId);
      return const Right(null);
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<Quote>>> getFavorites() async {
    try {
      final favorites = await localDataSource.getFavorites();
      return Right(favorites.map((q) => q.toEntity()).toList());
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, void>> registerFCMToken({
    required String token,
    required String deviceId,
  }) async {
    try {
      final isConnected = await networkInfo.isConnected;

      if (isConnected) {
        await remoteDataSource.registerFCMToken(token, deviceId);
        return const Right(null);
      } else {
        // Silently fail if no internet
        return const Right(null);
      }
    } catch (e) {
      // Silently fail for FCM registration
      return const Right(null);
    }
  }

  @override
  Future<Either<Failure, void>> incrementView(String quoteId) async {
    try {
      final isConnected = await networkInfo.isConnected;

      if (isConnected) {
        await remoteDataSource.incrementView(quoteId);
      }
      return const Right(null);
    } catch (e) {
      // Silently fail for analytics
      return const Right(null);
    }
  }

  @override
  Future<Either<Failure, void>> incrementShare(String quoteId) async {
    try {
      final isConnected = await networkInfo.isConnected;

      if (isConnected) {
        await remoteDataSource.incrementShare(quoteId);
      }
      return const Right(null);
    } catch (e) {
      // Silently fail for analytics
      return const Right(null);
    }
  }
}
