import 'dart:convert';
import 'dart:io';
import 'dart:math';

final _rng = Random();
const _encoder = JsonEncoder.withIndent('  ');

void main() {
  Directory('data').createSync(recursive: true);

  print('🚀 Lancement du boost automatique sur tous les modes...\n');

  boostActionVerite(targetAdd: 100);
  boostTuPreferes();
  boostQuitteOuDouble();
  boostChrono(targetAdd: 100);
  boostUndercover(targetAdd: 50);
  boostDefiOuLautre(targetAdd: 100);

  print('\n✅ Terminé ! Tous tes fichiers dans data/ ont été enrichis sans répétitions.');
}

// =======================================================
// UTILITAIRES
// =======================================================
Map<String, dynamic> _readJson(String path, Map<String, dynamic> defaultValue) {
  final file = File(path);
  if (!file.existsSync()) return defaultValue;
  try {
    final decoded = jsonDecode(file.readAsStringSync());
    if (decoded is Map<String, dynamic>) return decoded;
    return defaultValue;
  } catch (_) {
    return defaultValue;
  }
}

List<Map<String, dynamic>> _readList(Map<String, dynamic> data, String key) {
  final raw = data[key];
  if (raw is! List) return [];
  return raw
      .whereType<Map<String, dynamic>>()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();
}

void _writeJson(String path, Map<String, dynamic> data) {
  File(path).writeAsStringSync(_encoder.convert(data));
}

String _pick(List<String> list) => list[_rng.nextInt(list.length)];

// =======================================================
// 1. ACTION / VÉRITÉ
// =======================================================
void boostActionVerite({required int targetAdd}) {
  const path = 'data/action_verite.json';
  final data = _readJson(path, {'actions': [], 'verites': []});
  final actions = _readList(data, 'actions');
  final verites = _readList(data, 'verites');

  final existingAct =
      actions.map((e) => e['text'].toString().toLowerCase().trim()).toSet();
  final existingVer =
      verites.map((e) => e['text'].toString().toLowerCase().trim()).toSet();

  final cibles = [
    'le joueur à ta gauche',
    'le joueur à ta droite',
    'la personne en face de toi',
    'la personne la plus jeune',
    'la personne la plus grande',
    'ton voisin',
  ];
  final durees = [
    '15 secondes',
    '20 secondes',
    '30 secondes',
    '45 secondes',
    '1 minute',
    '2 tours',
  ];
  final accents = [
    'québécois',
    'belge',
    'italien',
    'anglais',
    'pirate',
    'robot',
    'commentateur sportif',
  ];

  final actionsTemplates = <String Function()>[
    () => 'Imite ${_pick(cibles)} pendant ${_pick(durees)}.',
    () => 'Parle avec un accent ${_pick(accents)} pendant ${_pick(durees)}.',
    () =>
        'Fais ${5 + _rng.nextInt(15)} ${_pick(['squats', 'pompes', 'sauts sur place', 'tours sur toi-même'])}.',
    () =>
        'Regarde ${_pick(cibles)} dans les yeux sans rire pendant ${_pick(durees)}.',
    () =>
        'Chante le refrain d’une chanson choisie par ${_pick(cibles)} pendant ${_pick(durees)}.',
    () =>
        'Échange ta place avec ${_pick(cibles)} pendant ${_pick(['2 tours', '3 tours', 'la manche'])}.',
    () => 'Fais un compliment ultra exagéré à ${_pick(cibles)}.',
    () => 'Danse sans musique devant tout le monde pendant ${_pick(durees)}.',
    () =>
        'Mime ${_pick(['un pingouin', 'un astronaute', 'un zombie', 'un serveur en panique', 'un robot en panne'])} pendant ${_pick(durees)}.',
  ];

  final veritesTemplates = <String Function()>[
    () =>
        'Quel est le plus gros mensonge que tu aies dit à ${_pick(['tes parents', 'ton ex', 'un ami', 'ton boss', 'quelqu’un ici'])} ?',
    () =>
        'Quelle est la chose la plus gênante que tu aies faite ${_pick(['en soirée', 'cette semaine', 'en vacances', 'au lycée', 'ce mois-ci'])} ?',
    () =>
        'As-tu déjà fait semblant de ${_pick(['connaître une chanson', 'être malade', 'avoir compris une blague', 'écouter quelqu’un'])} ?',
    () =>
        'Qui autour de la table aurait le plus de chances de ${_pick(['devenir célèbre', 'perdre ses clés', 'se perdre en ville', 'survivre sur une île déserte'])} ?',
    () =>
        'Quelle est la pire excuse que tu aies inventée pour ${_pick(['annuler une soirée', 'arriver en retard', 'ne pas répondre à un message'])} ?',
    () =>
        'Quel est ton plus grand regret ${_pick(['de cette année', 'amical', 'amoureux', 'financier'])} ?',
  ];

  int addedAct = 0;
  int addedVer = 0;
  int attempts = 0;

  while (addedAct < targetAdd ~/ 2 && attempts < targetAdd * 10) {
    attempts++;
    final text = actionsTemplates[_rng.nextInt(actionsTemplates.length)]();
    if (existingAct.add(text.toLowerCase())) {
      actions.add({
        'id': 'act_${actions.length + 1}',
        'text': text,
        'tags': ['classique'],
      });
      addedAct++;
    }
  }

  attempts = 0;
  while (addedVer < targetAdd ~/ 2 && attempts < targetAdd * 10) {
    attempts++;
    final text = veritesTemplates[_rng.nextInt(veritesTemplates.length)]();
    if (existingVer.add(text.toLowerCase())) {
      verites.add({
        'id': 'ver_${verites.length + 1}',
        'text': text,
        'tags': ['classique'],
      });
      addedVer++;
    }
  }

  _writeJson(path, {'actions': actions, 'verites': verites});
  print(
      '• Action/Vérité   : +$addedAct actions, +$addedVer vérités (Total : ${actions.length + verites.length})');
}

