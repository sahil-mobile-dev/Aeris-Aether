import 'package:fpdart/fpdart.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/forecast.dart';
import '../../domain/entities/weather.dart';
import '../../domain/repositories/weather_repository.dart';
import '../datasources/weather_remote_data_source.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  final WeatherRemoteDataSource remoteDataSource;

  WeatherRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, Weather>> getWeatherByCoords(
    double lat,
    double lon,
  ) async {
    try {
      final remoteWeather = await remoteDataSource.getWeatherByCoords(lat, lon);
      return Right(remoteWeather);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Weather>> getWeatherByCity(String city) async {
    try {
      final remoteWeather = await remoteDataSource.getWeatherByCity(city);
      return Right(remoteWeather);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Forecast>> getForecastByCoords(
    double lat,
    double lon,
  ) async {
    try {
      final remoteForecast = await remoteDataSource.getForecastByCoords(
        lat,
        lon,
      );
      return Right(remoteForecast);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
