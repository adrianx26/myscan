import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/models/device.dart';
import '../../core/providers/scan_provider.dart';

class DeviceListTile extends StatelessWidget {
  final Device device;

  const DeviceListTile({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: device.isOnline ? Colors.green.shade100 : Colors.grey.shade200,
          child: Icon(
            Icons.computer,
            color: device.isOnline ? Colors.green : Colors.grey
          ),
        ),
        title: Text(device.ip, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (device.hostname != null) Text(device.hostname!),
            if (device.mac != null) Text(device.mac!, style: const TextStyle(fontSize: 12)),
            if (device.vendor != null) Text(device.vendor!, style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.security),
          tooltip: "Scan Ports",
          onPressed: () {
            Provider.of<ScanProvider>(context, listen: false).scanPorts(device);
          },
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Open Ports:", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                device.openPorts.isEmpty
                    ? const Text("No open ports found (or not scanned yet).")
                    : Wrap(
                        spacing: 8.0,
                        children: device.openPorts.map((port) => Chip(
                          label: Text(port.toString()),
                          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        )).toList(),
                      ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
