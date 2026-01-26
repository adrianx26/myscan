import 'package:json_annotation/json_annotation.dart';

part 'device.g.dart';

@JsonSerializable()
class Device {
  final String ip;
  String? hostname;
  String? mac;
  String? vendor;
  bool isOnline;
  List<int> openPorts;

  Device({
    required this.ip,
    this.hostname,
    this.mac,
    this.vendor,
    this.isOnline = true,
    List<int>? openPorts,
  }) : openPorts = openPorts ?? [];

  factory Device.fromJson(Map<String, dynamic> json) => _$DeviceFromJson(json);
  Map<String, dynamic> toJson() => _$DeviceToJson(this);
}
