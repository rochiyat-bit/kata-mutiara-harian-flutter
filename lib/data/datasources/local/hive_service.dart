import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';
import '../../../core/constants/storage_keys.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/quote_model.dart';

abstract class HiveService {
  Future<void> initialize();
  Future<void> saveQuote(QuoteModel quote);
  Future<QuoteModel?> getQuote(String id);
  Future<List<QuoteModel>> getAllQuotes();
  Future<void> saveQuotes(List<QuoteModel> quotes);
  Future<void> toggleFavorite(String quoteId);
  Future<List<QuoteModel>> getFavorites();
  Future<void> clearQuotes();
  Future<void> saveDailyQuote(QuoteModel quote);
  Future<QuoteModel?> getDailyQuote();
}

@LazySingleton(as: HiveService)
class HiveServiceImpl implements HiveService {
  Box<QuoteModel>? _quotesBox;
  Box<QuoteModel>? _favoritesBox;

  @override
  Future<void> initialize() async {
    try {
      await Hive.initFlutter();

      // Register adapters
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(QuoteModelAdapter());
      }

      // Open boxes
      _quotesBox = await Hive.openBox<QuoteModel>(StorageKeys.quotesBox);
      _favoritesBox = await Hive.openBox<QuoteModel>(StorageKeys.favoritesBox);
    } catch (e) {
      throw CacheException('Gagal menginisialisasi Hive: $e');
    }
  }

  @override
  Future<void> saveQuote(QuoteModel quote) async {
    try {
      await _quotesBox?.put(quote.id, quote);
    } catch (e) {
      throw CacheException('Gagal menyimpan quote: $e');
    }
  }

  @override
  Future<QuoteModel?> getQuote(String id) async {
    try {
      return _quotesBox?.get(id);
    } catch (e) {
      throw CacheException('Gagal mengambil quote: $e');
    }
  }

  @override
  Future<List<QuoteModel>> getAllQuotes() async {
    try {
      return _quotesBox?.values.toList() ?? [];
    } catch (e) {
      throw CacheException('Gagal mengambil semua quote: $e');
    }
  }

  @override
  Future<void> saveQuotes(List<QuoteModel> quotes) async {
    try {
      final Map<String, QuoteModel> quotesMap = {
        for (var quote in quotes) quote.id: quote,
      };
      await _quotesBox?.putAll(quotesMap);
    } catch (e) {
      throw CacheException('Gagal menyimpan quotes: $e');
    }
  }

  @override
  Future<void> toggleFavorite(String quoteId) async {
    try {
      final quote = await getQuote(quoteId);
      if (quote != null) {
        quote.isFavorite = !quote.isFavorite;
        await saveQuote(quote);

        if (quote.isFavorite) {
          await _favoritesBox?.put(quoteId, quote);
        } else {
          await _favoritesBox?.delete(quoteId);
        }
      }
    } catch (e) {
      throw CacheException('Gagal toggle favorite: $e');
    }
  }

  @override
  Future<List<QuoteModel>> getFavorites() async {
    try {
      return _favoritesBox?.values.toList() ?? [];
    } catch (e) {
      throw CacheException('Gagal mengambil favorites: $e');
    }
  }

  @override
  Future<void> clearQuotes() async {
    try {
      await _quotesBox?.clear();
    } catch (e) {
      throw CacheException('Gagal menghapus quotes: $e');
    }
  }

  @override
  Future<void> saveDailyQuote(QuoteModel quote) async {
    try {
      await _quotesBox?.put(StorageKeys.dailyQuoteCache, quote);
    } catch (e) {
      throw CacheException('Gagal menyimpan daily quote: $e');
    }
  }

  @override
  Future<QuoteModel?> getDailyQuote() async {
    try {
      return _quotesBox?.get(StorageKeys.dailyQuoteCache);
    } catch (e) {
      throw CacheException('Gagal mengambil daily quote: $e');
    }
  }
}
