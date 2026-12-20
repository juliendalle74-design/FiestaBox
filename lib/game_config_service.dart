import 'package:cloud_firestore/cloud_firestore.dart';

class RemoteGameConfig {
  final bool enabled;
  final bool? isProOverride;

  const RemoteGameConfig({
    this.enabled = true,
    this.isProOverride,
  });
}

class GameConfigService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final Map<String, RemoteGameConfig> _configs = {};

  /// Charge la config distante depuis Firestore (collection: game_config)
  static Future<void> loadAll() async {
    try {
      final snap = await _db.collection('game_config').get();
      for (final doc in snap.docs) {
        final data = doc.data();
        _configs[doc.id] = RemoteGameConfig(
          enabled: data['enabled'] as bool? ?? true,
          isProOverride: data['isPro'] as bool?,
        );
      }
    } catch (_) {
      // Hors-ligne ou collection absente : on garde les réglages locaux
    }
  }

  /// Indique si le jeu doit être affiché sur l'accueil
  static bool isEnabled(String gameKey) {
    return _configs[gameKey]?.enabled ?? true;
  }

  /// Permet de forcer un jeu en Gratuit (false) ou VIP (true) à distance
  static bool resolveIsPro(String gameKey, bool defaultIsPro) {
    return _configs[gameKey]?.isProOverride ?? defaultIsPro;
  }
}