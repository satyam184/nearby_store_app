class NetworkException implements Exception {
  final String message;

  const NetworkException(this.message);

  @override
  String toString() => message;
}

class NoInternetException extends NetworkException {
  const NoInternetException()
    : super('No internet connection. Showing saved data if available.');
}

class ServerException extends NetworkException {
  final int statusCode;

  const ServerException({required this.statusCode, required String message})
    : super(message);
}