// =======================================================
// 2. TU PRÉFÈRES (ZÉRO RÉPÉTITION DE PHRASE)
// =======================================================
void boostTuPreferes() {
  const path = 'data/tu_preferes.json';
  final data = _readJson(path, {'dilemmes': []});
  final dilemmes = _readList(data, 'dilemmes');

  final usedPhrases = <String>{};
  for (final e in dilemmes) {
    usedPhrases.add(e['a'].toString().toLowerCase().trim());
    usedPhrases.add(e['b'].toString().toLowerCase().trim());
  }

  final newDilemmas = [
    {'a': 'découvrir un secret choquant sur ton meilleur ami', 'b': 'que ton meilleur ami découvre ton plus grand secret', 'sips': 4, 'tags': ['secrets']},
    {'a': 'savoir ce que tous tes amis pensent vraiment de toi', 'b': 'savoir ce que tous tes collègues pensent de toi', 'sips': 3, 'tags': ['secrets']},
    {'a': 'être forcé de dire oui à toutes les questions pendant 24h', 'b': 'être forcé de dire non à tout pendant 24h', 'sips': 3, 'tags': ['fun']},
    {'a': 'savoir exactement quand tu vas mourir', 'b': 'savoir exactement comment tu vas mourir', 'sips': 4, 'tags': ['psychologie']},
    {'a': 'lire les journaux intimes de tous tes ex', 'b': 'que tous tes ex lisent tes conversations actuelles', 'sips': 4, 'tags': ['amour']},
    {'a': 'ne plus jamais manger de fromage', 'b': 'ne plus jamais manger de chocolat', 'sips': 3, 'tags': ['food']},
    {'a': 'ne plus jamais manger de frites', 'b': 'ne plus jamais manger de pâtes', 'sips': 3, 'tags': ['food']},
    {'a': 'pouvoir remonter le temps de 10 secondes', 'b': 'pouvoir stopper le temps pendant 10 secondes', 'sips': 3, 'tags': ['pouvoirs']},
    {'a': 'parler toutes les langues humaines parfaitement', 'b': 'parler et comprendre tous les animaux', 'sips': 2, 'tags': ['pouvoirs']},
    {'a': 'marcher sur un Lego chaque matin au réveil', 'b': 'te cogner le petit orteil chaque soir', 'sips': 3, 'tags': ['absurde']},
    {'a': 'être bloqué sur une île déserte avec ton ex', 'b': 'être bloqué sur une île déserte tout seul', 'sips': 3, 'tags': ['amour']},
    {'a': 'ne plus jamais voir la mer de ta vie', 'b': 'ne plus jamais voir la montagne de ta vie', 'sips': 2, 'tags': ['voyage']},
    {'a': 'travailler pour un patron tyran mais très bien payé', 'b': 'travailler pour un patron adorable mais au SMIC', 'sips': 2, 'tags': ['travail']},
    {'a': 'être propulsé dans GTA avec 5 étoiles', 'b': 'être propulsé dans Dark Souls sans armes', 'sips': 4, 'tags': ['gaming']},
    {'a': 'posséder la DeLorean de Retour vers le Futur', 'b': 'posséder la Batmobile de Batman', 'sips': 2, 'tags': ['cinema']},
    {'a': 'avoir Jarvis comme assistant vocal', 'b': 'avoir un Pokémon compagnon dans la vraie vie', 'sips': 2, 'tags': ['popculture']},
    {'a': 'pouvoir traverser les murs', 'b': 'pouvoir marcher sur l’eau', 'sips': 2, 'tags': ['pouvoirs']},
    {'a': 'toujours arriver 1 heure en avance', 'b': 'toujours arriver 15 minutes en retard', 'sips': 2, 'tags': ['quotidien']},
    {'a': 'vivre sans chauffage en hiver', 'b': 'vivre sans clim ni ventilateur en été', 'sips': 2, 'tags': ['quotidien']},
    {'a': 'avoir une batterie toujours bloquée à 10%', 'b': 'avoir un écran de téléphone fissuré à vie', 'sips': 2, 'tags': ['tech']},
  ];

  int added = 0;
  for (final d in newDilemmas) {
    final a = d['a'].toString().toLowerCase().trim();
    final b = d['b'].toString().toLowerCase().trim();
    if (a == b || usedPhrases.contains(a) || usedPhrases.contains(b)) {
      continue;
    }
    usedPhrases.add(a);
    usedPhrases.add(b);
    dilemmes.add({
      'id': 'tp_${dilemmes.length + 1}',
      'a': d['a'],
      'b': d['b'],
      'sips': d['sips'] ?? 3,
      'tags': d['tags'] ?? ['classique'],
    });
    added++;
  }

  _writeJson(path, {'dilemmes': dilemmes});
  print('• Tu préfères     : +$added dilemmes uniques (Total : ${dilemmes.length})');
}

