import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../bloc/favorites/favorites_bloc.dart';
import '../../bloc/favorites/favorites_event.dart';
import '../../bloc/quote/quote_bloc.dart';
import '../../bloc/quote/quote_event.dart';
import '../../bloc/quote/quote_state.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_indicator.dart';
import '../detail/quote_detail_page.dart';
import 'widgets/history_item.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final ScrollController _scrollController = ScrollController();
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _loadHistory();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadHistory() {
    context.read<QuoteBloc>().add(LoadQuoteHistory(category: _selectedCategory));
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<QuoteBloc>().add(const LoadMoreQuoteHistory());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  void _filterByCategory(String? category) {
    setState(() {
      _selectedCategory = category;
    });
    context.read<QuoteBloc>().add(FilterQuotesByCategory(category));
  }

  void _navigateToDetail(BuildContext context, String quoteId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuoteDetailPage(quoteId: quoteId),
      ),
    );
  }

  void _toggleFavorite(String quoteId) {
    context.read<FavoritesBloc>().add(ToggleFavoriteEvent(quoteId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Riwayat Quote',
      ),
      body: Column(
        children: [
          // Category Filter
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: AppConstants.categories.length,
              itemBuilder: (context, index) {
                final category = AppConstants.categories[index];
                final isSelected = _selectedCategory == category ||
                    (_selectedCategory == null && category == 'All');

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      _filterByCategory(category == 'All' ? null : category);
                    },
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyles.labelMedium.copyWith(
                      color: isSelected ? AppColors.textWhite : null,
                    ),
                  ),
                );
              },
            ),
          ),

          const Divider(height: 1),

          // Quote List
          Expanded(
            child: BlocBuilder<QuoteBloc, QuoteState>(
              builder: (context, state) {
                if (state is QuoteLoading) {
                  return const LoadingIndicator(
                    message: 'Memuat riwayat...',
                  );
                }

                if (state is QuoteHistoryLoaded) {
                  if (state.quotes.isEmpty) {
                    return const EmptyState(
                      message: 'Belum ada riwayat quote',
                      description: 'Quote yang Anda lihat akan muncul di sini',
                      icon: Icons.history,
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      _loadHistory();
                      await Future.delayed(const Duration(seconds: 1));
                    },
                    child: ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: state.hasReachedMax
                          ? state.quotes.length
                          : state.quotes.length + 1,
                      itemBuilder: (context, index) {
                        if (index >= state.quotes.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        final quote = state.quotes[index];

                        return HistoryItem(
                          quote: quote,
                          onTap: () => _navigateToDetail(context, quote.id),
                          onFavorite: () => _toggleFavorite(quote.id),
                        );
                      },
                    ),
                  );
                }

                if (state is QuoteError) {
                  return ErrorView(
                    message: state.message,
                    onRetry: _loadHistory,
                  );
                }

                return const EmptyState(
                  message: 'Belum ada riwayat',
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
