import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:weather_aura/features/weather/presentation/pages/weather_page.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const WeatherPage()),
    ],
    errorBuilder: (context, state) =>
        const Scaffold(body: Center(child: Text('Page not found'))),
  );
}
