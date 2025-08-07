import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart';


class EncryptionService {
  static const String _keyPrefix = 'GasPlantMonitor_';
  late final Encrypter _encrypter;
  late final IV _iv;

  EncryptionService() {
    // In production, derive this from a secure source
    final key = Key.fromSecureRandom(32);
    _encrypter = Encrypter(AES(key));
    _iv = IV.fromSecureRandom(16);
  }

  String encryptString(String plainText) {
    final encrypted = _encrypter.encrypt(plainText, iv: _iv);
    return encrypted.base64;
  }

  String decryptString(String encryptedText) {
    final encrypted = Encrypted.fromBase64(encryptedText);
    return _encrypter.decrypt(encrypted, iv: _iv);
  }

  Map<String, dynamic> encryptJson(Map<String, dynamic> data) {
    final jsonString = jsonEncode(data);
    return {
      'encrypted_data': encryptString(jsonString),
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  Map<String, dynamic> decryptJson(String encryptedData) {
    final decryptedString = decryptString(encryptedData);
    return jsonDecode(decryptedString) as Map<String, dynamic>;
  }

  String hashPassword(String password, String salt) {
    final bytes = utf8.encode(password + salt);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  String generateSalt() {
    final bytes = List<int>.generate(32, (i) => 
        DateTime.now().millisecondsSinceEpoch.remainder(256));
    return base64.encode(bytes);
  }

  bool verifyPassword(String password, String hash, String salt) {
    final computedHash = hashPassword(password, salt);
    return computedHash == hash;
  }
}