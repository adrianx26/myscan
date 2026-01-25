import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../../core/providers/scan_provider.dart';
import '../widgets/device_list_tile.dart';
import '../widgets/scan_history_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    await [
      Permission.location,
      Permission.nearbyWifiDevices, // For newer Android
    ].request();
  }

  @override
  Widget build(BuildContext context) {
    final scanProvider = Provider.of<ScanProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('NetScan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
               showDialog(context: context, builder: (_) => const ScanHistoryDialog());
            },
            tooltip: "Saved Scans",
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.download),
            onSelected: (value) {
              switch (value) {
                case 'csv': scanProvider.exportToCsv(); break;
                case 'json': scanProvider.exportToJson(); break;
                case 'txt': scanProvider.exportToTxt(); break;
                case 'pdf': scanProvider.exportToPdf(); break;
                case 'html': scanProvider.exportToHtml(); break;
                case 'xls': scanProvider.exportToXls(); break;
              }
            },
            itemBuilder: (BuildContext context) {
              return {'csv', 'json', 'txt', 'pdf', 'html', 'xls'}.map((String choice) {
                return PopupMenuItem<String>(
                  value: choice,
                  child: Text(choice.toUpperCase()),
                );
              }).toList();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Status Bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8.0),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Text(
              scanProvider.status,
              style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer),
              textAlign: TextAlign.center,
            ),
          ),
          if (scanProvider.isScanning)
            const LinearProgressIndicator(),

          // List
          Expanded(
            child: ListView.builder(
              itemCount: scanProvider.devices.length,
              itemBuilder: (context, index) {
                final device = scanProvider.devices[index];
                return DeviceListTile(device: device);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: scanProvider.isScanning
            ? null
            : () => scanProvider.startScan(),
        icon: Icon(scanProvider.isScanning ? Icons.stop : Icons.radar),
        label: Text(scanProvider.isScanning ? 'Scanning...' : 'Scan Network'),
      ),
    );
  }
}
