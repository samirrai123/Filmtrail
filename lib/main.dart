// main.dart - COMPLETE FILE
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/movie_provider.dart';
import 'providers/auth_provider.dart';
import 'services/database_service.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/movie_detail_screen.dart';
import 'screens/favorites_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const FilmTrailApp());
}

class FilmTrailApp extends StatelessWidget {
  const FilmTrailApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MovieProvider()),
        ChangeNotifierProvider(create: (_) => DatabaseService()),
      ],
      child: MaterialApp(
        title: 'Film Trail',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        initialRoute: '/home',
        routes: {
          '/login': (context) => const LoginScreen(),
          '/signup': (context) => const SignupScreen(),
          '/home': (context) => const HomeScreen(),
          '/search': (context) => const SearchScreen(),
          '/favorites': (context) => const FavoritesScreen(),
          '/movie-detail': (context) {
            final movieId = ModalRoute.of(context)!.settings.arguments as int;
            return MovieDetailScreen(movieId: movieId);
          },
        },
      ),
    );
  }
}