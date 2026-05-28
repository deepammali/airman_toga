import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class StreakService {
  static const String _streakKey = 'current_streak';
  static const String _lastLoginKey = 'last_login_date';

  /// Updates the streak based on the current date compared to the last login date.
  /// Returns the updated streak count.
  Future<int> updateStreak() async {
    final prefs = await SharedPreferences.getInstance();
    
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final lastLoginStr = prefs.getString(_lastLoginKey);
    
    int currentStreak = prefs.getInt(_streakKey) ?? 0;

    if (lastLoginStr == null) {
      // First time login
      currentStreak = 1;
    } else {
      final lastLoginDate = DateFormat('yyyy-MM-dd').parse(lastLoginStr);
      final todayDate = DateFormat('yyyy-MM-dd').parse(todayStr);
      final difference = todayDate.difference(lastLoginDate).inDays;

      if (difference == 1) {
        // Logged in yesterday, increment
        currentStreak += 1;
      } else if (difference > 1) {
        // Missed a day, reset
        currentStreak = 1;
      }
      // If difference == 0, logged in earlier today, do nothing.
    }

    await prefs.setString(_lastLoginKey, todayStr);
    await prefs.setInt(_streakKey, currentStreak);

    return currentStreak;
  }

  /// Returns the current streak without updating it.
  Future<int> getStreak() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_streakKey) ?? 0;
  }
}
