import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

/// A single OCR text line along with its bounding-box height (used to prioritize
/// large brand names on medicine strips, syrup bottles, and boxes).
class MedicineScanLine {
  const MedicineScanLine({required this.text, this.height = 0});

  final String text;
  final double height;
}

/// Result returned after scanning a medicine label on-device.
class MedicineScanResult {
  const MedicineScanResult({
    required this.candidates,
    this.detectedType,
  });

  /// Ranked medicine name candidates (most likely first).
  final List<String> candidates;

  /// Optional detected medicine type: 'Tablet', 'Capsule', or 'Syrup'.
  final String? detectedType;

  bool get isEmpty => candidates.isEmpty;
}

final _noiseKeywords = RegExp(
  r'\b('
  r'mfg|mfd|exp|expiry|expires|best before|use before|'
  r'mrp|m\.r\.p|price|incl|taxes|tax|rs\.?|inr|'
  r'batch|b\.?\s*no|lot\s*no|lic\.?\s*no|license|'
  r'net\s*wt|net\s*vol|net\s*content|contents?|'
  r'store|cool|dry|dark|protect|light|moisture|'
  r'keep out|reach of children|children|'
  r'warning|caution|attention|schedule\s+[hgx]\b|not to be sold|'
  r'dosage|dose|direction|directed|physician|prescription|rx\s*only|'
  r'manufactured|marketed|distributed|imported|registered|trademark|'
  r'pharma|pharmaceuticals?|laboratories|labs?\b|pvt\.?|ltd\.?|llp|inc\.?|'
  r'road|rd\.?|plot|survey|sector|nagar|marg|floor|building|'
  r'india|mumbai|delhi|pune|hyderabad|chennai|ahmedabad|bangalore|bengaluru|'
  r'email|www\.|https?|toll\s*free|customer\s*care|complaint|helpline|'
  r'composition|each\s+film|each\s+uncoated|each\s+hard|each\s+soft|'
  r'each\s+\d+\s*ml|excipients?|colour|color|approved|shake\s+well|'
  r'read\s+the|pack\s+insert|for\s+oral|external\s+use|not\s+for\s+injection'
  r')\b',
  caseSensitive: false,
);

final _datePattern = RegExp(
  r'\b(\d{1,2}[/\-.]\d{2,4}|\d{4}[/\-.]\d{1,2}|'
  r'(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*[\s\-.,]*\d{2,4})\b',
  caseSensitive: false,
);

final _longNumberPattern = RegExp(r'\d{5,}');
final _currencyPattern =
    RegExp(r'(₹|\$\s*\d|\brs\.?\s*\d)', caseSensitive: false);
final _pureDigitsOrSymbols = RegExp(r'^[\d\s\W_]+$');
final _urlOrEmailPattern =
    RegExp(r'(@|\.com\b|\.in\b|\.org\b|\.net\b)', caseSensitive: false);
final _saltMarkers = RegExp(
  r'(\b(?:i\.p\.?|b\.p\.?|u\.s\.p\.?|eq\.?\s*to\b|w/v\b|w/w\b|'
  r'(?:hcl|hydrochloride|sodium|potassium|citrate|maleate|besylate|tartrate|'
  r'fumarate|phosphate|sulphate|sulfate|monohydrate|trihydrate)\b)|%)',
  caseSensitive: false,
);
final _strengthPattern = RegExp(
  r'\b\d+(\.\d+)?\s*(mg|mcg|g|ml|iu|ls|ds|sr|xr|er|cr|mr|dt|od|bd)?\b',
  caseSensitive: false,
);
final _alphaPattern = RegExp(r'[A-Za-z]');
final _labelOnly = RegExp(
  r'^(?:(?:oral|film coated|coated|uncoated) )?'
  r'(?:emulsion|syrup|suspension|liquid|solution|drops?|tablets?|capsules?|'
  r'gel|cream|ointment|elixir|injection|expectorant|zeelab)'
  r'(?:\s+(?:i\.?p|b\.?p|u\.?s\.?p))?$',
  caseSensitive: false,
);
final _quantityOnly = RegExp(
  r'^(?:[a-z]\s+|(?:[ib]\.?p|u\.?s\.?p)\.?\s*)?'
  r'\d+(?:[.,]\d+)?\s*(?:ml|mg|mcg|gm?|iu|l|%)$',
  caseSensitive: false,
);
final _ingredient = RegExp(
  r'\b(?:milk of magnesia|liquid paraffin|magnesium hydroxide|'
  r'active ingredients?|contains|equivalent to|[ib]\.?p|u\.?s\.?p)\b',
  caseSensitive: false,
);
final _typePrefixCleanup = RegExp(
  r'^(rx|tab\.?|tablet|cap\.?|capsule)\s+',
  caseSensitive: false,
);

/// Cleans a raw OCR line into a readable candidate string.
String _cleanCandidate(String raw) {
  var text = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
  // Strip leading/trailing punctuation and symbols.
  text = text.replaceAll(RegExp(r'^[^A-Za-z0-9]+|[^A-Za-z0-9)]+$'), '').trim();
  // Strip redundant leading "Rx", "Tab.", etc. while keeping medicine name.
  final withoutPrefix = text.replaceFirst(_typePrefixCleanup, '').trim();
  if (withoutPrefix.length >= 3) {
    text = withoutPrefix;
  }
  return text;
}

