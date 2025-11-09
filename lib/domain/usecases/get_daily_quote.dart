import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../entities/quote.dart';
import '../repositories/quote_repository.dart';

@lazySingleton
class GetDailyQuote {
  final QuoteRepository repository;

  GetDailyQuote(this.repository);

  Future<Either<Failure, Quote>> call() async {
    return await repository.getDailyQuote();
  }
}
