import 'package:aeris_aether/features/weather/domain/entities/weather.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:aeris_aether/features/weather/domain/entities/forecast.dart';
import 'package:aeris_aether/features/weather/domain/usecases/get_weather_by_coords.dart';
import 'package:aeris_aether/features/weather/domain/usecases/get_weather_by_city.dart';
import 'package:aeris_aether/features/weather/domain/usecases/get_forecast_by_coords.dart';
import 'package:aeris_aether/features/weather/domain/usecases/get_current_location.dart';
import 'package:aeris_aether/core/usecases/usecase.dart';
import 'package:aeris_aether/core/utils/logger.dart';
import 'package:aeris_aether/core/error/failures.dart';
import 'package:aeris_aether/core/error/error_types.dart';

import 'package:aeris_aether/core/services/analytics_service.dart';
import 'package:aeris_aether/core/services/home_widget_service.dart';

part 'weather_event.dart';
part 'weather_state.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  final GetWeatherByCoords getWeatherByCoords;
  final GetWeatherByCity getWeatherByCity;
  final GetForecastByCoords getForecastByCoords;
  final GetCurrentLocation getCurrentLocation;
  final AnalyticsService analyticsService;
  final HomeWidgetService homeWidgetService;

  WeatherBloc({
    required this.getWeatherByCoords,
    required this.getWeatherByCity,
    required this.getForecastByCoords,
    required this.getCurrentLocation,
    required this.analyticsService,
    required this.homeWidgetService,
  }) : super(WeatherInitial()) {
    on<WeatherRequestedByLocation>(_onWeatherRequestedByLocation);
    on<WeatherRequestedByCity>(_onWeatherRequestedByCity);
    on<WeatherRequestedByCoords>(_onWeatherRequestedByCoords);
  }

  Future<void> _onWeatherRequestedByCoords(
    WeatherRequestedByCoords event,
    Emitter<WeatherState> emit,
  ) async {
    emit(WeatherLoading());
    final weatherResult = await getWeatherByCoords(
      CoordsParams(lat: event.lat, lon: event.lon),
    );
    final forecastResult = await getForecastByCoords(
      CoordsParams(lat: event.lat, lon: event.lon),
    );

    weatherResult.fold(
      (failure) {
        talker.error('Weather (Coords) Error: ${failure.message}');
        analyticsService.trackWeatherFetch(
          city: 'Unknown (Coords)',
          provider: 'Unknown',
          isSuccess: false,
          error: failure.message,
        );
        emit(
          WeatherError(failure.message, errorType: _mapFailureToType(failure)),
        );
      },
      (weather) {
        // Fallback to Mapbox city name if API returns empty name
        final displayWeather =
            (weather.cityName.isEmpty &&
                event.cityName != null &&
                event.cityName!.isNotEmpty)
            ? weather.copyWith(cityName: event.cityName)
            : weather;

        analyticsService.trackWeatherFetch(
          city: displayWeather.cityName,
          provider: displayWeather.provider,
          isSuccess: true,
        );
        forecastResult.fold(
          (failure) {
            talker.error('Forecast (Coords) Error: ${failure.message}');
            emit(
              WeatherError(
                failure.message,
                errorType: _mapFailureToType(failure),
              ),
            );
          },
          (forecast) {
            _updateWidget(displayWeather, forecast);
            emit(WeatherLoaded(weather: displayWeather, forecast: forecast));
          },
        );
      },
    );
  }

  Future<void> _onWeatherRequestedByLocation(
    WeatherRequestedByLocation event,
    Emitter<WeatherState> emit,
  ) async {
    emit(WeatherLoading());
    final locationResult = await getCurrentLocation(NoParams());

    await locationResult.fold(
      (failure) async {
        talker.error('Location Error: ${failure.message}');
        emit(
          WeatherError(failure.message, errorType: _mapFailureToType(failure)),
        );
      },
      (coords) async {
        final weatherResult = await getWeatherByCoords(
          CoordsParams(lat: coords.$1, lon: coords.$2),
        );
        final forecastResult = await getForecastByCoords(
          CoordsParams(lat: coords.$1, lon: coords.$2),
        );

        weatherResult.fold(
          (failure) {
            talker.error('Weather Error: ${failure.message}');
            analyticsService.trackWeatherFetch(
              city: 'Current Location',
              provider: 'Unknown',
              isSuccess: false,
              error: failure.message,
            );
            emit(
              WeatherError(
                failure.message,
                errorType: _mapFailureToType(failure),
              ),
            );
          },
          (weather) {
            analyticsService.trackWeatherFetch(
              city: weather.cityName,
              provider: weather.provider,
              isSuccess: true,
            );
            forecastResult.fold(
              (failure) {
                talker.error('Forecast Error: ${failure.message}');
                emit(
                  WeatherError(
                    failure.message,
                    errorType: _mapFailureToType(failure),
                  ),
                );
              },
              (forecast) {
                _updateWidget(weather, forecast);
                emit(WeatherLoaded(weather: weather, forecast: forecast));
              },
            );
          },
        );
      },
    );
  }

  Future<void> _onWeatherRequestedByCity(
    WeatherRequestedByCity event,
    Emitter<WeatherState> emit,
  ) async {
    emit(WeatherLoading());
    final weatherResult = await getWeatherByCity(event.city);

    await weatherResult.fold(
      (failure) async {
        analyticsService.trackWeatherFetch(
          city: event.city,
          provider: 'Unknown',
          isSuccess: false,
          error: failure.message,
        );
        emit(
          WeatherError(failure.message, errorType: _mapFailureToType(failure)),
        );
      },
      (weather) async {
        analyticsService.trackWeatherFetch(
          city: weather.cityName,
          provider: weather.provider,
          isSuccess: true,
        );
        // Since we need forecast as well, and OpenWeatherMap city search might
        // return different coords than what we'd get otherwise,
        // we'll use the coords from the weather result to get the forecast.
        final forecastResult = await getForecastByCoords(
          CoordsParams(lat: weather.latitude, lon: weather.longitude),
        );

        forecastResult.fold(
          (failure) {
            talker.error('Forecast Error: ${failure.message}');
            emit(
              WeatherError(
                failure.message,
                errorType: _mapFailureToType(failure),
              ),
            );
          },
          (forecast) {
            _updateWidget(weather, forecast);
            emit(WeatherLoaded(weather: weather, forecast: forecast));
          },
        );
      },
    );
  }

  ErrorType _mapFailureToType(Failure failure) {
    if (failure is NetworkFailure) return ErrorType.network;
    if (failure is PermissionFailure) return ErrorType.permission;
    if (failure is LocationFailure) return ErrorType.location;
    if (failure is ServerFailure) return ErrorType.server;
    return ErrorType.unknown;
  }

  void _updateWidget(Weather weather, Forecast forecast) {
    homeWidgetService.updateWidget(weather: weather, forecast: forecast);
  }
}
