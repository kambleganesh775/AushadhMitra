import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/health.dart';
import '../data/repository.dart';

String _pdfDate(DateTime dt) =>
    '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

String _pdfDateTime(int epochMs) {
  final dt = DateTime.fromMillisecondsSinceEpoch(epochMs);
  final h = dt.hour.toString().padLeft(2, '0');
  final m = dt.minute.toString().padLeft(2, '0');
  return '${_pdfDate(dt)} $h:$m';
}

// PDF's built-in Helvetica cannot shape Marathi and Hindi. Render only
// non-Latin user text with Flutter's local fonts, keeping numbers searchable.
Future<pw.Widget> _shapedText(
    String text, double width, double size, int color) async {
  const scale = 3.0;
  final paragraph = (ui.ParagraphBuilder(ui.ParagraphStyle(
    textDirection: ui.TextDirection.ltr,
    fontSize: size * scale,
  ))
        ..pushStyle(ui.TextStyle(color: ui.Color(color)))
        ..addText(text))
      .build()
    ..layout(ui.ParagraphConstraints(width: width * scale - 6));
  final height = paragraph.height.ceil() + 6;
  if (height > 4096) {
    paragraph.dispose();
    throw const FormatException('Text exceeds report page size');
  }
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawParagraph(paragraph, const ui.Offset(3, 3));
  final picture = recorder.endRecording();
  try {
    final image = await picture.toImage((width * scale).ceil(), height);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      return pw.Image(pw.MemoryImage(bytes!.buffer.asUint8List()),
          width: width, height: height / scale, fit: pw.BoxFit.contain);
    } finally {
      image.dispose();
    }
  } finally {
    picture.dispose();
    paragraph.dispose();
  }
}

