import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/snackbar_helper.dart';
import '../../bloc/favorites/favorites_bloc.dart';
import '../../bloc/favorites/favorites_event.dart';
import '../../bloc/favorites/favorites_state.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_indicator.dart';
import '../detail/quote_detail_page.dart';
import 'widgets/favorite_item.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  void _loadFavorites() {
    context.read<FavoritesBloc>().add(const LoadFavorites());
  }

  void _navigateToDetail(BuildContext context, String quoteId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuoteDetailPage(quoteId: quoteId),
      ),
    ).then((_) {
      // Reload favorites when returning from detail page
      _loadFavorites();
    });
  }

  Future<void> _shareQuote(String content, String? author) async {
    final shareText = AppConstants.getShareText(content, author);

    try {
      await Share.share(shareText);
    } catch (e) {
      if (mounted) {
        SnackBarHelper.showError(context, 'Gagal membagikan quote');
      }
    }
  }

  void _removeFavorite(String quoteId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Favorit'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus quote ini dari favorit?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<FavoritesBloc>().add(ToggleFavoriteEvent(quoteId));
              SnackBarHelper.showSuccess(
                context,
                'Quote dihapus dari favorit',
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Quote Favorit',
      ),
      body: BlocBuilder<FavoritesBloc, FavoritesState>(
        builder: (context, state) {
          if (state is FavoritesLoading) {
            return const LoadingIndicator(
              message: 'Memuat favorit...',
            );
          }

          if (state is FavoritesLoaded) {
            if (state.favorites.isEmpty) {
              return const EmptyState(
                message: 'Belum ada quote favorit',
                description:
                    'Tandai quote sebagai favorit untuk melihatnya di sini',
                icon: Icons.favorite_border,
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                _loadFavorites();
                await Future.delayed(const Duration(seconds: 1));
              },
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: state.favorites.length,
                itemBuilder: (context, index) {
                  final quote = state.favorites[index];

                  return FavoriteItem(
                    quote: quote,
                    onTap: () => _navigateToDetail(context, quote.id),
                    onShare: () => _shareQuote(quote.content, quote.author),
                    onRemove: () => _removeFavorite(quote.id),
                  );
                },
              ),
            );
          }

          if (state is FavoritesError) {
            return ErrorView(
              message: state.message,
              onRetry: _loadFavorites,
            );
          }

          return const EmptyState(
            message: 'Belum ada favorit',
          );
        },
      ),
    );
  }
}
