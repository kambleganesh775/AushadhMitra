import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';
import '../data/repository.dart';

class BackupService {
  static const maxFileBytes = 20 * 1024 * 1024;
  final Repository repo;
  BackupService(this.repo);
  final _cipher = AesGcm.with256bits();
  final _kdf = Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: 210000, bits: 256);
  Uint8List _random(int n) {
    final random = Random.secure();
    return Uint8List.fromList(List.generate(n, (_) => random.nextInt(256)));
  }

  Future<SecretKey> _key(String password, List<int> salt) => _kdf.deriveKey(
    secretKey: SecretKey(utf8.encode(password)), nonce: salt);

  Future<Uint8List> export(String password) async {
    if (password.length < 8) throw ArgumentError('Use at least 8 characters');
    final salt = _random(16);
    final nonce = _random(12);
    final key = await _key(password, salt);
    final plain = utf8.encode(jsonEncode(await repo.exportData()));
    final box = await _cipher.encrypt(plain, secretKey: key, nonce: nonce);
    return Uint8List.fromList(utf8.encode(jsonEncode({
      'format': 'aushadh-encrypted-v1',
      'salt': base64Encode(salt), 'nonce': base64Encode(box.nonce),
      'ciphertext': base64Encode(box.cipherText), 'mac': base64Encode(box.mac.bytes),
    })));
  }

  Future<void> restore(Uint8List bytes, String password) async {
    if (bytes.length > maxFileBytes) throw FormatException('Backup too large');
    final envelope = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    if (envelope['format'] != 'aushadh-encrypted-v1') throw FormatException('Unknown backup');
    final salt = base64Decode(envelope['salt'] as String);
    final nonce = base64Decode(envelope['nonce'] as String);
    final mac = base64Decode(envelope['mac'] as String);
    if (salt.length != 16 || nonce.length != 12 || mac.length != 16) {
      throw FormatException('Invalid backup');
    }
    final key = await _key(password, salt);
    final box = SecretBox(base64Decode(envelope['ciphertext'] as String), nonce: nonce, mac: Mac(mac));
    final plain = await _cipher.decrypt(box, secretKey: key);
    await repo.restoreData(jsonDecode(utf8.decode(plain)) as Map<String, dynamic>);
  }
}