// =======================================================
// 3. QUITTE OU DOUBLE (GÉNÉRATEUR DE COMBINAISONS)
// =======================================================
void boostQuitteOuDouble() {
  const path = 'data/quitte_ou_double.json';
  final data = _readJson(path, {'facile': [], 'moyen': [], 'difficile': []});

  final facile = (data['facile'] is List)
      ? (data['facile'] as List).map((e) => e.toString()).toList()
      : <String>[];
  final moyen = (data['moyen'] is List)
      ? (data['moyen'] as List).map((e) => e.toString()).toList()
      : <String>[];
  final difficile = (data['difficile'] is List)
      ? (data['difficile'] as List).map((e) => e.toString()).toList()
      : <String>[];

  final seenFacile = facile.map((e) => e.toLowerCase().trim()).toSet();
  final seenMoyen = moyen.map((e) => e.toLowerCase().trim()).toSet();
  final seenDifficile = difficile.map((e) => e.toLowerCase().trim()).toSet();

  final cibles = [
    'le joueur à ta gauche',
    'le joueur à ta droite',
    'la personne en face de toi',
    'tout le groupe',
  ];
  final durees = ['10 secondes', '15 secondes', '20 secondes', '30 secondes'];

  final genFacile = <String Function()>[
    () =>
        'Cite 3 ${_pick(['fruits', 'capitales', 'sports', 'films', 'marques', 'animaux', 'pays', 'séries', 'couleurs', 'objets de cuisine'])} en moins de 5 secondes.',
    () =>
        'Fais ${3 + _rng.nextInt(7)} ${_pick(['sauts sur place', 'clins d’œil', 'high fives', 'squats'])} avec ${_pick(cibles)}.',
    () =>
        'Imite ${_pick(['un canard', 'un chat', 'un robot', 'un zombie', 'un lion', 'un singe'])} pendant ${_pick(durees)}.',
    () => 'Fais un compliment sincère à ${_pick(cibles)}.',
  ];

  final genMoyen = <String Function()>[
    () =>
        'Parle avec un accent ${_pick(['québécois', 'belge', 'italien', 'anglais', 'pirate', 'espagnol'])} pendant ${_pick(['30 secondes', '1 minute', 'le tour suivant'])}.',
    () =>
        'Raconte ${_pick(['ta pire excuse', 'ton pire râteau', 'ton plus gros moment de gêne', 'ton pire achat inutile', 'ton rêve le plus bizarre'])} devant tout le monde.',
    () =>
        'Fais ${15 + _rng.nextInt(15)} ${_pick(['squats', 'pompes', 'fentes', 'jumping jacks'])} en comptant à voix haute.',
    () =>
        'Fais deviner ${_pick(['un film', 'un métier', 'un animal', 'un sport'])} à ${_pick(cibles)} uniquement en mimant.',
  ];

  final genDifficile = <String Function()>[
    () =>
        'Garde la position de ${_pick(['la chaise contre le mur', 'la planche sur les coudes', 'l’équilibre sur un pied'])} pendant ${_pick(['45 secondes', '1 minute', '1 minute 15'])}.',
    () =>
        'Laisse ${_pick(cibles)} choisir ${_pick(['ta prochaine photo de profil pendant 10 min', 'le prochain son que tu chantes', 'la dernière photo que tu dois montrer', 'ton prochain message vocal'])}.',
    () =>
        'Révèle ${_pick(['le plus gros mensonge que tu aies dit ici', 'un secret que personne ne connaît autour de la table', 'la pire bêtise que tu aies faite en soirée'])}.',
  ];

  int addFrom(List<String> target, Set<String> seen, List<String Function()> gens, int goal) {
    int added = 0;
    int attempts = 0;
    while (added < goal && attempts < goal * 15) {
      attempts++;
      final item = gens[_rng.nextInt(gens.length)]();
      if (seen.add(item.toLowerCase().trim())) {
        target.add(item);
        added++;
      }
    }
    return added;
  }

  final addedF = addFrom(facile, seenFacile, genFacile, 40);
  final addedM = addFrom(moyen, seenMoyen, genMoyen, 40);
  final addedD = addFrom(difficile, seenDifficile, genDifficile, 30);

  _writeJson(path, {'facile': facile, 'moyen': moyen, 'difficile': difficile});
  print(
      '• Quitte ou Double: +$addedF facile, +$addedM moyen, +$addedD difficile (Total : ${facile.length + moyen.length + difficile.length})');
}