/// Detects medicine type from full OCR label text.
/// Returns `'Syrup'`, `'Capsule'`, `'Tablet'`, or `null`.
String? detectMedicineType(String allText) {
  final lower = allText.toLowerCase();
  if (RegExp(
          r'\b(syrup|suspension|oral\s+solution|oral\s+liquid|elixir|drops?)\b')
      .hasMatch(lower)) {
    return 'Syrup';
  }
  if (RegExp(r'\b(capsules?|caps?\.?)\b').hasMatch(lower)) {
    return 'Capsule';
  }
  if (RegExp(r'\b(tablets?|tabs?\.?)\b').hasMatch(lower)) {
    return 'Tablet';
  }
  if (RegExp(r'\b\d+\s*ml\b').hasMatch(lower)) {
    return 'Syrup';
  }
  return null;
}

/// Filters noise lines and ranks likely medicine names (largest/cleanest first).
MedicineScanResult parseMedicineScanLines(
  List<MedicineScanLine> lines, {
  int maxCandidates = 3,
}) {
  if (lines.isEmpty) {
    return const MedicineScanResult(candidates: []);
  }

  final fullText = lines.map((l) => l.text).join('\n');
  final detectedType = detectMedicineType(fullText);

  double maxHeight = 0;
  for (final line in lines) {
    if (line.height > maxHeight) maxHeight = line.height;
  }

  final scored = <({String text, double score})>[];
  final ingredients = <({String text, double score})>[];
  final seen = <String>{};

  for (final line in lines) {
    final cleaned = _cleanCandidate(line.text);
    if (cleaned.length < 3 || cleaned.length > 48) continue;
    if (_alphaPattern.allMatches(cleaned).length < 3) continue;
    if (_pureDigitsOrSymbols.hasMatch(cleaned)) continue;
    if (_urlOrEmailPattern.hasMatch(cleaned)) continue;
    if (_currencyPattern.hasMatch(cleaned)) continue;
    if (_longNumberPattern.hasMatch(cleaned)) continue;
    if (_datePattern.hasMatch(cleaned)) continue;
    if (_noiseKeywords.hasMatch(cleaned)) continue;
    if (_labelOnly.hasMatch(cleaned) || _quantityOnly.hasMatch(cleaned)) {
      continue;
    }

    final key = cleaned.toLowerCase();
    if (!seen.add(key)) continue;

    // Large ingredient headings can be taller than the brand.
    var score = maxHeight > 0 ? (line.height / maxHeight) * 30.0 : 0.0;
    if (RegExp(r'^[A-Za-z]{3,}(?:[- ]\w+)?$').hasMatch(cleaned)) {
      score += 12;
    }

    // Ideal medicine name length (1 to 4 words, concise).
    final words = cleaned.split(' ');
    if (words.isNotEmpty && words.length <= 4) {
      score += 18;
    } else if (words.length > 6) {
      score -= 15;
    }

    // Bonus for strength suffix (e.g. "Telma 20", "Dolo 650", "Pan 40").
    if (_strengthPattern.hasMatch(cleaned)) {
      score += 10;
    }

    // Slight bonus for Syrup/Tablet/Capsule in title on bottles/boxes.
    if (RegExp(r'\b(syrup|suspension|forte|plus|ls|ds|sr|xr|er)\b',
            caseSensitive: false)
        .hasMatch(cleaned)) {
      score += 6;
    }

    // Penalize lines with too many punctuation marks (like addresses/lists).
    final punctuationCount = RegExp(r'[,;:|/]').allMatches(cleaned).length;
    if (punctuationCount >= 2) {
      score -= 20;
    }

    // Keep generic names available when no brand was read.
    final generic =
        _ingredient.hasMatch(cleaned) || _saltMarkers.hasMatch(cleaned);
    (generic ? ingredients : scored).add((text: cleaned, score: score));
  }

  final ranked = scored.isEmpty ? ingredients : scored;
  ranked.sort((a, b) => b.score.compareTo(a.score));

  return MedicineScanResult(
    candidates: ranked.take(maxCandidates).map((e) => e.text).toList(),
    detectedType: detectedType,
  );
}

/// Captures or picks an image and runs 100% on-device OCR to extract medicine
/// name candidates and an optional type hint.
///
/// Returns `null` if the user cancels the picker.
Future<MedicineScanResult?> scanMedicineFromSource(ImageSource source) async {
  final picker = ImagePicker();
  final picked = await picker.pickImage(
    source: source,
    requestFullMetadata: false,
    imageQuality: 90,
    maxWidth: 2000,
    maxHeight: 2000,
  );
  if (picked == null) return null;

  final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  try {
    final inputImage = InputImage.fromFilePath(picked.path);
    final recognized = await recognizer.processImage(inputImage);

    final lines = <MedicineScanLine>[];
    for (final block in recognized.blocks) {
      for (final line in block.lines) {
        lines.add(MedicineScanLine(
          text: line.text,
          height: line.boundingBox.height,
        ));
      }
    }
    return parseMedicineScanLines(lines);
  } finally {
    await recognizer.close();
    // Delete the temporary image immediately for privacy.
    try {
      final tempFile = File(picked.path);
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
    } catch (_) {}
  }
}
