import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/scan_result.dart';

class StorageService {
  Future<String> _localPath() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> _localFile(String filename) async {
    final path = await _localPath();
    return File('$path/$filename');
  }

  Future<void> saveScanResult(ScanResult result) async {
    final String filename = 'scan_${result.timestamp.millisecondsSinceEpoch}.json';
    final file = await _localFile(filename);

    final jsonString = jsonEncode(result.toJson());
    await file.writeAsString(jsonString);
  }

  Future<List<ScanResult>> loadScanResults() async {
    final path = await _localPath();
    final dir = Directory(path);
    final List<ScanResult> results = [];

    if (await dir.exists()) {
      final List<FileSystemEntity> files = await dir.list().toList();

      final scanResultFutures = files
          .where((file) => file.path.endsWith('.json') && file.path.contains('scan_'))
          .map((file) async {
        try {
          final File jsonFile = File(file.path);
          final String content = await jsonFile.readAsString();
          final Map<String, dynamic> jsonMap = jsonDecode(content);
          return ScanResult.fromJson(jsonMap);
        } catch (e) {
          return null;
        }
      }).toList();

      final loadedResults = await Future.wait(scanResultFutures);
      results.addAll(loadedResults.whereType<ScanResult>());
    }
    // Sort by timestamp descending
    results.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return results;
  }
}
