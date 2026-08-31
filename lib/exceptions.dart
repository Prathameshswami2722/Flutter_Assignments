/// Custom exception representing network and API communication errors
class NetworkException implements Exception {
  final String message;
  final int? statusCode;

  NetworkException(this.message, {this.statusCode});

  @override
  String toString() => 'NetworkException [Status ${statusCode ?? "N/A"}]: $message';
}

/// Helper function demonstrating the `Never` return type in Dart null safety
Never raiseNetworkError(String message, {int? statusCode}) {
  throw NetworkException(message, statusCode: statusCode);
}
