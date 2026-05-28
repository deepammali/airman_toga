import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_constants.dart';

/// Manages Hive initialization and box access
class HiveService {
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    // Open all boxes at startup
    await Future.wait([
      Hive.openBox<Map>(AppConstants.notesBox),
      Hive.openBox(AppConstants.sessionBox),
    ]);
    _initialized = true;
  }

  static Box<Map> get notesBox => Hive.box<Map>(AppConstants.notesBox);
  static Box get sessionBox => Hive.box(AppConstants.sessionBox);

  static Future<void> closeAll() async {
    await Hive.close();
    _initialized = false;
  }
}
