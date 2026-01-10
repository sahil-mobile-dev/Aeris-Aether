import 'package:fpdart/fpdart.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/location_local_data_source.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationLocalDataSource localDataSource;

  LocationRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, (double lat, double lon)>> getCurrentLocation() async {
    try {
      final location = await localDataSource.getCurrentLocation();
      return Right(location);
    } on PermissionException catch (e) {
      return Left(PermissionFailure(e.message));
    } on LocationException catch (e) {
      return Left(LocationFailure(e.message));
    } catch (e) {
      return const Left(LocationFailure("We couldn't determine your location"));
    }
  }

  @override
  Future<Either<Failure, bool>> checkPermission() async {
    try {
      final hasPermission = await localDataSource.checkPermission();
      return Right(hasPermission);
    } catch (e) {
      return Left(PermissionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> requestPermission() async {
    try {
      final hasPermission = await localDataSource.requestPermission();
      return Right(hasPermission);
    } catch (e) {
      return Left(PermissionFailure(e.toString()));
    }
  }
}
