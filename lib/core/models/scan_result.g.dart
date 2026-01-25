// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scan_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ScanResult _$ScanResultFromJson(Map<String, dynamic> json) => ScanResult(
  timestamp: DateTime.parse(json['timestamp'] as String),
  subnet: json['subnet'] as String,
  devices: (json['devices'] as List<dynamic>)
      .map((e) => Device.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ScanResultToJson(ScanResult instance) =>
    <String, dynamic>{
      'timestamp': instance.timestamp.toIso8601String(),
      'subnet': instance.subnet,
      'devices': instance.devices.map((e) => e.toJson()).toList(),
    };
