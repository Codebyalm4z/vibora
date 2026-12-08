import 'dart:io';

/// Returns `true` when [error] is a `dart:io` socket, TLS, or HTTP failure.
bool isNetworkIoException(Object error) {
  return error is SocketException ||
      error is HandshakeException ||
      error is HttpException;
}
