import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class FiestaFeedback {
  static const String _kSound = 'fiesta_pref_sound';
  static const String _kHaptics = 'fiesta_pref_haptics';
  static const String _kKeepAwake = 'fiesta_pref_keep_awake';
  static const String _kDefaultRounds = 'fiesta_pref_default_rounds';
  static const String _kPlayersKey = 'fiesta_saved_players';

  static const String _audioJsonUrl =
      'https://raw.githubusercontent.com/juliendalle74-design/FiestaBox/refs/heads/main/data/audio.json';

  static final AudioPlayer _bgmPlayer = AudioPlayer();
  static bool _isAudioConfigured = false;
  static Map<String, dynamic>? _remoteAudioConfig;

  // Fallback intégré si le JSON distant n'est pas encore en ligne
  static const Map<String, String> _fallbackAudioUrls = {
    'noel': 'https://cdn.pixabay.com/download/audio/2022/11/22/audio_febc508520.mp3',
    'nouvel_an': 'https://cdn.pixabay.com/download/audio/2022/01/18/audio_d0a13f69d2.mp3',
    'aurore_hivernale': 'https://cdn.pixabay.com/download/audio/2022/05/27/audio_1808fbf07a.mp3',
    'sports_d_hiver': 'https://cdn.pixabay.com/download/audio/2022/03/15/audio_115b9b49c4.mp3',
    'nouvel_an_chinois': 'https://cdn.pixabay.com/download/audio/2022/08/02/audio_884fe92c21.mp3',
    'saint_valentin': 'https://cdn.pixabay.com/download/audio/2022/02/07/audio_d1718ab41b.mp3',
    'pirate': 'https://cdn.pixabay.com/download/audio/2022/03/10/audio_c8c8a73467.mp3',
    'casino': 'https://cdn.pixabay.com/download/audio/2022/01/18/audio_d0a13f69d2.mp3',
    'cinema': 'https://cdn.pixabay.com/download/audio/2022/05/27/audio_1808fbf07a.mp3',
    'football': 'https://cdn.pixabay.com/download/audio/2022/10/25/audio_946b0939c8.mp3',
    'annees_2000': 'https://cdn.pixabay.com/download/audio/2022/03/15/audio_115b9b49c4.mp3',
    'campus': 'https://cdn.pixabay.com/download/audio/2022/08/02/audio_884fe92c21.mp3',
    'voyage': 'https://cdn.pixabay.com/download/audio/2022/02/07/audio_d1718ab41b.mp3',
    'apocalypse': 'https://cdn.pixabay.com/download/audio/2022/01/20/audio_3f8c2a5b6a.mp3',
  };

  // --- LECTURE / ÉCRITURE DES PRÉFÉRENCES ---
  static Future<bool> getSound() async =>
      (await SharedPreferences.getInstance()).getBool(_kSound) ?? true;
  static Future<void> setSound(bool v) async {
    await (await SharedPreferences.getInstance()).setBool(_kSound, v);
    if (!v) await stopMusic();
  }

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

  // --- VIBRATIONS ---
  static Future<void> vibrateLight() async {
    if (await getHaptics()) {
      await HapticFeedback.lightImpact();
    }
  }

  static Future<void> vibrateMedium() async {
    if (await getHaptics()) {
      await HapticFeedback.mediumImpact();
    }
  }

  static Future<void> vibrateError() async {
    if (await getHaptics()) {
      await HapticFeedback.heavyImpact();
    }
  }

  // --- ÉCRAN ALLUMÉ ---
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

  // --- CHARGEMENT DU CATALOGUE AUDIO EN LIGNE ---
  static void clearAudioCache() {
    _remoteAudioConfig = null;
  }

  static Future<void> _loadRemoteAudioConfig() async {
    if (_remoteAudioConfig != null) return;
    final prefs = await SharedPreferences.getInstance();
    const cacheKey = 'cache_audio_config';

    try {
      final res = await http
          .get(Uri.parse(_audioJsonUrl))
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final raw = utf8.decode(res.bodyBytes);
        await prefs.setString(cacheKey, raw);
        _remoteAudioConfig = jsonDecode(raw) as Map<String, dynamic>;
        return;
      } else {
        debugPrint('AUDIO CONFIG HTTP ${res.statusCode}');
      }
    } catch (e) {
      debugPrint('AUDIO CONFIG ERROR: $e');
    }

    final cached = prefs.getString(cacheKey);
    if (cached != null) {
      try {
        _remoteAudioConfig = jsonDecode(cached) as Map<String, dynamic>;
      } catch (_) {}
    }
  }

  static String _normalizeKey(String name) {
    return name
        .toLowerCase()
        .replaceAll(RegExp(r'[éèêë]'), 'e')
        .replaceAll(RegExp(r'[àâä]'), 'a')
        .replaceAll(RegExp(r'[îï]'), 'i')
        .replaceAll(RegExp(r'[ôö]'), 'o')
        .replaceAll(RegExp(r'[ùûü]'), 'u')
        .replaceAll('ç', 'c')
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }

  static Future<String?> _resolveAudioUrl(String themeName) async {
    await _loadRemoteAudioConfig();
    final key = _normalizeKey(themeName);

    if (_remoteAudioConfig != null) {
      final saisons = _remoteAudioConfig!['saisons'];
      if (saisons is Map && saisons[key] is String) {
        return saisons[key] as String;
      }
      final packs = _remoteAudioConfig!['packs_vip'];
      if (packs is Map && packs[key] is String) {
        return packs[key] as String;
      }
      if (_remoteAudioConfig!['default'] is String) {
        return _remoteAudioConfig!['default'] as String;
      }
    }

    return _fallbackAudioUrls[key] ?? _fallbackAudioUrls['noel'];
  }

  // --- MUSIQUE D'AMBIANCE PAR THÈME / PACK ---
  static Future<void> playThemeMusic(String themeName) async {
    if (!await getSound()) return;
    final url = await _resolveAudioUrl(themeName);
    if (url == null || url.isEmpty) return;

    try {
      debugPrint('AUDIO PLAY [$themeName] -> $url');
      if (!_isAudioConfigured) {
        await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
        await _bgmPlayer.setVolume(0.35);
        _isAudioConfigured = true;
      }
      await _bgmPlayer.stop();
      await _bgmPlayer.play(UrlSource(url));
    } catch (e) {
      debugPrint('AUDIO PLAY ERROR [$themeName]: $e');
    }
  }

  static Future<void> stopMusic() async {
    try {
      await _bgmPlayer.stop();
    } catch (_) {}
  }
}