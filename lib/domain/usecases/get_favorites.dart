import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../entities/quote.dart';
import '../repositories/quote_repository.dart';

@lazySingleton
class GetFavorites {
  final QuoteRepository repository;

  GetFavorites(this.repository);

  Future<Either<Failure, List<Quote>>> call() async {
    return await repository.getFavorites();
  }
}
