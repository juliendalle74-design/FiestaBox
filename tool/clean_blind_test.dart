import 'dart:convert';
import 'dart:io';

/// Mots-clés indésirables (hors-sujet, Noël, parodies, covers, etc.)
const List<String> _bannedKeywords = [
  'santa',
  'christmas',
  'noël',
  'noel',
  'xmas',
  'parodie',
  'karaoke',
  'lullabeats',
  'piano rendition',
  'cours de langue',
  'méditation',
  'meditation',
  'remastered',
  'remasterisé',
  'live at',
  'live au',
  'live à',
  'live in',
  'en vivo',
  'ao vivo',
  'version longue',
  'gtavi',
];

void main(List<String> args) {
  final targetPath =
      args.isNotEmpty ? args.first : 'assets/data/blind_test/musique.json';
  final file = File(targetPath);

  if (!file.existsSync()) {
    print('❌ Fichier introuvable : $targetPath');
    return;
  }

  final raw = file.readAsStringSync();
  final decoded = jsonDecode(raw);
  if (decoded is! List) {
    print('❌ Le fichier JSON doit contenir une liste.');
    return;
  }

  final seen = <String>{};
  final cleaned = <Map<String, dynamic>>[];
  int removedBanned = 0;
  int removedDupes = 0;

  for (final item in decoded.whereType()) {
    final map = Map<String, dynamic>.from(item);
    final title = (map['title'] ?? '').toString().trim();
    final artist = (map['artist'] ?? '').toString().trim();
    final label = (map['label'] ?? '').toString().trim();

    final lowerAll = '$title $artist'.toLowerCase();

    // 1. Supprime les titres hors-sujet / Noël / parodies / live
    if (_bannedKeywords.any((kw) => lowerAll.contains(kw))) {
      removedBanned++;
      continue;
    }

    // 2. Supprime les doublons (même titre + même artiste)
    final key = '${artist.toLowerCase()}|${title.toLowerCase()}';
    if (!seen.add(key)) {
      removedDupes++;
      continue;
    }

    cleaned.add(map);
  }

  final backupPath = targetPath.replaceFirst('.json', '.backup.json');
  File(backupPath).writeAsStringSync(raw);

  const encoder = JsonEncoder.withIndent('  ');
  file.writeAsStringSync('${encoder.convert(cleaned)}\n');

  print('📦 Avant : ${decoded.length} titres');
  print('🗑️  Supprimés (hors-sujet/Noël/live) : $removedBanned');
  print('🗑️  Doublons supprimés : $removedDupes');
  print('✅ Après : ${cleaned.length} titres propres dans $targetPath');
}