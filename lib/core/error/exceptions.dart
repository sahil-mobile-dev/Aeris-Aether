class ServerException implements Exception {
  final String message;
  ServerException([this.message = 'An error occurred on the server']);
}

class CacheException implements Exception {}

class LocationException implements Exception {
  final String message;
  LocationException(this.message);
}

class NetworkException implements Exception {
  final String message;
  NetworkException([this.message = 'No internet connection']);
}

class PermissionException implements Exception {
  final String message;
  PermissionException([this.message = 'Location permission is required']);
}
