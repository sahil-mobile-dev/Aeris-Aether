import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/forecast.dart';
import '../repositories/weather_repository.dart';
import 'get_weather_by_coords.dart';

class GetForecastByCoords implements UseCase<Forecast, CoordsParams> {
  final WeatherRepository repository;

  GetForecastByCoords(this.repository);

  @override
  Future<Either<Failure, Forecast>> call(CoordsParams params) async {
    return await repository.getForecastByCoords(params.lat, params.lon);
  }
}
