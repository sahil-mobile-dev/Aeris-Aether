part of 'weather_bloc.dart';

abstract class WeatherEvent extends Equatable {
  const WeatherEvent();

  @override
  List<Object> get props => [];
}

class WeatherRequestedByLocation extends WeatherEvent {}

class WeatherRequestedByCity extends WeatherEvent {
  final String city;
  const WeatherRequestedByCity(this.city);

  @override
  List<Object> get props => [city];
}

class WeatherRequestedByCoords extends WeatherEvent {
  final double lat;
  final double lon;
  final String? cityName;
  const WeatherRequestedByCoords({
    required this.lat,
    required this.lon,
    this.cityName,
  });

  @override
  List<Object> get props => [lat, lon, if (cityName != null) cityName!];
}
