import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../repositories/quote_repository.dart';

@lazySingleton
class ToggleFavorite {
  final QuoteRepository repository;

  ToggleFavorite(this.repository);

  Future<Either<Failure, void>> call(FavoriteParams params) async {
    return await repository.toggleFavorite(params.quoteId);
  }
}

class FavoriteParams extends Equatable {
  final String quoteId;

  const FavoriteParams(this.quoteId);

  @override
  List<Object> get props => [quoteId];
}
