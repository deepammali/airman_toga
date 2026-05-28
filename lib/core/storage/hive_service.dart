import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

/// Manages Hive initialization and box access
class HiveService {
  static bool _initialized = false;
  static const _secureStorage = FlutterSecureStorage();
  static const _encryptionKeyId = 'hive_encryption_key';

  static Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    
    // Setup encryption key for secure boxes
    String? encryptionKeyString = await _secureStorage.read(key: _encryptionKeyId);
    if (encryptionKeyString == null) {
      final key = Hive.generateSecureKey();
      await _secureStorage.write(
        key: _encryptionKeyId,
        value: base64UrlEncode(key),
      );
      encryptionKeyString = base64UrlEncode(key);
    }
    final encryptionKeyUint8List = base64Url.decode(encryptionKeyString);

    // Open all boxes at startup
    await Future.wait([
      Hive.openBox<Map>(AppConstants.notesBox),
      Hive.openBox(AppConstants.sessionBox),
      Hive.openBox<Map>(
        AppConstants.logbookBox,
        encryptionCipher: HiveAesCipher(encryptionKeyUint8List),
      ),
    ]);
    _initialized = true;
  }

  static Box<Map> get notesBox => Hive.box<Map>(AppConstants.notesBox);
  static Box get sessionBox => Hive.box(AppConstants.sessionBox);
  static Box<Map> get logbookBox => Hive.box<Map>(AppConstants.logbookBox);

  static Future<void> closeAll() async {
    await Hive.close();
    _initialized = false;
  }
}
