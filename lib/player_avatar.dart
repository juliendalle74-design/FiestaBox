import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PlayerAvatarService {
  static const String _emojiKey = 'fiesta_player_emojis';
  static const String _photoKey = 'fiesta_player_photos';

  static const List<String> funEmojis = [
    '🦁', '🦊', '🐸', '🤡', '🦄', '🐼', '🐙', '🦖',
    '👽', '😎', '🤠', '🥳', '🐯', '🐵', '🐶', '🐱',
    '🐨', '🐷', '🐺', '🦝', '🦈', '🦅', '👻', '🤖',
    '😈', '🤩', '🤪', '🥷', '🧙', '🧛', '🧜', '🦸',
  ];

  static final Random _random = Random();
  static final ImagePicker _picker = ImagePicker();

  static Map<String, String> _emojiCache = {};
  static Map<String, String> _photoCache = {};
  static final Map<String, Uint8List> _decodedPhotoCache = {};
  static bool _loaded = false;

  static Future<void> loadAll() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    final rawEmojis = prefs.getString(_emojiKey);
    final rawPhotos = prefs.getString(_photoKey);

    if (rawEmojis != null) {
      _emojiCache = Map<String, String>.from(jsonDecode(rawEmojis) as Map);
    }
    if (rawPhotos != null) {
      _photoCache = Map<String, String>.from(jsonDecode(rawPhotos) as Map);
    }
    _loaded = true;
  }

  static Future<void> _saveEmojis() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_emojiKey, jsonEncode(_emojiCache));
  }

  static Future<void> _savePhotos() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_photoKey, jsonEncode(_photoCache));
  }

  /// Retourne l'emoji du joueur (ou en génère un au hasard s'il n'en a pas encore)
  static String getEmoji(String name) {
    final key = name.trim().toLowerCase();
    if (!_emojiCache.containsKey(key)) {
      _emojiCache[key] = funEmojis[_random.nextInt(funEmojis.length)];
      _saveEmojis();
    }
    return _emojiCache[key]!;
  }

  /// Change l'emoji du joueur pour un autre aléatoire
  static Future<String> randomizeEmoji(String name) async {
    final key = name.trim().toLowerCase();
    final current = _emojiCache[key];
    String next;
    do {
      next = funEmojis[_random.nextInt(funEmojis.length)];
    } while (next == current && funEmojis.length > 1);

    _emojiCache[key] = next;
    _photoCache.remove(key); // repasse en mode emoji
    _decodedPhotoCache.remove(key);
    await _saveEmojis();
    await _savePhotos();
    return next;
  }

  /// Retourne les bytes de la photo du joueur si elle existe (avec cache mémoire)
  static Uint8List? getPhotoBytes(String name) {
    final key = name.trim().toLowerCase();
    if (_decodedPhotoCache.containsKey(key)) {
      return _decodedPhotoCache[key];
    }
    final b64 = _photoCache[key];
    if (b64 == null || b64.isEmpty) return null;
    try {
      final bytes = base64Decode(b64);
      _decodedPhotoCache[key] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  /// Prend une photo (caméra) ou choisit une image (galerie) compressée pour ne pas saturer le stockage
  static Future<bool> pickPhoto(String name, ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 240,
        maxHeight: 240,
        imageQuality: 65,
      );
      if (file == null) return false;

      final bytes = await file.readAsBytes();
      final key = name.trim().toLowerCase();
      _photoCache[key] = base64Encode(bytes);
      _decodedPhotoCache[key] = bytes;
      await _savePhotos();
      return true;
    } catch (e) {
      debugPrint('AVATAR PICK ERROR: $e');
      return false;
    }
  }

  /// Ouvre un menu simple pour choisir entre Emoji aléatoire, Caméra ou Galerie
  static Future<void> showAvatarPickerDialog(
    BuildContext context, {
    required String playerName,
    required Color primaryColor,
    required Color surfaceColor,
    required VoidCallback onUpdated,
  }) async {
    await loadAll();
    if (!context.mounted) return;

    await showModalBottomSheet(
      context: context,
      backgroundColor: surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Avatar de $playerName',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Text('🎲', style: TextStyle(fontSize: 24)),
                  title: const Text('Emoji aléatoire', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  subtitle: const Text('Change pour un nouvel emoji', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  onTap: () async {
                    await randomizeEmoji(playerName);
                    onUpdated();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.camera_alt_rounded, color: primaryColor),
                  title: const Text('Prendre un selfie', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  subtitle: const Text('Utiliser l’appareil photo', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  onTap: () async {
                    final ok = await pickPhoto(playerName, ImageSource.camera);
                    if (ok) onUpdated();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_rounded, color: Color(0xFF10B981)),
                  title: const Text('Choisir une photo', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  subtitle: const Text('Depuis la galerie', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  onTap: () async {
                    final ok = await pickPhoto(playerName, ImageSource.gallery);
                    if (ok) onUpdated();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Widget réutilisable partout dans FiestaBox
class PlayerAvatar extends StatelessWidget {
  final String name;
  final double size;
  final Color borderColor;
  final VoidCallback? onTap;

  const PlayerAvatar({
    super.key,
    required this.name,
    this.size = 42,
    this.borderColor = const Color(0xFF38BDF8),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final photoBytes = PlayerAvatarService.getPhotoBytes(name);
    final emoji = PlayerAvatarService.getEmoji(name);

    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.black.withValues(alpha: 0.45),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: ClipOval(
        child: photoBytes != null
            ? Image.memory(
                photoBytes,
                fit: BoxFit.cover,
                width: size,
                height: size,
              )
            : Center(
                child: Text(
                  emoji,
                  style: TextStyle(fontSize: size * 0.54),
                ),
              ),
      ),
    );

    if (onTap == null) return avatar;
    return GestureDetector(onTap: onTap, child: avatar);
  }
}