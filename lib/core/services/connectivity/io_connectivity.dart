import 'dart:io';

class ConnectivityService {
  Future<bool> get isConnected async {
    try {
      final result = await InternetAddress.lookup('www.google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      // Do not block API calls just because the device cannot resolve Google.
      // Local emulator builds can still reach the backend through 10.0.2.2.
      return true;
    }
  }
}
