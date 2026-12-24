import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import 'package:lean_bmi_calc/core/utils/bmi_calculator.dart';
import 'package:lean_bmi_calc/models/bmi_record.dart';

/// Service handling PNG card sharing and PDF report generation for BMI records.
abstract final class BmiExportService {
  /// Captures the widget referenced by [boundaryKey] into a high-resolution PNG
  /// file inside the temporary directory and triggers the native share sheet.
  static Future<void> shareCardAsPng({
    required GlobalKey boundaryKey,
    required String fileName,
    String shareText = 'Hasil pengukuran BMI saya di aplikasi Lean.',
  }) async {
    final renderObject = boundaryKey.currentContext?.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) {
      throw StateError('Kartu BMI belum siap untuk dibagikan.');
    }

    final ui.Image image = await renderObject.toImage(pixelRatio: 3.0);
    final ByteData? byteData;
    try {
      byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    } finally {
      image.dispose();
    }

    if (byteData == null) {
      throw StateError('Gagal mengonversi kartu BMI ke gambar PNG.');
    }

    final Uint8List pngBytes = byteData.buffer.asUint8List();
    final Directory tempDir = await getTemporaryDirectory();
    final safeName = _sanitizeFileName(fileName);
    final File file = File('${tempDir.path}/$safeName.png');
    await file.writeAsBytes(pngBytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        text: shareText,
      ),
    );
  }

  /// Generates an A4 PDF report for [records] and opens the system preview/share sheet.
  static Future<void> exportHistoryToPdf(List<BmiRecord> records) async {
    if (records.isEmpty) {
      return;
    }

    final Uint8List pdfBytes = await buildHistoryPdfBytes(records);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
      name: 'Laporan_BMI_Lean.pdf',
    );
  }

  /// Builds the A4 PDF byte payload containing the Lean BMI report header,
  /// measurement table, and standard BMI classification footer.
  static Future<Uint8List> buildHistoryPdfBytes(
    List<BmiRecord> records, {
    DateTime? generatedAt,
  }) async {
    final doc = pw.Document();
    final printDate = BmiCalculator.formatDate(generatedAt ?? DateTime.now());
    final avgBmi = BmiCalculator.averageBmi(records);

    final tableRows = List<List<String>>.generate(records.length, (index) {
      final record = records[index];
      return [
        '${index + 1}',
        BmiCalculator.formatDate(record.date),
        record.name,
        BmiCalculator.formatMeasurement(record.weightKg),
        BmiCalculator.formatMeasurement(record.heightCm),
        record.bmi.toStringAsFixed(1),
        record.category,
      ];
    });

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(18),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#E6F0FF'),
              borderRadius: pw.BorderRadius.circular(12),
              border: pw.Border.all(
                color: PdfColor.fromHex('#CFE2FF'),
                width: 1,
              ),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Lean - Laporan Riwayat BMI',
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromHex('#16181D'),
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Tanggal Cetak: $printDate',
                      style: pw.TextStyle(
                        fontSize: 10.5,
                        color: PdfColor.fromHex('#68707E'),
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'Jumlah Catatan: ${records.length}',
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromHex('#16181D'),
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Rata-rata BMI: ${avgBmi.toStringAsFixed(1)}',
                      style: pw.TextStyle(
                        fontSize: 10.5,
                        color: PdfColor.fromHex('#68707E'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 18),
          pw.TableHelper.fromTextArray(
            headers: const [
              'No',
              'Tanggal',
              'Nama',
              'Berat (kg)',
              'Tinggi (cm)',
              'Skor BMI',
              'Kategori',
            ],
            data: tableRows,
            headerStyle: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromHex('#16181D'),
            ),
            headerDecoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#CFE2FF'),
            ),
            cellStyle: pw.TextStyle(
              fontSize: 9.5,
              color: PdfColor.fromHex('#16181D'),
            ),
            oddRowDecoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#F7F9FC'),
            ),
            border: pw.TableBorder.all(
              color: PdfColor.fromHex('#CBD5E1'),
              width: 0.6,
            ),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 6,
              vertical: 7,
            ),
            headerAlignment: pw.Alignment.centerLeft,
            cellAlignments: {
              0: pw.Alignment.center,
              3: pw.Alignment.centerRight,
              4: pw.Alignment.centerRight,
              5: pw.Alignment.centerRight,
              6: pw.Alignment.center,
            },
          ),
        ],
        footer: (context) => pw.Container(
          margin: const pw.EdgeInsets.only(top: 12),
          padding: const pw.EdgeInsets.only(top: 8),
          decoration: pw.BoxDecoration(
            border: pw.Border(
              top: pw.BorderSide(
                color: PdfColor.fromHex('#CBD5E1'),
                width: 0.6,
              ),
            ),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Text(
                  'Klasifikasi BMI: Kurus < 18.5 | Normal 18.5 - 24.9 | '
                  'Gemuk 25.0 - 29.9 | Obesitas >= 30.0',
                  style: pw.TextStyle(
                    fontSize: 8.5,
                    color: PdfColor.fromHex('#68707E'),
                  ),
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Text(
                'Hal. ${context.pageNumber}/${context.pagesCount}',
                style: pw.TextStyle(
                  fontSize: 8.5,
                  color: PdfColor.fromHex('#68707E'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return doc.save();
  }

  static String _sanitizeFileName(String raw) {
    final trimmed = raw.trim().replaceAll(RegExp(r'\.png$', caseSensitive: false), '');
    final sanitized = trimmed.replaceAll(RegExp(r'[^a-zA-Z0-9_-]+'), '_');
    return sanitized.isEmpty ? 'lean_bmi_card' : sanitized;
  }
}
