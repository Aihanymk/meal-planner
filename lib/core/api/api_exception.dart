sealed class ApiException implements Exception {
  const ApiException();

  String get message;

  @override
  String toString() => '$runtimeType: $message';
}

final class NoConnectionException extends ApiException {
  const NoConnectionException();

  @override
  String get message => 'No connection. Check your network and try again.';
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException();

  @override
  String get message =>
      'Wrong username or password, or the session has expired.';
}

final class NotFoundException extends ApiException {
  const NotFoundException();

  @override
  String get message =>
      'It was deleted or never existed. Go back and try again.';
}

final class ClientErrorException extends ApiException {
  const ClientErrorException(this.status);

  final int status;

  @override
  String get message => 'The server rejected the request ($status).';
}

final class ServerException extends ApiException {
  const ServerException(this.status);

  final int status;

  @override
  String get message => 'Server error ($status). Try again in a moment.';
}

final class BadResponseException extends ApiException {
  const BadResponseException(this.detail);

  final String detail;

  @override
  String get message => 'The server sent data the app could not read.';

  @override
  String toString() => 'BadResponseException: $detail';
}
