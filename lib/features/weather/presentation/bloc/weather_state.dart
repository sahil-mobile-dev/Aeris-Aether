part of 'weather_bloc.dart';

abstract class WeatherState extends Equatable {
  const WeatherState();

  @override
  List<Object> get props => [];
}

class WeatherInitial extends WeatherState {}

class WeatherLoading extends WeatherState {}

class WeatherLoaded extends WeatherState {
  final Weather weather;
  final Forecast forecast;

  const WeatherLoaded({required this.weather, required this.forecast});

  @override
  List<Object> get props => [weather, forecast];
}

class WeatherError extends WeatherState {
  final String message;
  final ErrorType errorType;

  const WeatherError(this.message, {this.errorType = ErrorType.unknown});

  @override
  List<Object> get props => [message, errorType];
}
