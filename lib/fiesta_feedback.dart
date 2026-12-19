import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class FiestaFeedback {
  static const String _kHaptics = 'fiesta_pref_haptics';
  static const String _kKeepAwake = 'fiesta_pref_keep_awake';
  static const String _kDefaultRounds = 'fiesta_pref_default_rounds';
  static const String _kPlayersKey = 'fiesta_saved_players';

  static Future<bool> getHaptics() async =>
      (await SharedPreferences.getInstance()).getBool(_kHaptics) ?? true;
  static Future<void> setHaptics(bool v) async =>
      (await SharedPreferences.getInstance()).setBool(_kHaptics, v);

  static Future<bool> getKeepAwake() async =>
      (await SharedPreferences.getInstance()).getBool(_kKeepAwake) ?? true;
  static Future<void> setKeepAwake(bool v) async {
    await (await SharedPreferences.getInstance()).setBool(_kKeepAwake, v);
    await applyWakelock(v);
  }

  static Future<int?> getDefaultRounds() async {
    final val = (await SharedPreferences.getInstance()).getInt(_kDefaultRounds);
    if (val == null) return 50;
    return val == 0 ? null : val;
  }

  static Future<void> setDefaultRounds(int? rounds) async =>
      (await SharedPreferences.getInstance()).setInt(_kDefaultRounds, rounds ?? 0);

  static String get playersKey => _kPlayersKey;

  static Future<void> vibrateLight() async {
    if (await getHaptics()) await HapticFeedback.lightImpact();
  }

  static Future<void> vibrateMedium() async {
    if (await getHaptics()) await HapticFeedback.mediumImpact();
  }

  static Future<void> vibrateError() async {
    if (await getHaptics()) await HapticFeedback.heavyImpact();
  }

  static Future<void> applyWakelock([bool? forcedValue]) async {
    final enabled = forcedValue ?? await getKeepAwake();
    try {
      if (enabled) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } catch (_) {}
  }
}