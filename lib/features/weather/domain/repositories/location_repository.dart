import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';

abstract class LocationRepository {
  Future<Either<Failure, (double lat, double lon)>> getCurrentLocation();
  Future<Either<Failure, bool>> checkPermission();
  Future<Either<Failure, bool>> requestPermission();
}
