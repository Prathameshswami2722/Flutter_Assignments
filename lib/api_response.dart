/// Sealed class hierarchy for representing asynchronous API responses
sealed class ApiResponse<T> {}

/// Successful response carrying parsed payload
class ApiSuccess<T> extends ApiResponse<T> {
  final T data;
  final int statusCode;

  ApiSuccess(this.data, {this.statusCode = 200});
}

/// Failed response with error message and optional HTTP status code
class ApiFailure<T> extends ApiResponse<T> {
  final String errorMessage;
  final int? statusCode;

  ApiFailure(this.errorMessage, {this.statusCode});
}

/// Empty response representing 404 or missing resource
class ApiNotFound<T> extends ApiResponse<T> {
  final String message;

  ApiNotFound({this.message = 'Requested resource not found.'});
}
