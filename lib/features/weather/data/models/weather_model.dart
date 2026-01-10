import '../../domain/entities/weather.dart';

class WeatherModel extends Weather {
  const WeatherModel({
    required super.cityName,
    required super.mainCondition,
    required super.description,
    required super.temperature,
    required super.feelsLike,
    required super.tempMin,
    required super.tempMax,
    required super.pressure,
    required super.humidity,
    required super.windSpeed,
    required super.visibility,
    required super.latitude,
    required super.longitude,
    required super.iconCode,
    required super.dateTime,
    required super.provider,
  });

  factory WeatherModel.fromJson(
    Map<String, dynamic> json, {
    String provider = 'OpenWeatherMap',
  }) {
    return WeatherModel(
      cityName: json['name'] ?? '',
      mainCondition: json['weather'][0]['main'],
      description: json['weather'][0]['description'],
      temperature: (json['main']['temp'] as num).toDouble(),
      feelsLike: (json['main']['feels_like'] as num).toDouble(),
      tempMin: (json['main']['temp_min'] as num).toDouble(),
      tempMax: (json['main']['temp_max'] as num).toDouble(),
      pressure: json['main']['pressure'],
      humidity: json['main']['humidity'],
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      visibility: json['visibility'] ?? 10000,
      latitude: (json['coord']['lat'] as num).toDouble(),
      longitude: (json['coord']['lon'] as num).toDouble(),
      iconCode: json['weather'][0]['icon'],
      dateTime: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
      provider: provider,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': cityName,
      'weather': [
        {'main': mainCondition, 'description': description, 'icon': iconCode},
      ],
      'main': {
        'temp': temperature,
        'feels_like': feelsLike,
        'temp_min': tempMin,
        'temp_max': tempMax,
        'pressure': pressure,
        'humidity': humidity,
      },
      'wind': {'speed': windSpeed},
      'visibility': visibility,
      'coord': {'lat': latitude, 'lon': longitude},
      'dt': dateTime.millisecondsSinceEpoch ~/ 1000,
      'provider': provider,
    };
  }
}
