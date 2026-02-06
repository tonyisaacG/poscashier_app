import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:excel/excel.dart' as excel;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'file_storage_helper.dart';

class ExportService {
  static final ExportService _instance = ExportService._internal();
  factory ExportService() => _instance;
  ExportService._internal();

  // Export data to CSV file
  Future<File> exportToCsv(
    List<Map<String, dynamic>> data, 
    List<String> headers, 
    String fileName,
  ) async {
    try {
      // Create CSV content
      String csvContent = '${headers.join(',')}\n';
      
      for (var row in data) {
        final values = headers.map((header) {
          // Handle special characters and wrap in quotes
          final value = '${row[header] ?? ''}';
          return '"${value.replaceAll('"', '""')}"';
        }).toList();
        csvContent += '${values.join(',')}\n';
      }

      // Get directory for saving the file (in Download/PosCashier/Exports)
      final file = await FileStorageHelper.createExportFile(fileName, 'csv');
      
      // Write to file
      await file.writeAsString(csvContent, flush: true);
      return file;
    } catch (e) {
      throw Exception('Failed to export to CSV: $e');
    }
  }

  // Export data to Excel file
  Future<File> exportToExcel(
    List<Map<String, dynamic>> data, 
    List<String> headers, 
    String fileName,
  ) async {
    try {
      // Create Excel
      final excelFile = excel.Excel.createExcel();
      final sheet = excelFile['Sheet1'];

      // Add headers
      sheet.appendRow(headers.map((e) => excel.TextCellValue(e)).toList());

      // Add data rows
      for (var row in data) {
        final rowData = <excel.CellValue>[];
        for (var header in headers) {
          final value = row[header];
          if (value == null) {
            rowData.add(excel.TextCellValue(''));
          } else if (value is num) {
            rowData.add(excel.DoubleCellValue(value.toDouble()));
          } else if (value is DateTime) {
            // Format DateTime as string in ISO format
            rowData.add(excel.TextCellValue(value.toIso8601String()));
          } else if (value is bool) {
            rowData.add(excel.BoolCellValue(value));
          } else {
            rowData.add(excel.TextCellValue(value.toString()));
          }
        }
        sheet.appendRow(rowData);
      }

      // Save file (in Download/PosCashier/Exports)
      final file = await FileStorageHelper.createExportFile(fileName, 'xlsx');
      await file.writeAsBytes(excelFile.encode()!);
      
      return file;
    } catch (e) {
      throw Exception('Failed to export to Excel: $e');
    }
  }

  // Export data to PDF file
  Future<File> exportToPdf(
    List<Map<String, dynamic>> data, 
    List<String> headers, 
    String title, 
    String fileName,
  ) async {
    try {
      final pdf = pw.Document();
      
      // Add a page with the data
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (context) {
            return [
              // Title
              pw.Header(
                level: 0,
                child: pw.Text(
                  title,
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.SizedBox(height: 20),
              
              // Table
              pw.Table.fromTextArray(
                headers: headers,
                data: data.map((row) {
                  return headers.map((header) => '${row[header] ?? ''}').toList();
                }).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: pw.BoxDecoration(
                  border: pw.TableBorder.all(color: PdfColors.grey300),
                ),
                cellAlignment: pw.Alignment.centerLeft,
                cellStyle: const pw.TextStyle(fontSize: 10),
                cellPadding: const pw.EdgeInsets.all(4),
              ),
              
              // Footer
              pw.Container(
                alignment: pw.Alignment.centerRight,
                margin: const pw.EdgeInsets.only(top: 20),
                child: pw.Text(
                  'تم إنشاء التقرير في: ${DateTime.now().toString()}',
                  style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
                ),
              ),
            ];
          },
        ),
      );

      // Save the PDF file
      // Save file (in Download/PosCashier/Exports)
      final file = await FileStorageHelper.createExportFile(fileName, 'pdf');
      await file.writeAsBytes(await pdf.save());
      
      return file;
    } catch (e) {
      throw Exception('Failed to export to PDF: $e');
    }
  }

  // Share file using platform share dialog
  static Future<void> shareFile(File file, {String? subject, String? text}) async {
    try {
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: subject,
        text: text,
      );
    } catch (e) {
      throw Exception('Failed to share file: $e');
    }
  }

  // Get a list of available export formats
  static List<ExportFormat> getAvailableFormats() {
    return ExportFormat.values.toList();
  }
}

enum ExportFormat {
  csv('CSV', 'ملف نصي (CSV)'),
  excel('Excel', 'إكسل (XLSX)'),
  pdf('PDF', 'ملف PDF');

  final String name;
  final String displayName;
  
  const ExportFormat(this.name, this.displayName);

  String get extension => name.toLowerCase();
}
