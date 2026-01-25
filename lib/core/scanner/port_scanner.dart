import 'dart:async';
import 'dart:io';

class PortScanner {
  // Common ports
  static const List<int> commonPorts = [
    21, 22, 23, 25, 53, 80, 110, 135, 139, 143,
    443, 445, 993, 995, 1723, 3306, 3389, 5900, 8080
  ];

  Stream<int> scanPorts(String ip, {List<int>? ports}) async* {
    final targetPorts = ports ?? commonPorts;

    for (final port in targetPorts) {
      if (await _isPortOpen(ip, port)) {
        yield port;
      }
    }
  }

  Future<bool> _isPortOpen(String ip, int port) async {
    try {
      final socket = await Socket.connect(ip, port, timeout: const Duration(milliseconds: 500));
      socket.destroy();
      return true;
    } catch (e) {
      return false;
    }
  }
}
