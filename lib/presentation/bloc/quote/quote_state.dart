import 'package:equatable/equatable.dart';
import '../../../domain/entities/quote.dart';

abstract class QuoteState extends Equatable {
  const QuoteState();

  @override
  List<Object?> get props => [];
}

class QuoteInitial extends QuoteState {
  const QuoteInitial();
}

class QuoteLoading extends QuoteState {
  const QuoteLoading();
}

class QuoteDailyLoaded extends QuoteState {
  final Quote quote;

  const QuoteDailyLoaded(this.quote);

  @override
  List<Object> get props => [quote];
}

class QuoteHistoryLoaded extends QuoteState {
  final List<Quote> quotes;
  final bool hasReachedMax;
  final int currentPage;
  final String? currentCategory;

  const QuoteHistoryLoaded({
    required this.quotes,
    required this.hasReachedMax,
    required this.currentPage,
    this.currentCategory,
  });

  QuoteHistoryLoaded copyWith({
    List<Quote>? quotes,
    bool? hasReachedMax,
    int? currentPage,
    String? currentCategory,
  }) {
    return QuoteHistoryLoaded(
      quotes: quotes ?? this.quotes,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
      currentCategory: currentCategory ?? this.currentCategory,
    );
  }

  @override
  List<Object?> get props => [quotes, hasReachedMax, currentPage, currentCategory];
}

class QuoteError extends QuoteState {
  final String message;

  const QuoteError(this.message);

  @override
  List<Object> get props => [message];
}
