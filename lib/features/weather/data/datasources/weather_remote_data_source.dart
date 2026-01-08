import 'package:dio/dio.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../../../../core/error/exceptions.dart';

abstract class WeatherRemoteDataSource {
  Future<WeatherModel> getWeatherByCoords(double lat, double lon);
  Future<WeatherModel> getWeatherByCity(String city);
  Future<ForecastModel> getForecastByCoords(double lat, double lon);
}

class WeatherRemoteDataSourceImpl implements WeatherRemoteDataSource {
  final Dio dio;
  final String apiKey;

  WeatherRemoteDataSourceImpl({required this.dio, required this.apiKey});

  @override
  Future<WeatherModel> getWeatherByCoords(double lat, double lon) async {
    final response = await dio.get(
      'https://api.openweathermap.org/data/2.5/weather',
      queryParameters: {
        'lat': lat,
        'lon': lon,
        'appid': apiKey,
        'units': 'metric',
      },
    );

    if (response.statusCode == 200) {
      return WeatherModel.fromJson(response.data);
    } else {
      throw ServerException();
    }
  }

  @override
  Future<WeatherModel> getWeatherByCity(String city) async {
    final response = await dio.get(
      'https://api.openweathermap.org/data/2.5/weather',
      queryParameters: {'q': city, 'appid': apiKey, 'units': 'metric'},
    );

    if (response.statusCode == 200) {
      return WeatherModel.fromJson(response.data);
    } else {
      throw ServerException();
    }
  }

  @override
  Future<ForecastModel> getForecastByCoords(double lat, double lon) async {
    final response = await dio.get(
      'https://api.openweathermap.org/data/2.5/forecast',
      queryParameters: {
        'lat': lat,
        'lon': lon,
        'appid': apiKey,
        'units': 'metric',
      },
    );

    if (response.statusCode == 200) {
      return ForecastModel.fromJson(response.data);
    } else {
      throw ServerException();
    }
  }
}
