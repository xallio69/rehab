import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/craving_log.dart';

class StorageService {
  static const String _userKey = 'user';
  static const String _logsKey = 'craving_logs';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // User
  Future<void> saveUser(User user) async {
    await _prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  User? getUser() {
    final data = _prefs.getString(_userKey);
    if (data == null) return null;
    return User.fromJson(jsonDecode(data));
  }

  bool hasUser() => _prefs.containsKey(_userKey);

  // Craving Logs
  Future<void> addCravingLog(CravingLog log) async {
    final logs = getCravingLogs();
    logs.add(log);
    await _prefs.setString(_logsKey, jsonEncode(logs.map((l) => l.toJson()).toList()));
  }

  List<CravingLog> getCravingLogs() {
    final data = _prefs.getString(_logsKey);
    if (data == null) return [];
    final List<dynamic> list = jsonDecode(data);
    return list.map((e) => CravingLog.fromJson(e)).toList();
  }

  // Stats
  int get totalCravings => getCravingLogs().length;

  int get cravingsResisted => getCravingLogs()
      .where((l) => l.outcome == 'resisted')
      .length;

  double get resistRate {
    final total = totalCravings;
    if (total == 0) return 0;
    return cravingsResisted / total;
  }

  // Reset streak (on relapse)
  Future<void> resetStreak() async {
    final user = getUser();
    if (user != null) {
      user.currentStreak = 0;
      await saveUser(user);
    }
  }

  // Clear all data
  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
