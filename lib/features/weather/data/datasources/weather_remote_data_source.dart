import 'package:dio/dio.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../../../../core/error/exceptions.dart';
import 'open_meteo_mapper.dart';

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
    try {
      final response = await dio.get(
        'https://api.openweathermap.org/data/2.5/weather',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'appid': apiKey,
          'units': 'metric',
        },
      );
      return WeatherModel.fromJson(response.data, provider: 'OpenWeatherMap');
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError) {
        return _fetchWeatherFromOpenMeteo(lat, lon);
      }
      throw ServerException(e.message ?? "Server Error");
    } catch (e) {
      return _fetchWeatherFromOpenMeteo(lat, lon);
    }
  }

  @override
  Future<WeatherModel> getWeatherByCity(String city) async {
    try {
      final response = await dio.get(
        'https://api.openweathermap.org/data/2.5/weather',
        queryParameters: {'q': city, 'appid': apiKey, 'units': 'metric'},
      );
      return WeatherModel.fromJson(response.data, provider: 'OpenWeatherMap');
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError) {
        // Since Open-Meteo requires coordinates, we'd normally geocode here.
        // For simplicity, we'll throw a specific error if city search fails since fallback requires coords.
        throw ServerException(
          "City search failed and fallback requires coordinates. Try picking from the map!",
        );
      }
      throw ServerException(e.message ?? "Server Error");
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<ForecastModel> getForecastByCoords(double lat, double lon) async {
    try {
      final response = await dio.get(
        'https://api.openweathermap.org/data/2.5/forecast',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'appid': apiKey,
          'units': 'metric',
        },
      );
      return ForecastModel.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError) {
        return _fetchForecastFromOpenMeteo(lat, lon);
      }
      throw ServerException(e.message ?? "Server Error");
    } catch (e) {
      return _fetchForecastFromOpenMeteo(lat, lon);
    }
  }

  Future<WeatherModel> _fetchWeatherFromOpenMeteo(
    double lat,
    double lon,
  ) async {
    try {
      final response = await dio.get(
        'https://api.open-meteo.com/v1/forecast',
        queryParameters: {
          'latitude': lat,
          'longitude': lon,
          'current':
              'temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,pressure_msl,wind_speed_10m,visibility',
          'timezone': 'auto',
        },
      );

      final current = response.data['current'];
      final weatherCode = current['weather_code'] as int;
      final isDay = current['is_day'] == 1;

      return WeatherModel(
        cityName: "Open-Meteo Display",
        mainCondition: OpenMeteoMapper.getWeatherCondition(weatherCode),
        description: OpenMeteoMapper.getDescription(weatherCode),
        temperature: (current['temperature_2m'] as num).toDouble(),
        feelsLike: (current['apparent_temperature'] as num).toDouble(),
        tempMin: (current['temperature_2m'] as num)
            .toDouble(), // Not in current
        tempMax: (current['temperature_2m'] as num)
            .toDouble(), // Not in current
        pressure: (current['pressure_msl'] as num).round(),
        humidity: (current['relative_humidity_2m'] as num).round(),
        windSpeed: (current['wind_speed_10m'] as num).toDouble(),
        latitude: lat,
        longitude: lon,
        iconCode: OpenMeteoMapper.getIconCode(weatherCode, isDay),
        dateTime: DateTime.parse(current['time']),
        provider: 'Open-Meteo',
        visibility: (current['visibility'] as num).round(),
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.receiveTimeout) {
        throw NetworkException();
      }
      throw ServerException("Weather service currently unavailable");
    } catch (e) {
      throw ServerException("We couldn't retrieve weather details");
    }
  }

  Future<ForecastModel> _fetchForecastFromOpenMeteo(
    double lat,
    double lon,
  ) async {
    try {
      final response = await dio.get(
        'https://api.open-meteo.com/v1/forecast',
        queryParameters: {
          'latitude': lat,
          'longitude': lon,
          'hourly':
              'temperature_2m,weather_code,is_day,pressure_msl,relative_humidity_2m,wind_speed_10m,apparent_temperature,visibility',
          'timezone': 'auto',
          'forecast_days': 5,
        },
      );

      final hourly = response.data['hourly'];
      final times = hourly['time'] as List;
      final temps = hourly['temperature_2m'] as List;
      final codes = hourly['weather_code'] as List;
      final isDayList = hourly['is_day'] as List;
      final pressures = hourly['pressure_msl'] as List;
      final humidities = hourly['relative_humidity_2m'] as List;
      final winds = hourly['wind_speed_10m'] as List;
      final feels = hourly['apparent_temperature'] as List;
      final visibilities = hourly['visibility'] as List;

      List<WeatherModel> forecastList = [];

      // Open-Meteo returns 24*5 = 120 points. We'll take every 3rd point to match OWM's 3-hour freq
      for (int i = 0; i < times.length; i += 3) {
        final code = codes[i] as int;
        final isDay = isDayList[i] == 1;

        forecastList.add(
          WeatherModel(
            cityName: "Open-Meteo",
            mainCondition: OpenMeteoMapper.getWeatherCondition(code),
            description: OpenMeteoMapper.getDescription(code),
            temperature: (temps[i] as num).toDouble(),
            feelsLike: (feels[i] as num).toDouble(),
            tempMin: (temps[i] as num).toDouble(),
            tempMax: (temps[i] as num).toDouble(),
            pressure: (pressures[i] as num).round(),
            humidity: (humidities[i] as num).round(),
            windSpeed: (winds[i] as num).toDouble(),
            latitude: lat,
            longitude: lon,
            iconCode: OpenMeteoMapper.getIconCode(code, isDay),
            dateTime: DateTime.parse(times[i]),
            provider: 'Open-Meteo',
            visibility: (visibilities[i] as num).round(),
          ),
        );
      }

      return ForecastModel(cityName: "Open-Meteo", list: forecastList);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.receiveTimeout) {
        throw NetworkException();
      }
      throw ServerException("Forecast service currently unavailable");
    } catch (e) {
      throw ServerException("We couldn't retrieve the forecast");
    }
  }
}
