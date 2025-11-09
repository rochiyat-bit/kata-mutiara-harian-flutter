import 'package:equatable/equatable.dart';

abstract class FavoritesEvent extends Equatable {
  const FavoritesEvent();

  @override
  List<Object> get props => [];
}

class LoadFavorites extends FavoritesEvent {
  const LoadFavorites();
}

class ToggleFavoriteEvent extends FavoritesEvent {
  final String quoteId;

  const ToggleFavoriteEvent(this.quoteId);

  @override
  List<Object> get props => [quoteId];
}

class RefreshFavorites extends FavoritesEvent {
  const RefreshFavorites();
}
