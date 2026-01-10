import 'package:equatable/equatable.dart';

class Weather extends Equatable {
  final String cityName;
  final String mainCondition;
  final String description;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int pressure;
  final int humidity;
  final double windSpeed;
  final int visibility;
  final double latitude;
  final double longitude;
  final String iconCode;
  final DateTime dateTime;
  final String provider; // 'OpenWeatherMap' or 'Open-Meteo'

  const Weather({
    required this.cityName,
    required this.mainCondition,
    required this.description,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.pressure,
    required this.humidity,
    required this.windSpeed,
    required this.visibility,
    required this.latitude,
    required this.longitude,
    required this.iconCode,
    required this.dateTime,
    required this.provider,
  });

  Weather copyWith({
    String? cityName,
    String? mainCondition,
    String? description,
    double? temperature,
    double? feelsLike,
    double? tempMin,
    double? tempMax,
    int? pressure,
    int? humidity,
    double? windSpeed,
    int? visibility,
    double? latitude,
    double? longitude,
    String? iconCode,
    DateTime? dateTime,
    String? provider,
  }) {
    return Weather(
      cityName: cityName ?? this.cityName,
      mainCondition: mainCondition ?? this.mainCondition,
      description: description ?? this.description,
      temperature: temperature ?? this.temperature,
      feelsLike: feelsLike ?? this.feelsLike,
      tempMin: tempMin ?? this.tempMin,
      tempMax: tempMax ?? this.tempMax,
      pressure: pressure ?? this.pressure,
      humidity: humidity ?? this.humidity,
      windSpeed: windSpeed ?? this.windSpeed,
      visibility: visibility ?? this.visibility,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      iconCode: iconCode ?? this.iconCode,
      dateTime: dateTime ?? this.dateTime,
      provider: provider ?? this.provider,
    );
  }

  @override
  List<Object?> get props => [
    cityName,
    mainCondition,
    description,
    temperature,
    feelsLike,
    tempMin,
    tempMax,
    pressure,
    humidity,
    windSpeed,
    visibility,
    latitude,
    longitude,
    iconCode,
    dateTime,
    provider,
  ];
}
