import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'injection_container.dart' as di;
import 'core/network/router.dart';
import 'features/weather/presentation/bloc/weather_bloc.dart';
import 'core/utils/logger.dart';
import 'core/utils/bloc_observer.dart';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/services/analytics_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Crashlytics
  FlutterError.onError = (errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  // Set BLoC observer
  Bloc.observer = AppBlocObserver();

  // Initialize Dotenv
  try {
    await dotenv.load(fileName: "assets/.env");
  } catch (e) {
    talker.warning("Warning: .env file not found or failed to load: $e");
  }

  // Initialize Mixpanel (Wait for it since DI might need it)
  Mixpanel? mixpanel;
  if (!kIsWeb) {
    try {
      mixpanel = await Mixpanel.init(
        dotenv.get('MIXPANEL_TOKEN', fallback: ''),
        trackAutomaticEvents: true,
      );
      // Register it in sl so AnalyticsService can pick it up
      di.sl.registerSingleton<Mixpanel>(mixpanel);
    } catch (e) {
      talker.error("Failed to init Mixpanel", e);
    }
  }

  // Initialize DI
  await di.init();

  // Initialize Analytics Service (Identifying user, tracking launch)
  await di.sl<AnalyticsService>().init();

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