// =======================================================
// 4. CHRONO 5s
// =======================================================
void boostChrono({required int targetAdd}) {
  const path = 'data/chrono.json';
  final data = _readJson(path, {'themes': []});
  final themes = _readList(data, 'themes');
  final existing =
      themes.map((e) => e['text'].toString().toLowerCase().trim()).toSet();

  final prefixes = ['Cite 3', 'Nomme 3', 'Donne vite 3', 'Trouve 3'];
  final cats = [
    'objets rouges',
    'marques de chaussures',
    'films d’action',
    'dessins animés',
    'plats d’hiver',
    'fruits exotiques',
    'villes européennes',
    'excuses bidon',
    'trucs qui font peur',
    'sports d’eau',
    'métiers insolites',
    'choses froides',
    'trucs qu’on perd tout le temps',
    'applis de téléphone',
    'stars de foot',
  ];
  final letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');

  int added = 0;
  int attempts = 0;
  while (added < targetAdd && attempts < targetAdd * 15) {
    attempts++;
    final text = _rng.nextBool()
        ? '${_pick(prefixes)} ${_pick(cats)}'
        : '${_pick(prefixes)} ${_pick(['prénoms', 'villes', 'animaux', 'objets', 'aliments', 'métiers'])} commençant par ${_pick(letters)}';
    if (existing.add(text.toLowerCase())) {
      themes.add({
        'id': 'ch_${themes.length + 1}',
        'text': text,
        'tags': ['classique'],
      });
      added++;
    }
  }

  _writeJson(path, {'themes': themes});
  print('• Chrono 5s       : +$added thèmes (Total : ${themes.length})');
}

