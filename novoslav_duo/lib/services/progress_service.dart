
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class ProgressService {
  static const _keyScript = 'selected_script';
  static const _keyXP = 'xp';
  static const _keyCompletedPrefix = 'completed_';

  Future<void> setScript(Script s) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyScript, scriptToString(s));
  }

  Future<Script> getScript() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getString(_keyScript) ?? 'latin';
    return scriptFromString(v);
  }

  Future<int> getXP() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyXP) ?? 0;
  }

  Future<void> addXP(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_keyXP) ?? 0;
    await prefs.setInt(_keyXP, current + amount);
  }

  Future<void> setCompleted(String lessonId, bool done) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_keyCompletedPrefix$lessonId', done);
  }

  Future<bool> isCompleted(String lessonId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('$_keyCompletedPrefix$lessonId') ?? false;
  }
}
