import 'dart:io';

class NetworkException implements Exception {
  final String message;
  NetworkException(this.message);
}

class ServerException implements Exception {
  final int statusCode;
  final String message;
  ServerException({required this.statusCode, required this.message});
}

class ParseException implements Exception {
  final String message;
  ParseException(this.message);
}

class ExceptionHandler {
  static String getReadableMessage(Object error) {
    if (error is NetworkException) return error.message;
    if (error is SocketException) return 'No internet connection. Check your network and try again.';

    if (error is ServerException) {
      if (error.statusCode >= 500) return 'Server error. Please try again later.';
      if (error.statusCode == 404) return 'Could not find what you were looking for.';
      if (error.statusCode == 401 || error.statusCode == 403) return 'Unauthorized request.';
      return 'Request failed (${error.statusCode}). Please try again.';
    }

    return 'Something went wrong. Please try again.';
  }
}
