import 'dart:async';
import 'dart:io';
import 'package:dart_ping/dart_ping.dart';
import 'package:network_info_plus/network_info_plus.dart';
import '../models/device.dart';

class NetworkScanner {
  final NetworkInfo _networkInfo = NetworkInfo();

  Future<String?> getDeviceIp() async {
    return await _networkInfo.getWifiIP();
  }

  Future<String?> getSubnetMask() async {
    return await _networkInfo.getWifiSubmask();
  }

  Stream<Device> scanSubnet() async* {
    final String? ip = await getDeviceIp();
    final String? subnet = await getSubnetMask();

    if (ip == null || subnet == null) {
      // Fallback or error
      yield* const Stream.empty();
      return;
    }

    final String subnetPrefix = ip.substring(0, ip.lastIndexOf('.'));

    // Scan typical /24 range
    for (int i = 1; i < 255; i++) {
      final String targetIp = '$subnetPrefix.$i';

      // Don't scan self (optional, but good for context) or maybe scan self too.
      // We will ping.
      final Ping ping = Ping(targetIp, count: 1, timeout: 1);

      try {
         await for (final PingData data in ping.stream) {
           if (data.response != null) {
             yield Device(ip: targetIp, isOnline: true);
           }
         }
      } catch (e) {
        // Ping failed or permission denied
        // Fallback: Try connect to port 80 or 443 quickly?
        if (await _checkConnection(targetIp, 80) || await _checkConnection(targetIp, 443)) {
           yield Device(ip: targetIp, isOnline: true);
        }
      }
    }
  }

  Future<bool> _checkConnection(String ip, int port) async {
    try {
      final socket = await Socket.connect(ip, port, timeout: const Duration(milliseconds: 200));
      socket.destroy();
      return true;
    } catch (e) {
      return false;
    }
  }
}