// =======================================================
// 5. UNDERCOVER
// =======================================================
void boostUndercover({required int targetAdd}) {
  const path = 'data/undercover.json';
  final data = _readJson(path, {'paires': []});
  final paires = _readList(data, 'paires');
  final existing =
      paires.map((e) => '${e['civil']}|${e['undercover']}'.toLowerCase()).toSet();

  final newPairs = [
    ['Croissant', 'Pain au chocolat'],
    ['Thé', 'Tisane'],
    ['Moto', 'Scooter'],
    ['Canard', 'Oie'],
    ['Mouton', 'Chèvre'],
    ['Dauphin', 'Requin'],
    ['Aigle', 'Faucon'],
    ['Abeille', 'Guêpe'],
    ['Glace', 'Sorbet'],
    ['Baguette', 'Ficelle'],
    ['Chaussure', 'Pantoufle'],
    ['Pantalon', 'Short'],
    ['Chemise', 'T-shirt'],
    ['Robe', 'Jupe'],
    ['Gant', 'Moufle'],
    ['Écharpe', 'Foulard'],
    ['Bague', 'Bracelet'],
    ['Collier', 'Pendentif'],
    ['Lampe', 'Bougie'],
    ['Tapis', 'Moquette'],
    ['Rideau', 'Store'],
    ['Coussin', 'Oreiller'],
    ['Bouteille', 'Carafe'],
    ['Tasse', 'Mug'],
    ['Verre', 'Chope'],
    ['Piscine', 'Jacuzzi'],
    ['Sauna', 'Hammam'],
    ['Forêt', 'Jungle'],
    ['Désert', 'Plage'],
    ['Lac', 'Étang'],
    ['Rivière', 'Fleuve'],
    ['Pont', 'Tunnel'],
    ['Gare', 'Aéroport'],
    ['Bus', 'Tramway'],
    ['Camion', 'Fourgon'],
    ['Bateau', 'Yacht'],
  ];

  int added = 0;
  for (final pair in newPairs) {
    if (added >= targetAdd) break;
    final key = '${pair[0]}|${pair[1]}'.toLowerCase();
    if (existing.add(key)) {
      paires.add({
        'id': 'uc_${paires.length + 1}',
        'civil': pair[0],
        'undercover': pair[1],
        'tags': ['classique'],
      });
      added++;
    }
  }

  _writeJson(path, {'paires': paires});
  print('• Undercover      : +$added paires (Total : ${paires.length})');
}

// =======================================================
// 6. CE DÉFI OU L'AUTRE
// =======================================================
void boostDefiOuLautre({required int targetAdd}) {
  const path = 'data/defi_ou_lautre.json';
  final data = _readJson(path, {'paires': []});
  final paires = _readList(data, 'paires');
  final existing =
      paires.map((e) => '${e['defiA']}|${e['defiB']}'.toLowerCase()).toSet();

  final defiSoft = <String Function()>[
    () =>
        'Fais ${5 + _rng.nextInt(15)} ${_pick(['squats', 'pompes', 'sauts sur place', 'fentes'])}.',
    () =>
        'Imite ${_pick(['un robot', 'un chat', 'un canard', 'un dinosaure', 'un chanteur d’opéra'])} pendant ${_pick(['10s', '15s', '20s'])}.',
    () =>
        'Cite 3 ${_pick(['fruits', 'capitales', 'films', 'marques', 'animaux', 'sports'])} en 5 secondes.',
    () =>
        'Fais un compliment à ${_pick(['la personne à ta gauche', 'la personne à ta droite', 'tout le monde'])}.',
  ];

  final defiHard = <String Function()>[
    () =>
        'Laisse ${_pick(['le groupe', 'ton voisin de gauche', 'ton voisin de droite'])} regarder ta dernière ${_pick(['recherche Google', 'photo enregistrée', 'note privée', 'musique écoutée'])}.',
    () =>
        'Avoue ${_pick(['ton pire râteau', 'ton plus gros mensonge récent', 'ta pire excuse pour annuler une soirée', 'ton plus gros achat inutile'])}.',
    () =>
        'Envoie un emoji ${_pick(['❤️', '😂', '🤡', '👀'])} au ${_pick(['2e', '3e', '4e'])} contact de ton téléphone.',
    () =>
        'Parle avec un accent ${_pick(['belge', 'québécois', 'italien', 'pirate'])} jusqu’à ton prochain tour.',
  ];

  int added = 0;
  int attempts = 0;
  while (added < targetAdd && attempts < targetAdd * 15) {
    attempts++;
    final a = defiSoft[_rng.nextInt(defiSoft.length)]();
    final b = defiHard[_rng.nextInt(defiHard.length)]();
    final key = '$a|$b'.toLowerCase();
    if (existing.add(key)) {
      paires.add({
        'id': 'dol_${paires.length + 1}',
        'defiA': a,
        'sipsA': 1 + _rng.nextInt(2),
        'defiB': b,
        'sipsB': 3 + _rng.nextInt(3),
        'tags': ['classique'],
      });
      added++;
    }
  }

  _writeJson(path, {'paires': paires});
  print('• Défi/L\'autre    : +$added paires (Total : ${paires.length})');
}