import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/weather.dart';
import '../repositories/weather_repository.dart';

class GetWeatherByCoords implements UseCase<Weather, CoordsParams> {
  final WeatherRepository repository;

  GetWeatherByCoords(this.repository);

  @override
  Future<Either<Failure, Weather>> call(CoordsParams params) async {
    return await repository.getWeatherByCoords(params.lat, params.lon);
  }
}

class CoordsParams {
  final double lat;
  final double lon;

  CoordsParams({required this.lat, required this.lon});
}
