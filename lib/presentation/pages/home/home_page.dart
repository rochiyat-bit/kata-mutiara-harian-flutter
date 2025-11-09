import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/snackbar_helper.dart';
import '../../../domain/usecases/increment_analytics.dart';
import '../../../injection.dart';
import '../../bloc/favorites/favorites_bloc.dart';
import '../../bloc/favorites/favorites_event.dart';
import '../../bloc/quote/quote_bloc.dart';
import '../../bloc/quote/quote_event.dart';
import '../../bloc/quote/quote_state.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/error_view.dart';
import '../favorites/favorites_page.dart';
import '../history/history_page.dart';
import '../settings/settings_page.dart';
import 'widgets/action_buttons.dart';
import 'widgets/quote_card.dart';
import 'widgets/quote_shimmer.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const _HomeContent(),
    const HistoryPage(),
    const FavoritesPage(),
    const SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}

class _HomeContent extends StatefulWidget {
  const _HomeContent();

  @override
  State<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<_HomeContent> {
  @override
  void initState() {
    super.initState();
    _loadDailyQuote();
  }

  void _loadDailyQuote() {
    context.read<QuoteBloc>().add(const LoadDailyQuote());
  }

  void _refreshQuote() {
    context.read<QuoteBloc>().add(const RefreshDailyQuote());
  }

  Future<void> _shareQuote(String content, String? author) async {
    final shareText = AppConstants.getShareText(content, author);

    try {
      await Share.share(shareText);
      // Increment share analytics
      if (context.read<QuoteBloc>().state is QuoteDailyLoaded) {
        final quote = (context.read<QuoteBloc>().state as QuoteDailyLoaded).quote;
        getIt<IncrementShare>().call(AnalyticsParams(quote.id));
      }
    } catch (e) {
      if (mounted) {
        SnackBarHelper.showError(context, 'Gagal membagikan quote');
      }
    }
  }

  void _toggleFavorite(String quoteId) {
    context.read<FavoritesBloc>().add(ToggleFavoriteEvent(quoteId));
    SnackBarHelper.showSuccess(context, 'Status favorit diperbarui');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Quote Hari Ini',
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _refreshQuote();
          await Future.delayed(const Duration(seconds: 1));
        },
        child: BlocBuilder<QuoteBloc, QuoteState>(
          builder: (context, state) {
            if (state is QuoteLoading) {
              return const SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                child: QuoteShimmer(),
              );
            }

            if (state is QuoteDailyLoaded) {
              // Increment view analytics
              getIt<IncrementView>().call(AnalyticsParams(state.quote.id));

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    QuoteCard(quote: state.quote),
                    ActionButtons(
                      onShare: () => _shareQuote(
                        state.quote.content,
                        state.quote.author,
                      ),
                      onFavorite: () => _toggleFavorite(state.quote.id),
                      onRefresh: _refreshQuote,
                      isFavorite: state.quote.isFavorite,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              );
            }

            if (state is QuoteError) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height - 200,
                  child: ErrorView(
                    message: state.message,
                    onRetry: _loadDailyQuote,
                  ),
                ),
              );
            }

            return const Center(child: Text('Selamat datang!'));
          },
        ),
      ),
    );
  }
}
