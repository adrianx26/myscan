import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../models/scan_result.dart';

class ExportService {

  Future<void> exportToCsv(ScanResult result) async {
    final List<List<dynamic>> rows = [];
    // Header
    rows.add(["IP", "Hostname", "MAC", "Vendor", "Online", "Open Ports"]);

    for (var device in result.devices) {
      rows.add([
        device.ip,
        device.hostname ?? '',
        device.mac ?? '',
        device.vendor ?? '',
        device.isOnline ? 'Yes' : 'No',
        device.openPorts.join(', ')
      ]);
    }

    String csvData = const ListToCsvConverter().convert(rows);
    await _saveFile(csvData.codeUnits, 'scan_result.csv');
  }

  Future<void> exportToJson(ScanResult result) async {
    final jsonString = jsonEncode(result.toJson());
    await _saveFile(jsonString.codeUnits, 'scan_result.json');
  }

  Future<void> exportToTxt(ScanResult result) async {
     StringBuffer sb = StringBuffer();
     sb.writeln("Scan Result - ${result.timestamp}");
     sb.writeln("Subnet: ${result.subnet}");
     sb.writeln("------------------------------------------------");
     for(var device in result.devices) {
       sb.writeln("IP: ${device.ip}");
       if(device.hostname != null) sb.writeln("Hostname: ${device.hostname}");
       if(device.mac != null) sb.writeln("MAC: ${device.mac}");
       sb.writeln("Ports: ${device.openPorts.join(', ')}");
       sb.writeln("------------------------------------------------");
     }
     await _saveFile(sb.toString().codeUnits, 'scan_result.txt');
  }

  Future<void> exportToHtml(ScanResult result) async {
    StringBuffer sb = StringBuffer();
    sb.writeln("<html><body>");
    sb.writeln("<h1>Scan Result</h1>");
    sb.writeln("<p>Date: ${result.timestamp}</p>");
    sb.writeln("<p>Subnet: ${result.subnet}</p>");
    sb.writeln("<table border='1'>");
    sb.writeln("<tr><th>IP</th><th>Hostname</th><th>Ports</th></tr>");
    for(var device in result.devices) {
       sb.writeln("<tr>");
       sb.writeln("<td>${device.ip}</td>");
       sb.writeln("<td>${device.hostname ?? ''}</td>");
       sb.writeln("<td>${device.openPorts.join(', ')}</td>");
       sb.writeln("</tr>");
    }
    sb.writeln("</table></body></html>");
    await _saveFile(sb.toString().codeUnits, 'scan_result.html');
  }

  Future<void> exportToXls(ScanResult result) async {
    var excel = Excel.createExcel();
    Sheet sheet = excel['Sheet1'];

    sheet.appendRow([TextCellValue('IP'), TextCellValue('Hostname'), TextCellValue('MAC'), TextCellValue('Ports')]);

    for(var device in result.devices) {
      sheet.appendRow([
        TextCellValue(device.ip),
        TextCellValue(device.hostname ?? ''),
        TextCellValue(device.mac ?? ''),
        TextCellValue(device.openPorts.join(', '))
      ]);
    }

    var fileBytes = excel.save();
    if (fileBytes != null) {
      await _saveFile(fileBytes, 'scan_result.xlsx');
    }
  }

  Future<void> exportToPdf(ScanResult result) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            children: [
              pw.Text("Scan Result", style: pw.TextStyle(fontSize: 24)),
              pw.Text("Date: ${result.timestamp}"),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                context: context,
                data: <List<String>>[
                  <String>['IP', 'Hostname', 'Ports'],
                  ...result.devices.map(
                    (d) => [d.ip, d.hostname ?? '', d.openPorts.join(', ')]
                  )
                ],
              ),
            ],
          );
        },
      ),
    );

    await _saveFile(await pdf.save(), 'scan_result.pdf');
  }

  Future<void> _saveFile(List<int> bytes, String fileName) async {
    if (Platform.isAndroid || Platform.isIOS) {
      // Use Share Plus for mobile
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(bytes);
      await Share.shareXFiles([XFile(file.path)], text: 'Scan Result Export');
    } else {
      // Use FilePicker for Desktop
      String? outputFile = await FilePicker.platform.saveFile(
        dialogTitle: 'Please select an output file:',
        fileName: fileName,
      );

      if (outputFile != null) {
        final file = File(outputFile);
        await file.writeAsBytes(bytes);
      }
    }
  }
}
