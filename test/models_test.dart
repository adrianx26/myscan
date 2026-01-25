import 'package:flutter_test/flutter_test.dart';
import 'package:netscan/core/models/device.dart';

void main() {
  group('Device Model', () {
    test('should be created with default values', () {
      final device = Device(ip: '192.168.1.1');
      expect(device.ip, '192.168.1.1');
      expect(device.isOnline, true);
      expect(device.openPorts, isEmpty);
    });

    test('should serialize to JSON', () {
      final device = Device(
        ip: '192.168.1.1',
        hostname: 'router',
        openPorts: [80, 443],
      );

      final json = device.toJson();
      expect(json['ip'], '192.168.1.1');
      expect(json['hostname'], 'router');
      expect(json['openPorts'], [80, 443]);
    });

    test('should deserialize from JSON', () {
      final json = {
        'ip': '192.168.1.100',
        'isOnline': true,
        'openPorts': [22]
      };

      final device = Device.fromJson(json);
      expect(device.ip, '192.168.1.100');
      expect(device.openPorts, [22]);
    });
  });
}
