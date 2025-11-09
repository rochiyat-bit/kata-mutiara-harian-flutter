import 'package:equatable/equatable.dart';

abstract class QuoteEvent extends Equatable {
  const QuoteEvent();

  @override
  List<Object?> get props => [];
}

class LoadDailyQuote extends QuoteEvent {
  const LoadDailyQuote();
}

class RefreshDailyQuote extends QuoteEvent {
  const RefreshDailyQuote();
}

class LoadQuoteHistory extends QuoteEvent {
  final String? category;

  const LoadQuoteHistory({this.category});

  @override
  List<Object?> get props => [category];
}

class LoadMoreQuoteHistory extends QuoteEvent {
  const LoadMoreQuoteHistory();
}

class FilterQuotesByCategory extends QuoteEvent {
  final String? category;

  const FilterQuotesByCategory(this.category);

  @override
  List<Object?> get props => [category];
}

class SearchQuotes extends QuoteEvent {
  final String query;

  const SearchQuotes(this.query);

  @override
  List<Object> get props => [query];
}
