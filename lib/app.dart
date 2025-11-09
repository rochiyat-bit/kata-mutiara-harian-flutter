import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'injection.dart';
import 'presentation/bloc/favorites/favorites_bloc.dart';
import 'presentation/bloc/quote/quote_bloc.dart';
import 'presentation/bloc/settings/settings_bloc.dart';
import 'presentation/pages/home/home_page.dart';
import 'presentation/pages/splash/splash_page.dart';
import 'services/navigation_service.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => getIt<QuoteBloc>(),
        ),
        BlocProvider(
          create: (context) => getIt<FavoritesBloc>(),
        ),
        BlocProvider(
          create: (context) => getIt<SettingsBloc>(),
        ),
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          ThemeMode themeMode = ThemeMode.system;

          if (state is SettingsLoaded) {
            switch (state.themeMode) {
              case 'light':
                themeMode = ThemeMode.light;
                break;
              case 'dark':
                themeMode = ThemeMode.dark;
                break;
              default:
                themeMode = ThemeMode.system;
            }
          }

          return MaterialApp(
            title: 'Kata Mutiara Harian',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            navigatorKey: getIt<NavigationService>().navigatorKey,
            initialRoute: '/',
            routes: {
              '/': (context) => const SplashPage(),
              '/home': (context) => const HomePage(),
            },
          );
        },
      ),
    );
  }
}
