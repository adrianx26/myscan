import 'package:json_annotation/json_annotation.dart';
import 'device.dart';

part 'scan_result.g.dart';

@JsonSerializable(explicitToJson: true)
class ScanResult {
  final DateTime timestamp;
  final String subnet;
  final List<Device> devices;

  ScanResult({
    required this.timestamp,
    required this.subnet,
    required this.devices,
  });

  factory ScanResult.fromJson(Map<String, dynamic> json) => _$ScanResultFromJson(json);
  Map<String, dynamic> toJson() => _$ScanResultToJson(this);
}
