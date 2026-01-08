import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'injection_container.dart' as di;
import 'core/network/router.dart';
import 'features/weather/presentation/bloc/weather_bloc.dart';
import 'core/utils/logger.dart';
import 'core/utils/bloc_observer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set BLoC observer
  Bloc.observer = AppBlocObserver();

  // Initialize Dotenv
  try {
    await dotenv.load(fileName: "assets/.env");
  } catch (e) {
    talker.warning("Warning: .env file not found or failed to load: $e");
    talker.info("Please ensure a .env file exists in the project root.");
  }

  // Initialize DI
  await di.init();

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di.sl<WeatherBloc>(),
      child: MaterialApp.router(
        title: 'Aeris Aether',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1A1C1E),
            brightness: Brightness.dark,
          ),
          textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
        ),
        routerConfig: AppRouter.router,
      ),
    );
  }
}
