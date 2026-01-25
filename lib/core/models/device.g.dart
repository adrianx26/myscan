// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Device _$DeviceFromJson(Map<String, dynamic> json) => Device(
  ip: json['ip'] as String,
  hostname: json['hostname'] as String?,
  mac: json['mac'] as String?,
  vendor: json['vendor'] as String?,
  isOnline: json['isOnline'] as bool? ?? true,
  openPorts: (json['openPorts'] as List<dynamic>?)
      ?.map((e) => (e as num).toInt())
      .toList(),
);

Map<String, dynamic> _$DeviceToJson(Device instance) => <String, dynamic>{
  'ip': instance.ip,
  'hostname': instance.hostname,
  'mac': instance.mac,
  'vendor': instance.vendor,
  'isOnline': instance.isOnline,
  'openPorts': instance.openPorts,
};
