import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/quote.dart';
import '../../../domain/usecases/get_daily_quote.dart';
import '../../../domain/usecases/get_quote_history.dart';
import 'quote_event.dart';
import 'quote_state.dart';

@injectable
class QuoteBloc extends Bloc<QuoteEvent, QuoteState> {
  final GetDailyQuote getDailyQuote;
  final GetQuoteHistory getQuoteHistory;

  int _currentPage = AppConstants.initialPage;
  String? _currentCategory;
  List<Quote> _allQuotes = [];

  QuoteBloc({
    required this.getDailyQuote,
    required this.getQuoteHistory,
  }) : super(const QuoteInitial()) {
    on<LoadDailyQuote>(_onLoadDailyQuote);
    on<RefreshDailyQuote>(_onRefreshDailyQuote);
    on<LoadQuoteHistory>(_onLoadQuoteHistory);
    on<LoadMoreQuoteHistory>(_onLoadMoreQuoteHistory);
    on<FilterQuotesByCategory>(_onFilterQuotesByCategory);
    on<SearchQuotes>(_onSearchQuotes);
  }

  Future<void> _onLoadDailyQuote(
    LoadDailyQuote event,
    Emitter<QuoteState> emit,
  ) async {
    emit(const QuoteLoading());

    final result = await getDailyQuote();

    result.fold(
      (failure) => emit(QuoteError(failure.message)),
      (quote) => emit(QuoteDailyLoaded(quote)),
    );
  }

  Future<void> _onRefreshDailyQuote(
    RefreshDailyQuote event,
    Emitter<QuoteState> emit,
  ) async {
    // Keep the current state while refreshing
    final result = await getDailyQuote();

    result.fold(
      (failure) => emit(QuoteError(failure.message)),
      (quote) => emit(QuoteDailyLoaded(quote)),
    );
  }

  Future<void> _onLoadQuoteHistory(
    LoadQuoteHistory event,
    Emitter<QuoteState> emit,
  ) async {
    emit(const QuoteLoading());

    _currentPage = AppConstants.initialPage;
    _currentCategory = event.category;
    _allQuotes = [];

    final result = await getQuoteHistory(
      HistoryParams(
        page: _currentPage,
        limit: AppConstants.pageSize,
        category: _currentCategory,
      ),
    );

    result.fold(
      (failure) => emit(QuoteError(failure.message)),
      (quotes) {
        _allQuotes = quotes;
        emit(QuoteHistoryLoaded(
          quotes: quotes,
          hasReachedMax: quotes.length < AppConstants.pageSize,
          currentPage: _currentPage,
          currentCategory: _currentCategory,
        ));
      },
    );
  }

  Future<void> _onLoadMoreQuoteHistory(
    LoadMoreQuoteHistory event,
    Emitter<QuoteState> emit,
  ) async {
    if (state is QuoteHistoryLoaded) {
      final currentState = state as QuoteHistoryLoaded;

      if (currentState.hasReachedMax) return;

      _currentPage++;

      final result = await getQuoteHistory(
        HistoryParams(
          page: _currentPage,
          limit: AppConstants.pageSize,
          category: _currentCategory,
        ),
      );

      result.fold(
        (failure) {
          // Keep the current state on error, just don't load more
          _currentPage--;
        },
        (quotes) {
          _allQuotes.addAll(quotes);
          emit(currentState.copyWith(
            quotes: List.from(_allQuotes),
            hasReachedMax: quotes.length < AppConstants.pageSize,
            currentPage: _currentPage,
          ));
        },
      );
    }
  }

  Future<void> _onFilterQuotesByCategory(
    FilterQuotesByCategory event,
    Emitter<QuoteState> emit,
  ) async {
    emit(const QuoteLoading());

    _currentPage = AppConstants.initialPage;
    _currentCategory = event.category;
    _allQuotes = [];

    final result = await getQuoteHistory(
      HistoryParams(
        page: _currentPage,
        limit: AppConstants.pageSize,
        category: _currentCategory == 'All' ? null : _currentCategory,
      ),
    );

    result.fold(
      (failure) => emit(QuoteError(failure.message)),
      (quotes) {
        _allQuotes = quotes;
        emit(QuoteHistoryLoaded(
          quotes: quotes,
          hasReachedMax: quotes.length < AppConstants.pageSize,
          currentPage: _currentPage,
          currentCategory: _currentCategory,
        ));
      },
    );
  }

  Future<void> _onSearchQuotes(
    SearchQuotes event,
    Emitter<QuoteState> emit,
  ) async {
    if (state is QuoteHistoryLoaded) {
      final currentState = state as QuoteHistoryLoaded;

      if (event.query.isEmpty) {
        emit(currentState);
        return;
      }

      final filteredQuotes = _allQuotes.where((quote) {
        final contentMatch =
            quote.content.toLowerCase().contains(event.query.toLowerCase());
        final authorMatch = quote.author != null &&
            quote.author!.toLowerCase().contains(event.query.toLowerCase());
        return contentMatch || authorMatch;
      }).toList();

      emit(QuoteHistoryLoaded(
        quotes: filteredQuotes,
        hasReachedMax: true,
        currentPage: currentState.currentPage,
        currentCategory: currentState.currentCategory,
      ));
    }
  }
}
