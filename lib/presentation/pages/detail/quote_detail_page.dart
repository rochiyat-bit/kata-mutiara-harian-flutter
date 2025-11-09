import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/snackbar_helper.dart';
import '../../../domain/entities/quote.dart';
import '../../bloc/favorites/favorites_bloc.dart';
import '../../bloc/favorites/favorites_event.dart';
import '../../bloc/quote/quote_bloc.dart';
import '../../bloc/quote/quote_state.dart';

class QuoteDetailPage extends StatelessWidget {
  final String quoteId;

  const QuoteDetailPage({
    super.key,
    required this.quoteId,
  });

  Quote? _getQuoteById(BuildContext context, String id) {
    final state = context.read<QuoteBloc>().state;

    if (state is QuoteDailyLoaded && state.quote.id == id) {
      return state.quote;
    }

    if (state is QuoteHistoryLoaded) {
      try {
        return state.quotes.firstWhere((q) => q.id == id);
      } catch (_) {
        return null;
      }
    }

    return null;
  }

  Future<void> _shareQuote(BuildContext context, Quote quote) async {
    final shareText = AppConstants.getShareText(quote.content, quote.author);

    try {
      await Share.share(shareText);
    } catch (e) {
      if (context.mounted) {
        SnackBarHelper.showError(context, 'Gagal membagikan quote');
      }
    }
  }

  void _toggleFavorite(BuildContext context, String id) {
    context.read<FavoritesBloc>().add(ToggleFavoriteEvent(id));
    SnackBarHelper.showSuccess(context, 'Status favorit diperbarui');
  }

  @override
  Widget build(BuildContext context) {
    final quote = _getQuoteById(context, quoteId);

    if (quote == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: const Center(
          child: Text('Quote tidak ditemukan'),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          // Background
          if (quote.imageUrl != null)
            CachedNetworkImage(
              imageUrl: quote.imageUrl!,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: AppColors.primaryGradient,
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: AppColors.primaryGradient,
                  ),
                ),
              ),
            )
          else
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: AppColors.primaryGradient,
                ),
              ),
            ),

          // Dark overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.3),
                  Colors.black.withOpacity(0.7),
                ],
              ),
            ),
          ),

          // Content
          SafeArea(
            child: Column(
              children: [
                // App Bar
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.share, color: Colors.white),
                            onPressed: () => _shareQuote(context, quote),
                          ),
                          IconButton(
                            icon: Icon(
                              quote.isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: quote.isFavorite
                                  ? AppColors.error
                                  : Colors.white,
                            ),
                            onPressed: () => _toggleFavorite(context, quote.id),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Quote Content
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Category Badge
                          if (quote.category != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accent.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Text(
                                quote.category!.toUpperCase(),
                                style: TextStyles.quoteCategory.copyWith(
                                  color: AppColors.textPrimary,
                                  fontSize: 14,
                                ),
                              ),
                            ),

                          const SizedBox(height: 48),

                          // Quote Icon
                          Icon(
                            Icons.format_quote,
                            size: 64,
                            color: AppColors.textWhite.withOpacity(0.3),
                          ),

                          const SizedBox(height: 24),

                          // Quote Content
                          Text(
                            quote.content,
                            style: TextStyles.quoteContentLarge.copyWith(
                              color: AppColors.textWhite,
                              fontSize: 28,
                              height: 1.6,
                              shadows: [
                                Shadow(
                                  blurRadius: 15,
                                  color: Colors.black.withOpacity(0.6),
                                  offset: const Offset(2, 2),
                                ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: 32),

                          // Author
                          if (quote.author != null)
                            Text(
                              '- ${quote.author}',
                              style: TextStyles.quoteAuthorLarge.copyWith(
                                color: AppColors.textWhite,
                                fontSize: 20,
                                shadows: [
                                  Shadow(
                                    blurRadius: 15,
                                    color: Colors.black.withOpacity(0.6),
                                    offset: const Offset(1, 1),
                                  ),
                                ],
                              ),
                              textAlign: TextAlign.center,
                            ),

                          const SizedBox(height: 32),

                          // Date
                          Text(
                            DateFormatter.formatFullDate(quote.publishedAt),
                            style: TextStyles.bodyMedium.copyWith(
                              color: AppColors.textWhite.withOpacity(0.8),
                            ),
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: 16),

                          // Stats
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _StatItem(
                                icon: Icons.visibility_outlined,
                                count: quote.viewCount,
                              ),
                              const SizedBox(width: 24),
                              _StatItem(
                                icon: Icons.share_outlined,
                                count: quote.shareCount,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final int count;

  const _StatItem({
    required this.icon,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: AppColors.textWhite.withOpacity(0.8),
        ),
        const SizedBox(width: 6),
        Text(
          count.toString(),
          style: TextStyles.bodyMedium.copyWith(
            color: AppColors.textWhite.withOpacity(0.8),
          ),
        ),
      ],
    );
  }
}
