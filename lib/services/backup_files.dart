import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'backup.dart';

typedef BackupDocument = ({String name, Uint8List bytes});

class BackupTooLarge implements Exception {
  const BackupTooLarge();
}

/// The system picker lets users save and open encrypted backups in local
/// device storage.
class BackupFiles {
  static const _android = MethodChannel('aushadh_mitra/backup_files');
  static const _limit = BackupService.maxFileBytes;

  static Future<bool> save(Uint8List bytes) async {
    if (bytes.length > _limit) throw const BackupTooLarge();
    final stamp =
        DateTime.now().toIso8601String().split('.').first.replaceAll(':', '-');
    final name = 'Aushadh-Mitra-$stamp.ambackup';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await _android.invokeMethod<bool>('save', {
            'name': name,
            'bytes': bytes,
            'limit': _limit,
          }) ??
          false;
    }
    return await FilePicker.platform.saveFile(fileName: name, bytes: bytes) !=
        null;
  }

  static Future<bool> savePdf(Uint8List bytes, String fileName) async {
    if (bytes.length > _limit) throw const BackupTooLarge();
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await _android.invokeMethod<bool>('save', {
            'name': fileName,
            'bytes': bytes,
            'limit': _limit,
            'mime': 'application/pdf',
          }) ??
          false;
    }
    return await FilePicker.platform
            .saveFile(fileName: fileName, bytes: bytes) !=
        null;
  }

  static Future<bool> sharePdf(
    Uint8List bytes,
    String fileName, {
    String? text,
    String? title,
  }) async {
    if (bytes.length > _limit) throw const BackupTooLarge();
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await _android.invokeMethod<bool>('sharePdf', {
            'name': fileName,
            'bytes': bytes,
            'text': text,
            'title': title,
          }) ??
          false;
    }
    return savePdf(bytes, fileName);
  }

  static Future<BackupDocument?> open() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        final data = await _android
            .invokeMapMethod<String, dynamic>('open', {'limit': _limit});
        if (data == null) return null;
        return (
          name: data['name'] as String? ?? 'Aushadh Mitra',
          bytes: data['bytes'] as Uint8List
        );
      } on PlatformException catch (error) {
        if (error.code == 'too_large') throw const BackupTooLarge();
        rethrow;
      }
    }
    final selection = await FilePicker.platform.pickFiles(
      type: FileType.any,
      withReadStream: true,
      withData: false,
    );
    if (selection == null) return null;
    final file = selection.files.single;
    if (file.size > _limit) throw const BackupTooLarge();
    final stream = file.readStream;
    if (stream == null) {
      final data = file.bytes;
      if (data == null) throw const FormatException('Could not read file');
      if (data.length > _limit) throw const BackupTooLarge();
      return (name: file.name, bytes: data);
    }
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in stream) {
      if (bytes.length + chunk.length > _limit) throw const BackupTooLarge();
      bytes.add(chunk);
    }
    return (name: file.name, bytes: bytes.takeBytes());
  }
}
