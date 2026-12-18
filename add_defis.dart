import 'dart:convert';
import 'dart:io';

void main() {
  final file = File('data/defi_ou_lautre.json');
  if (!file.existsSync()) {
    print('❌ Fichier introuvable : data/defi_ou_lautre.json');
    return;
  }

  // 1. Charge les paires existantes
  final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  final paires = (data['paires'] as List).cast<Map<String, dynamic>>();

  // Garde en mémoire les textes déjà présents (en minuscules pour éviter les faux doublons)
  final existingA = paires.map((p) => (p['defiA'] as String).trim().toLowerCase()).toSet();
  final existingB = paires.map((p) => (p['defiB'] as String).trim().toLowerCase()).toSet();

  // 2. Ajoute tes nouveaux défis ici (tu peux en mettre 10, 50, 500...)
  final nouveauxDefis = <Map<String, dynamic>>[
    {
      'defiA': "Fais 10 secondes de moonwalk à travers la pièce.",
      'sipsA': 2,
      'defiB': "Envoie un vocal à ton 2e contact en disant « J'ai perdu mon pingouin ».",
      'sipsB': 4,
      'tags': ['classique'],
    },
    {
      'defiA': "Échange tes chaussures avec la personne à ta gauche pour 2 tours.",
      'sipsA': 2,
      'defiB': "Laisse le groupe lire le dernier message envoyé dans tes DM Insta.",
      'sipsB': 5,
      'tags': ['classique'],
    },
    // Tu peux continuer la liste ici...
  ];

  // 3. Ajoute uniquement ceux qui n'existent pas encore
  int ajoutes = 0;
  int ignores = 0;
  int nextId = paires.length + 1;

  for (final d in nouveauxDefis) {
    final normA = (d['defiA'] as String).trim().toLowerCase();
    final normB = (d['defiB'] as String).trim().toLowerCase();

    if (existingA.contains(normA) || existingB.contains(normB)) {
      ignores++;
      continue;
    }

    paires.add({
      'id': 'dol_$nextId',
      'defiA': d['defiA'],
      'sipsA': d['sipsA'],
      'defiB': d['defiB'],
      'sipsB': d['sipsB'],
      'tags': d['tags'] ?? ['classique'],
    });
    existingA.add(normA);
    existingB.add(normB);
    nextId++;
    ajoutes++;
  }

  // 4. Sauvegarde le JSON mis à jour
  const encoder = JsonEncoder.withIndent('  ');
  file.writeAsStringSync(encoder.convert({'paires': paires}));

  print('✅ Terminé !');
  print(' - Nouveaux défis ajoutés : $ajoutes');
  print(' - Doublons ignorés       : $ignores');
  print(' - Total dans le JSON     : ${paires.length} paires');
}