import 'package:flutter/material.dart';
import '../models/device.dart';
import '../models/scan_result.dart';
import '../scanner/network_scanner.dart';
import '../scanner/port_scanner.dart';
import '../services/storage_service.dart';
import '../services/export_service.dart';

class ScanProvider with ChangeNotifier {
  final NetworkScanner _networkScanner = NetworkScanner();
  final PortScanner _portScanner = PortScanner();
  final StorageService _storageService = StorageService();
  final ExportService _exportService = ExportService();

  List<Device> _devices = [];
  bool _isScanning = false;
  String _status = "Ready";

  List<Device> get devices => _devices;
  bool get isScanning => _isScanning;
  String get status => _status;

  Future<void> startScan() async {
    _isScanning = true;
    _devices = [];
    _status = "Scanning network...";
    notifyListeners();

    try {
      _networkScanner.scanSubnet().listen((device) {
        _devices.add(device);
        notifyListeners();
      }, onDone: () {
        _isScanning = false;
        _status = "Scan complete. Found ${_devices.length} devices.";
        _saveCurrentScan();
        notifyListeners();
      }, onError: (e) {
        _isScanning = false;
        _status = "Error: $e";
        notifyListeners();
      });
    } catch (e) {
      _isScanning = false;
      _status = "Error starting scan: $e";
      notifyListeners();
    }
  }

  Future<void> scanPorts(Device device) async {
    _status = "Scanning ports for ${device.ip}...";
    notifyListeners();

    // Clear previous ports just in case or keep them? Let's keep and append/update.
    List<int> openPorts = [];

    _portScanner.scanPorts(device.ip).listen((port) {
      openPorts.add(port);
      // Update device in list
      final index = _devices.indexWhere((d) => d.ip == device.ip);
      if (index != -1) {
         _devices[index].openPorts = openPorts;
         notifyListeners();
      }
    }, onDone: () {
      _status = "Port scan complete for ${device.ip}";
      notifyListeners();
    });
  }

  Future<void> _saveCurrentScan() async {
    if (_devices.isEmpty) return;

    final result = ScanResult(
      timestamp: DateTime.now(),
      subnet: await _networkScanner.getSubnetMask() ?? "Unknown",
      devices: _devices,
    );
    await _storageService.saveScanResult(result);
  }

  // Export methods
  Future<void> exportToCsv() async => await _export((r) => _exportService.exportToCsv(r));
  Future<void> exportToJson() async => await _export((r) => _exportService.exportToJson(r));
  Future<void> exportToTxt() async => await _export((r) => _exportService.exportToTxt(r));
  Future<void> exportToPdf() async => await _export((r) => _exportService.exportToPdf(r));
  Future<void> exportToHtml() async => await _export((r) => _exportService.exportToHtml(r));
  Future<void> exportToXls() async => await _export((r) => _exportService.exportToXls(r));

  Future<void> _export(Function(ScanResult) exportFunc) async {
    if (_devices.isEmpty) return;
    final result = ScanResult(
      timestamp: DateTime.now(),
      subnet: "Exported",
      devices: _devices,
    );
    await exportFunc(result);
  }

  Future<void> loadScan(ScanResult result) async {
    _devices = result.devices;
    _status = "Loaded scan from ${result.timestamp}";
    notifyListeners();
  }
}
