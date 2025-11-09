import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../repositories/quote_repository.dart';

@lazySingleton
class IncrementView {
  final QuoteRepository repository;

  IncrementView(this.repository);

  Future<Either<Failure, void>> call(AnalyticsParams params) async {
    return await repository.incrementView(params.quoteId);
  }
}

@lazySingleton
class IncrementShare {
  final QuoteRepository repository;

  IncrementShare(this.repository);

  Future<Either<Failure, void>> call(AnalyticsParams params) async {
    return await repository.incrementShare(params.quoteId);
  }
}

class AnalyticsParams extends Equatable {
  final String quoteId;

  const AnalyticsParams(this.quoteId);

  @override
  List<Object> get props => [quoteId];
}
