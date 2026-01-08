class ServerException implements Exception {
  final String message;
  ServerException([this.message = 'An error occurred on the server']);
}

class CacheException implements Exception {}

class LocationException implements Exception {
  final String message;
  LocationException(this.message);
}
