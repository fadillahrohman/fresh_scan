class ServerException implements Exception {
  final String message;
  const ServerException([this.message = "A server error occurred"]);
}

/// Thrown when reading or writing data stored on the device fails.
class CacheException implements Exception {
  final String message;
  const CacheException([this.message = "Failed to access local storage"]);
}
