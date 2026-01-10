import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'features/weather/data/datasources/location_local_data_source.dart';
import 'features/weather/data/datasources/weather_remote_data_source.dart';
import 'features/weather/data/repositories/location_repository_impl.dart';
import 'features/weather/data/repositories/weather_repository_impl.dart';
import 'features/weather/domain/repositories/location_repository.dart';
import 'features/weather/domain/repositories/weather_repository.dart';
import 'features/weather/domain/usecases/get_current_location.dart';
import 'features/weather/domain/usecases/get_forecast_by_coords.dart';
import 'features/weather/domain/usecases/get_weather_by_city.dart';
import 'features/weather/domain/usecases/get_weather_by_coords.dart';
import 'features/weather/presentation/bloc/weather_bloc.dart';
import 'core/utils/logger.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'core/services/analytics_service.dart';
import 'core/services/user_service.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! Core Services
  sl.registerLazySingleton(
    () => AnalyticsService(
      mixpanel: sl.isRegistered<Mixpanel>() ? sl<Mixpanel>() : null,
      crashlytics: kIsWeb ? null : sl(),
      deviceInfo: sl(),
    ),
  );

  sl.registerLazySingleton(
    () => UserService(firestore: sl(), deviceInfo: sl()),
  );

  //! Features - Weather
  // Bloc
  sl.registerFactory(
    () => WeatherBloc(
      getWeatherByCoords: sl(),
      getWeatherByCity: sl(),
      getForecastByCoords: sl(),
      getCurrentLocation: sl(),
      analyticsService: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetWeatherByCoords(sl()));
  sl.registerLazySingleton(() => GetWeatherByCity(sl()));
  sl.registerLazySingleton(() => GetForecastByCoords(sl()));
  sl.registerLazySingleton(() => GetCurrentLocation(sl()));

  // Repository
  sl.registerLazySingleton<WeatherRepository>(
    () => WeatherRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<LocationRepository>(
    () => LocationRepositoryImpl(localDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton<WeatherRemoteDataSource>(
    () => WeatherRemoteDataSourceImpl(
      dio: sl(),
      apiKey: (dotenv.isInitialized)
          ? (dotenv.env['OPENWEATHER_API_KEY'] ?? '')
          : '',
    ),
  );
  sl.registerLazySingleton<LocationLocalDataSource>(
    () => LocationLocalDataSourceImpl(),
  );

  //! External
  sl.registerLazySingleton(() => DeviceInfoPlugin());
  if (!kIsWeb) {
    sl.registerLazySingleton(() => FirebaseCrashlytics.instance);
  }
  sl.registerLazySingleton(() => FirebaseFirestore.instance);

  sl.registerLazySingleton(() {
    final dio = Dio();
    dio.interceptors.add(
      TalkerDioLogger(
        talker: talker,
        settings: const TalkerDioLoggerSettings(
          printResponseData: false,
          printRequestData: false,
        ),
      ),
    );
    return dio;
  });
}