Future<Uint8List> buildHealthReportPdf({
  required String patientName,
  required HealthPeriod period,
  required DateTime start,
  required DateTime end,
  required List<Data> records,
  required String sugarUnit,
}) async {
  final nonLatin = RegExp(r'[^\x00-\x7F]');
  final patientLabel = nonLatin.hasMatch(patientName)
      ? await _shapedText('Patient: $patientName', 285, 10, 0xffffffff)
      : pw.SizedBox(
          width: 285,
          child: pw.Text('Patient: $patientName',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.white)));
  final notes = <String, pw.Widget>{};
  for (final record in records) {
    final text = record['notes'] as String? ?? '';
    if (nonLatin.hasMatch(text) && !notes.containsKey(text)) {
      notes[text] = await _shapedText(text, 145, 8, 0xff133832);
    }
  }
  Object noteCell(Data row) {
    final text = row['notes'] as String? ?? '';
    return notes[text] ?? (text.isEmpty ? '-' : text);
  }

  final doc = pw.Document(
    title: 'Aushadh Mitra Health Report',
    author: 'Aushadh Mitra',
  );

  final teal = PdfColor.fromInt(0xff00695c);
  final tealLight = PdfColor.fromInt(0xffdcf4ec);
  final coral = PdfColor.fromInt(0xffc04a2b);
  final ink = PdfColor.fromInt(0xff133832);
  final muted = PdfColor.fromInt(0xff516965);
  final border = PdfColor.fromInt(0xffdeebe7);

  final bpRecords = records.where((r) => r['kind'] == 'bp').toList()
    ..sort(
        (a, b) => (b['recorded_at'] as int).compareTo(a['recorded_at'] as int));
  final sugarRecords = records.where((r) => r['kind'] == 'sugar').toList()
    ..sort(
        (a, b) => (b['recorded_at'] as int).compareTo(a['recorded_at'] as int));

  final bpStats = BpStats.compute(records);
  final sugarStats = SugarStats.compute(records, sugarUnit);
  final bpPoints = buildBpChart(records, period);
  final sugarPoints = buildSugarChart(records, period, sugarUnit);
  final periodText = '${period.label} (${_pdfDate(start)} to ${_pdfDate(end)})';

  pw.Widget statTile(String title, String value, String sub) => pw.Expanded(
        child: pw.Container(
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: PdfColors.white,
            border: pw.Border.all(color: border),
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(title, style: pw.TextStyle(fontSize: 8, color: muted)),
              pw.SizedBox(height: 3),
              pw.Text(value,
                  style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      color: ink)),
              if (sub.isNotEmpty) ...[
                pw.SizedBox(height: 2),
                pw.Text(sub, style: pw.TextStyle(fontSize: 7.5, color: muted)),
              ],
            ],
          ),
        ),
      );

  pw.Widget trendChart(
    String title,
    List<ChartPoint> points,
    PdfColor primaryColor, {
    PdfColor? secondaryColor,
    required String unitLabel,
  }) {
    if (points.isEmpty) return pw.SizedBox();
    var minVal = double.infinity;
    var maxVal = double.negativeInfinity;
    for (final p in points) {
      minVal = math.min(minVal, p.primary);
      maxVal = math.max(maxVal, p.primary);
      if (p.secondary != null) {
        minVal = math.min(minVal, p.secondary!);
        maxVal = math.max(maxVal, p.secondary!);
      }
    }
    String label(double value) => unitLabel == 'mmHg'
        ? value.round().toString()
        : formatGlucose(value, unitLabel);
    final minimum = label(minVal);
    final maximum = label(maxVal);
    if (minVal == maxVal) {
      minVal -= 10;
      maxVal += 10;
    }
    final pad = (maxVal - minVal) * 0.12;
    minVal = math.max(0, minVal - pad);
    maxVal = maxVal + pad;
    final range = maxVal - minVal;

    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: border),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(title,
                  style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: ink)),
              pw.Text(unitLabel,
                  style: pw.TextStyle(fontSize: 8, color: muted)),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.SizedBox(
            height: 110,
            child: pw.CustomPaint(
              painter: (canvas, size) {
                const left = 28.0;
                const bottom = 14.0;
                const top = 6.0;
                const right = 8.0;
                final w = size.x - left - right;
                final h = size.y - bottom - top;

                // Grid lines
                canvas
                  ..setStrokeColor(border)
                  ..setLineWidth(0.6);
                for (var i = 0; i <= 3; i++) {
                  final y = bottom + (h * i / 3);
                  canvas
                    ..drawLine(left, y, left + w, y)
                    ..strokePath();
                }

                double xFor(int idx) => points.length == 1
                    ? left + w / 2
                    : left + w * idx / (points.length - 1);
                double yFor(double v) => bottom + ((v - minVal) / range) * h;

                // Primary line
                canvas
                  ..setStrokeColor(primaryColor)
                  ..setLineWidth(1.6);
                for (var i = 0; i < points.length; i++) {
                  final x = xFor(i);
                  final y = yFor(points[i].primary);
                  if (i == 0) {
                    canvas.moveTo(x, y);
                  } else {
                    canvas.lineTo(x, y);
                  }
                }
                if (points.length > 1) canvas.strokePath();
                canvas.setFillColor(primaryColor);
                for (var i = 0; i < points.length; i++) {
                  canvas
                    ..drawEllipse(xFor(i), yFor(points[i].primary), 2.3, 2.3)
                    ..fillPath();
                }

                // Secondary line (DIA)
                if (secondaryColor != null) {
                  canvas
                    ..setStrokeColor(secondaryColor)
                    ..setLineWidth(1.6);
                  for (var i = 0; i < points.length; i++) {
                    final s = points[i].secondary;
                    if (s == null) continue;
                    final x = xFor(i);
                    final y = yFor(s);
                    if (i == 0) {
                      canvas.moveTo(x, y);
                    } else {
                      canvas.lineTo(x, y);
                    }
                  }
                  if (points.length > 1) canvas.strokePath();
                  canvas.setFillColor(secondaryColor);
                  for (var i = 0; i < points.length; i++) {
                    final s = points[i].secondary;
                    if (s == null) continue;
                    canvas
                      ..drawEllipse(xFor(i), yFor(s), 2.3, 2.3)
                      ..fillPath();
                  }
                }
              },
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Min: $minimum | Max: $maximum $unitLabel',
                  style: pw.TextStyle(fontSize: 7.5, color: muted)),
              if (secondaryColor != null)
                pw.Text('SYS (coral) / DIA (teal)',
                    style: pw.TextStyle(fontSize: 7.5, color: muted)),
            ],
          ),
        ],
      ),
    );
  }

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      footer: (context) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 10),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Aushadh Mitra - Personal health diary (not a medical device).',
              style: pw.TextStyle(fontSize: 7.5, color: muted),
            ),
            pw.Text(
              'Page ${context.pageNumber} / ${context.pagesCount}',
              style: pw.TextStyle(fontSize: 7.5, color: muted),
            ),
          ],
        ),
      ),
      build: (context) => [
        // Header banner
        pw.Container(
          padding: const pw.EdgeInsets.all(14),
          decoration: pw.BoxDecoration(
            color: teal,
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Aushadh Mitra | Health Report',
                      style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.white)),
                  pw.SizedBox(height: 3),
                  patientLabel,
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(periodText,
                      style: const pw.TextStyle(
                          fontSize: 9, color: PdfColors.white)),
                  pw.SizedBox(height: 2),
                  pw.Text(
                      'Generated: ${_pdfDate(DateTime.now())} | ${records.length} records',
                      style: const pw.TextStyle(
                          fontSize: 8, color: PdfColors.white)),
                ],
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 14),

        // Summary stats
        pw.Text('Summary',
            style: pw.TextStyle(
                fontSize: 12, fontWeight: pw.FontWeight.bold, color: ink)),
        pw.SizedBox(height: 6),
        pw.Row(
          children: [
            statTile(
              'BP Average',
              bpStats == null
                  ? '-'
                  : '${bpStats.avgSys.round()}/${bpStats.avgDia.round()} mmHg',
              bpStats == null
                  ? 'No BP records'
                  : '${bpStats.count} records${bpStats.avgPulse == null ? '' : ' | Pulse ${bpStats.avgPulse!.round()} BPM'}',
            ),
            pw.SizedBox(width: 8),
            statTile(
              'BP Range (Min / Max)',
              bpStats == null
                  ? '-'
                  : '${bpStats.minSys}/${bpStats.minDia} - ${bpStats.maxSys}/${bpStats.maxDia}',
              bpStats == null ? '' : 'mmHg',
            ),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Row(
          children: [
            statTile(
              'Blood Sugar Average',
              sugarStats == null
                  ? '-'
                  : '${formatGlucose(sugarStats.avg, sugarUnit)} $sugarUnit',
              sugarStats == null
                  ? 'No sugar records'
                  : '${sugarStats.count} records',
            ),
            pw.SizedBox(width: 8),
            statTile(
              'Sugar Range (Min / Max)',
              sugarStats == null
                  ? '-'
                  : '${formatGlucose(sugarStats.min, sugarUnit)} - ${formatGlucose(sugarStats.max, sugarUnit)}',
              sugarStats == null ? '' : sugarUnit,
            ),
          ],
        ),

        // Standard Reference Ranges
        pw.SizedBox(height: 12),
        pw.Container(
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromInt(0xfff5faf9),
            border: pw.Border.all(color: border),
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Standard Reference Ranges (Adult)',
                  style: pw.TextStyle(
                      fontSize: 9.5,
                      fontWeight: pw.FontWeight.bold,
                      color: ink)),
              pw.SizedBox(height: 5),
              pw.Text(
                'BP (mmHg):  ${bpStandardRanges.map((r) => '${r.label}: ${r.range.replaceAll(' mmHg', '')}').join('  |  ')}',
                style: pw.TextStyle(fontSize: 7.5, color: ink),
              ),
              pw.SizedBox(height: 3),
              pw.Text(
                'Sugar Fasting ($sugarUnit):  ${sugarStandardRanges(sugarUnit, fasting: true).map((r) => '${r.label}: ${r.range.replaceAll(' $sugarUnit', '')}').join('  |  ')}',
                style: pw.TextStyle(fontSize: 7.5, color: ink),
              ),
              pw.SizedBox(height: 3),
              pw.Text(
                'Sugar After Meal / Random ($sugarUnit):  ${sugarStandardRanges(sugarUnit, fasting: false).map((r) => '${r.label}: ${r.range.replaceAll(' $sugarUnit', '')}').join('  |  ')}',
                style: pw.TextStyle(fontSize: 7.5, color: ink),
              ),
              pw.SizedBox(height: 3),
              pw.Text(
                'Note: General adult guide only. Always follow targets set by your healthcare professional.',
                style: pw.TextStyle(fontSize: 7, color: muted),
              ),
            ],
          ),
        ),

        // Charts
        if (bpPoints.isNotEmpty) ...[
          pw.SizedBox(height: 14),
          trendChart(
            'Blood Pressure Trend',
            bpPoints,
            coral,
            secondaryColor: teal,
            unitLabel: 'mmHg',
          ),
        ],
        if (sugarPoints.isNotEmpty) ...[
          pw.SizedBox(height: 10),
          trendChart(
            'Blood Sugar Trend',
            sugarPoints,
            teal,
            unitLabel: sugarUnit,
          ),
        ],

        // Blood Pressure Table
        pw.SizedBox(height: 16),
        pw.Text('Blood Pressure Records (${bpRecords.length})',
            style: pw.TextStyle(
                fontSize: 12, fontWeight: pw.FontWeight.bold, color: ink)),
        pw.SizedBox(height: 6),
        if (bpRecords.isEmpty)
          pw.Text('No blood pressure records for this period.',
              style: pw.TextStyle(fontSize: 9, color: muted))
        else
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
                fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: ink),
            headerDecoration: pw.BoxDecoration(color: tealLight),
            cellStyle: const pw.TextStyle(fontSize: 8),
            border: pw.TableBorder.all(color: border, width: 0.5),
            headers: const [
              'Date & Time',
              'SYS (mmHg)',
              'DIA (mmHg)',
              'Pulse (BPM)',
              'Status',
              'Notes',
            ],
            data: [
              for (final r in bpRecords)
                [
                  _pdfDateTime(r['recorded_at'] as int),
                  '${r['systolic']}',
                  '${r['diastolic']}',
                  r['pulse'] == null ? '-' : '${r['pulse']}',
                  bpStatus(r['systolic'] as int, r['diastolic'] as int).label,
                  noteCell(r),
                ],
            ],
          ),

        // Blood Sugar Table
        pw.SizedBox(height: 16),
        pw.Text('Blood Sugar Records (${sugarRecords.length})',
            style: pw.TextStyle(
                fontSize: 12, fontWeight: pw.FontWeight.bold, color: ink)),
        pw.SizedBox(height: 6),
        if (sugarRecords.isEmpty)
          pw.Text('No blood sugar records for this period.',
              style: pw.TextStyle(fontSize: 9, color: muted))
        else
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
                fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: ink),
            headerDecoration: pw.BoxDecoration(color: tealLight),
            cellStyle: const pw.TextStyle(fontSize: 8),
            border: pw.TableBorder.all(color: border, width: 0.5),
            headers: [
              'Date & Time',
              'Glucose ($sugarUnit)',
              'Type',
              'Status',
              'Notes',
            ],
            data: [
              for (final r in sugarRecords)
                [
                  _pdfDateTime(r['recorded_at'] as int),
                  formatGlucose(glucoseInUnit(r, sugarUnit), sugarUnit),
                  r['glucose_type'] as String? ?? '-',
                  sugarStatus(
                    glucoseInUnit(r, 'mg/dL'),
                    r['glucose_type'] as String? ?? 'Random',
                  ).label,
                  noteCell(r),
                ],
            ],
          ),
      ],
    ),
  );

  return doc.save();
}
