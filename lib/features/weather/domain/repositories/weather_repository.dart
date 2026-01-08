import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/weather.dart';
import '../entities/forecast.dart';

abstract class WeatherRepository {
  Future<Either<Failure, Weather>> getWeatherByCoords(double lat, double lon);
  Future<Either<Failure, Weather>> getWeatherByCity(String city);
  Future<Either<Failure, Forecast>> getForecastByCoords(double lat, double lon);
}
