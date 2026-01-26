import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/models/scan_result.dart';
import '../../core/providers/scan_provider.dart';
import '../../core/services/storage_service.dart';
import 'package:intl/intl.dart';

class ScanHistoryDialog extends StatefulWidget {
  const ScanHistoryDialog({super.key});

  @override
  State<ScanHistoryDialog> createState() => _ScanHistoryDialogState();
}

class _ScanHistoryDialogState extends State<ScanHistoryDialog> {
  final StorageService _storageService = StorageService();
  late Future<List<ScanResult>> _filesFuture;

  @override
  void initState() {
    super.initState();
    _filesFuture = _storageService.loadScanResults();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Scan History"),
      content: SizedBox(
        width: double.maxFinite,
        child: FutureBuilder<List<ScanResult>>(
          future: _filesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Text("Error: ${snapshot.error}");
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Text("No saved scans found.");
            }

            return ListView.builder(
              shrinkWrap: true,
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final result = snapshot.data![index];
                final dateStr = DateFormat.yMMMd().add_jm().format(result.timestamp);

                return ListTile(
                  leading: const Icon(Icons.history),
                  title: Text(dateStr),
                  subtitle: Text("${result.devices.length} devices • ${result.subnet}"),
                  onTap: () {
                    Provider.of<ScanProvider>(context, listen: false).loadScan(result);
                    Navigator.of(context).pop();
                  },
                );
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Close"),
        ),
      ],
    );
  }
}
