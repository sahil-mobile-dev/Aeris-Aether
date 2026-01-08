import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/location_repository.dart';

class GetCurrentLocation
    implements UseCase<(double lat, double lon), NoParams> {
  final LocationRepository repository;

  GetCurrentLocation(this.repository);

  @override
  Future<Either<Failure, (double lat, double lon)>> call(
    NoParams params,
  ) async {
    return await repository.getCurrentLocation();
  }
}
