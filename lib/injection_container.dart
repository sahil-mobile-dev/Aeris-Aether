import 'package:get_it/get_it.dart';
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

final sl = GetIt.instance;

Future<void> init() async {
  //! Features - Weather
  // Bloc
  sl.registerFactory(
    () => WeatherBloc(
      getWeatherByCoords: sl(),
      getWeatherByCity: sl(),
      getForecastByCoords: sl(),
      getCurrentLocation: sl(),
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
