import 'package:aushadh_mitra/services/medicine_scanner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('preserves short brands with strength', () {
    expect(parseMedicineScanLines(const [
      MedicineScanLine(text: 'PAN 40 mg'),
      MedicineScanLine(text: '40 mg'),
    ]).candidates, ['PAN 40 mg']);
  });

  test('keeps the brand when ingredient headings are larger', () {
    final result = parseMedicineScanLines(const [
      MedicineScanLine(text: 'nhstan Milk of Magnesia', height: 64),
      MedicineScanLine(text: 'Emulsion', height: 60),
      MedicineScanLine(text: 'Liquid Paraffin', height: 52),
      MedicineScanLine(text: 'LAXMILK', height: 32),
      MedicineScanLine(text: 'ZEELAB', height: 30),
      MedicineScanLine(text: 'P 1125 ml', height: 24),
      MedicineScanLine(text: 'P 375 ml', height: 20),
    ]);
    expect(result.candidates, ['LAXMILK']);
    expect(result.detectedType, 'Syrup');
  });

  test('keeps a generic name when no brand is visible', () {
    expect(
        parseMedicineScanLines(const [
          MedicineScanLine(text: 'Oral Suspension'),
          MedicineScanLine(text: 'Magnesium Hydroxide'),
          MedicineScanLine(text: 'I.P. 10 ml'),
        ]).candidates,
        ['Magnesium Hydroxide']);
  });

  test('extracts tablet name and filters strip noise', () {
    final result = parseMedicineScanLines(const [
      MedicineScanLine(text: 'Rx Telma 20', height: 42),
      MedicineScanLine(text: 'Telmisartan Tablets I.P. 20 mg', height: 18),
      MedicineScanLine(
          text: 'M.R.P. Rs. 195.00 incl. of all taxes', height: 14),
      MedicineScanLine(text: 'MFG: 06/2026 EXP: 05/2028', height: 14),
      MedicineScanLine(text: 'Batch No. AB123456', height: 14),
      MedicineScanLine(text: 'Glenmark Pharmaceuticals Ltd.', height: 12),
      MedicineScanLine(text: 'www.examplepharma.com', height: 10),
    ]);

    expect(result.detectedType, 'Tablet');
    expect(result.candidates, isNotEmpty);
    expect(result.candidates.first, 'Telma 20');
    expect(result.candidates.any((c) => c.contains('M.R.P')), isFalse);
    expect(result.candidates.any((c) => c.contains('EXP')), isFalse);
    expect(result.candidates.any((c) => c.contains('Batch')), isFalse);
    expect(result.candidates.any((c) => c.contains('www.')), isFalse);
  });

  test('prioritizes large syrup bottle brand name and detects Syrup type', () {
    final result = parseMedicineScanLines(const [
      MedicineScanLine(text: '100 ml', height: 22),
      MedicineScanLine(text: 'Benadryl', height: 64),
      MedicineScanLine(text: 'Cough Formula Syrup', height: 34),
      MedicineScanLine(
          text: 'Each 5 ml contains Diphenhydramine HCl', height: 12),
      MedicineScanLine(text: 'Store in a cool dry place', height: 12),
      MedicineScanLine(text: 'Keep out of reach of children', height: 12),
      MedicineScanLine(text: 'Shake well before use', height: 14),
    ]);

    expect(result.detectedType, 'Syrup');
    expect(result.candidates, isNotEmpty);
    expect(result.candidates.first, 'Benadryl');
    expect(result.candidates, contains('Cough Formula Syrup'));
  });

  test('detects Capsule type from strip text', () {
    final result = parseMedicineScanLines(const [
      MedicineScanLine(text: 'Omez', height: 50),
      MedicineScanLine(
          text: 'Omeprazole Gastro-resistant Capsules', height: 16),
      MedicineScanLine(text: 'EXP 11/2027', height: 12),
    ]);

    expect(result.detectedType, 'Capsule');
    expect(result.candidates.first, 'Omez');
  });

  test('returns empty candidates when image only contains noise', () {
    final result = parseMedicineScanLines(const [
      MedicineScanLine(text: '8901234567890', height: 20),
      MedicineScanLine(text: 'MFG 01/2026', height: 16),
      MedicineScanLine(text: 'Rs. 45.00', height: 14),
      MedicineScanLine(text: '---', height: 10),
    ]);

    expect(result.isEmpty, isTrue);
  });

  test('detectMedicineType handles syrup, suspension, cap, tab, and ml', () {
    expect(detectMedicineType('Ascoril LS Expectorant Syrup'), 'Syrup');
    expect(detectMedicineType('Paracetamol Oral Suspension 60 ml'), 'Syrup');
    expect(detectMedicineType('Amoxycillin Cap. 500 mg'), 'Capsule');
    expect(detectMedicineType('Dolo 650 Tab'), 'Tablet');
    expect(detectMedicineType('Relief Tonic 200 ml'), 'Syrup');
    expect(detectMedicineType('Plain Label'), isNull);
  });
}
