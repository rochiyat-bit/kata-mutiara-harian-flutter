import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../entities/quote.dart';
import '../repositories/quote_repository.dart';

@lazySingleton
class GetQuoteHistory {
  final QuoteRepository repository;

  GetQuoteHistory(this.repository);

  Future<Either<Failure, List<Quote>>> call(HistoryParams params) async {
    return await repository.getQuoteHistory(
      page: params.page,
      limit: params.limit,
      category: params.category,
    );
  }
}

class HistoryParams extends Equatable {
  final int page;
  final int limit;
  final String? category;

  const HistoryParams({
    required this.page,
    required this.limit,
    this.category,
  });

  @override
  List<Object?> get props => [page, limit, category];
}
