import 'dart:convert';
import 'dart:io';
import 'dart:math';

final _rng = Random();
const _encoder = JsonEncoder.withIndent('  ');

void main(List<String> args) {
  Directory('data').createSync(recursive: true);

  // Sépare les filtres texte (ex: "roulette") et le nombre optionnel (ex: "50")
  final filters = args
      .where((a) => int.tryParse(a) == null)
      .map((a) => a.toLowerCase().trim())
      .where((a) => a.isNotEmpty)
      .toList();

  final numberArg = args.firstWhere(
    (a) => int.tryParse(a) != null,
    orElse: () => '',
  );
  final int? customCount = int.tryParse(numberArg);

  bool shouldRun(String name) =>
      filters.isEmpty || filters.any((f) => name.contains(f));

  print(
    filters.isEmpty
        ? '🚀 Lancement du boost automatique sur tous les modes${customCount != null ? ' (+$customCount par jeu)' : ''}...\n'
        : '🎯 Boost filtré sur : ${filters.join(', ')}${customCount != null ? ' (+$customCount)' : ''}\n',
  );

  if (shouldRun('action')) boostActionVerite(targetAdd: customCount ?? 100);
  if (shouldRun('preferes')) boostTuPreferes(targetAdd: customCount ?? 100);
  if (shouldRun('quitte')) boostQuitteOuDouble(targetAdd: customCount ?? 100);
  if (shouldRun('chrono')) boostChrono(targetAdd: customCount ?? 100);
  if (shouldRun('undercover')) boostUndercover(targetAdd: customCount ?? 100);
  if (shouldRun('defi')) boostDefiOuLautre(targetAdd: customCount ?? 100);
  if (shouldRun('bombe')) boostBombe(targetAdd: customCount ?? 100);
  if (shouldRun('roulette')) boostRoulette(targetAdd: customCount ?? 100);
  if (shouldRun('tribunal')) boostTribunal(targetAdd: customCount ?? 100);

  print('\n✅ Terminé !');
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

  while (addedAct < targetAdd ~/ 2 && attempts < targetAdd * 25) {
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
  while (addedVer < targetAdd ~/ 2 && attempts < targetAdd * 25) {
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
// 2. TU PRÉFÈRES (ZÉRO RÉPÉTITION DE PAIRE A|B)
// =======================================================
void boostTuPreferes({required int targetAdd}) {
  const path = 'data/tu_preferes.json';
  final data = _readJson(path, {'dilemmes': []});
  final dilemmes = _readList(data, 'dilemmes');

  final existingPairs = dilemmes
      .map((e) => '${e['a']}|${e['b']}'.toLowerCase().trim())
      .toSet();

  final optionsA = [
    'découvrir un secret choquant sur ton meilleur ami',
    'savoir ce que tous tes amis pensent vraiment de toi',
    'être forcé de dire oui à tout pendant 24h',
    'savoir exactement quand tu vas mourir',
    'lire les journaux intimes de tous tes ex',
    'ne plus jamais manger de fromage',
    'ne plus jamais manger de frites',
    'pouvoir remonter le temps de 10 secondes',
    'parler toutes les langues humaines parfaitement',
    'marcher sur un Lego chaque matin au réveil',
    'être bloqué sur une île déserte avec ton ex',
    'ne plus jamais voir la mer de ta vie',
    'travailler pour un patron tyran mais très bien payé',
    'pouvoir traverser les murs',
    'toujours arriver 1 heure en avance',
    'vivre sans chauffage en hiver',
    'avoir une batterie toujours bloquée à 10%',
  ];

  final optionsB = [
    'que ton meilleur ami découvre ton plus grand secret',
    'savoir ce que tous tes collègues pensent de toi',
    'être forcé de dire non à tout pendant 24h',
    'savoir exactement comment tu vas mourir',
    'que tous tes ex lisent tes conversations actuelles',
    'ne plus jamais manger de chocolat',
    'ne plus jamais manger de pâtes',
    'pouvoir stopper le temps pendant 10 secondes',
    'parler et comprendre tous les animaux',
    'te cogner le petit orteil chaque soir',
    'être bloqué sur une île déserte tout seul',
    'ne plus jamais voir la montagne de ta vie',
    'travailler pour un patron adorable mais au SMIC',
    'pouvoir marcher sur l’eau',
    'toujours arriver 15 minutes en retard',
    'vivre sans clim ni ventilateur en été',
    'avoir un écran de téléphone fissuré à vie',
  ];

  int added = 0;
  int attempts = 0;
  while (added < targetAdd && attempts < targetAdd * 25) {
    attempts++;
    final a = _pick(optionsA);
    final b = _pick(optionsB);
    final key = '$a|$b'.toLowerCase().trim();
    if (a != b && existingPairs.add(key)) {
      dilemmes.add({
        'id': 'tp_${dilemmes.length + 1}',
        'a': a,
        'b': b,
        'sips': 2 + _rng.nextInt(3),
        'tags': ['classique'],
      });
      added++;
    }
  }

  _writeJson(path, {'dilemmes': dilemmes});
  print('• Tu préfères     : +$added dilemmes uniques (Total : ${dilemmes.length})');
}

// =======================================================
// 3. QUITTE OU DOUBLE (GÉNÉRATEUR DE COMBINAISONS)
// =======================================================
void boostQuitteOuDouble({required int targetAdd}) {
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
    while (added < goal && attempts < goal * 25) {
      attempts++;
      final item = gens[_rng.nextInt(gens.length)]();
      if (seen.add(item.toLowerCase().trim())) {
        target.add(item);
        added++;
      }
    }
    return added;
  }

  final perLevel = (targetAdd / 3).ceil();
  final addedF = addFrom(facile, seenFacile, genFacile, perLevel);
  final addedM = addFrom(moyen, seenMoyen, genMoyen, perLevel);
  final addedD = addFrom(difficile, seenDifficile, genDifficile, perLevel);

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
  while (added < targetAdd && attempts < targetAdd * 25) {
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
  while (added < targetAdd && attempts < targetAdd * 25) {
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

// =======================================================
// 7. LA BOMBE (data/bombe.json)
// =======================================================
void boostBombe({required int targetAdd}) {
  const path = 'data/bombe.json';
  final data = _readJson(path, {'themes': []});
  final themes = (data['themes'] is List)
      ? (data['themes'] as List).map((e) => e.toString()).toList()
      : <String>[];
  final existing = themes.map((e) => e.toLowerCase().trim()).toSet();

  final baseThemes = [
    'Marques de voitures',
    'Trucs dans une salle de bain',
    'Pays d’Europe',
    'Choses qu’on fait en soirée',
    'Marques de fast-food',
    'Objets qu’on met dans sa poche',
    'Sports olympiques',
    'Films cultes français',
    'Trucs qu’on trouve dans un frigo',
    'Chanteurs / rappeurs francophones',
    'Villes de France',
    'Animaux dangereux',
    'Boissons de bar',
    'Trucs qu’on fait sous la douche',
    'Raisons d’arriver en retard',
    'Séries Netflix populaires',
    'Marques de vêtements',
    'Fruits et légumes',
    'Choses qui coûtent trop cher',
  ];

  int added = 0;
  for (final t in baseThemes) {
    if (added >= targetAdd) break;
    if (existing.add(t.toLowerCase().trim())) {
      themes.add(t);
      added++;
    }
  }

  final categories = [
    'prénoms',
    'villes',
    'pays',
    'animaux',
    'objets de la maison',
    'métiers',
    'marques',
    'aliments',
    'chansons ou artistes',
    'films ou séries',
  ];
  final letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');

  int attempts = 0;
  while (added < targetAdd && attempts < targetAdd * 25) {
    attempts++;
    final text = '${_pick(categories)} qui commencent par ${_pick(letters)}';
    if (existing.add(text.toLowerCase())) {
      themes.add(text);
      added++;
    }
  }

  _writeJson(path, {'themes': themes});
  print('• Bombe           : +$added thèmes (Total : ${themes.length})');
}

// =======================================================
// 8. LA ROULETTE (data/roulette.json) - DÉDOUBLONNAGE LABEL+DETAIL
// =======================================================
void boostRoulette({required int targetAdd}) {
  const path = 'data/roulette.json';
  final data = _readJson(path, {'slices': []});
  final slices = _readList(data, 'slices');
  final existing = slices
      .map((e) => '${e['label']}|${e['detail']}'.toLowerCase().trim())
      .toSet();

  final colors = [
    '#E11D48', '#7C3AED', '#0EA5E9', '#F59E0B',
    '#10B981', '#EC4899', '#DC2626', '#14B8A6',
    '#F43F5E', '#8B5CF6', '#0284C7', '#D97706',
    '#059669', '#DB2777', '#2563EB', '#9333EA',
  ];

  final List<Function> generators = [
    () {
      final n = 1 + _rng.nextInt(5);
      final cible = _pick(['à qui tu veux', 'à ton voisin de gauche', 'à ton voisin de droite', 'à la personne en face de toi']);
      return {
        'label': 'DONNE $n (${cible.split(' ').last.toUpperCase()})',
        'detail': 'Distribue $n gorgée(s) $cible !',
      };
    },
    () {
      final n = 1 + _rng.nextInt(4);
      final cond = _pick(['tout seul', 'avec ton voisin', 'sans poser le verre', 'les yeux fermés']);
      return {
        'label': 'BOIS $n',
        'detail': 'Santé ! Tu bois $n gorgée(s) $cond.',
      };
    },
    () {
      final action = _pick(['un accent belge', 'un accent québécois', 'un accent italien', 'une voix de robot', 'une voix de pirate']);
      final d = _pick(['1 tour', '2 tours', '30 secondes', '1 minute']);
      final p = 2 + _rng.nextInt(3);
      return {
        'label': 'DÉFI VOIX',
        'detail': 'Parle avec $action pendant $d (ou bois $p gorgées).',
      };
    },
    () {
      final jeu = _pick(['Pierre-Feuille-Ciseaux', 'bataille de pouces', 'duel de regard', 'pile ou face']);
      final p = 2 + _rng.nextInt(3);
      return {
        'label': 'DUEL ${jeu.split(' ').first.toUpperCase()}',
        'detail': 'Duel $jeu contre qui tu veux : le perdant boit $p gorgées !',
      };
    },
    () {
      final qui = _pick(['le plus jeune', 'le plus âgé', 'celui qui a le verre le plus plein', 'tout le monde sauf toi', 'tes deux voisins']);
      final n = 1 + _rng.nextInt(3);
      return {
        'label': 'CIBLE : ${qui.split(' ').last.toUpperCase()}',
        'detail': '$qui boit $n gorgée(s) !',
      };
    },
    () {
      final defi = _pick(['Fais 10 squats', 'Imite un animal', 'Chante un refrain', 'Fais un compliment à tout le monde', 'Reste immobile']);
      final p = 2 + _rng.nextInt(3);
      return {
        'label': 'DÉFI EXPRESS',
        'detail': '$defi (ou bois $p gorgées).',
      };
    },
  ];

  int added = 0;
  int attempts = 0;
  while (added < targetAdd && attempts < targetAdd * 25) {
    attempts++;
    final generated = generators[_rng.nextInt(generators.length)]();
    final label = generated['label'].toString().trim();
    final detail = generated['detail'].toString().trim();
    final key = '$label|$detail'.toLowerCase();
    if (existing.add(key)) {
      slices.add({
        'label': label,
        'detail': detail,
        'color': _pick(colors),
      });
      added++;
    }
  }

  _writeJson(path, {'slices': slices});
  print('• Roulette        : +$added cases (Total : ${slices.length})');
}

// =======================================================
// 9. LE TRIBUNAL (data/tribunal.json)
// =======================================================
void boostTribunal({required int targetAdd}) {
  const path = 'data/tribunal.json';
  final data = _readJson(path, {'accusations': []});
  final accusations = (data['accusations'] is List)
      ? (data['accusations'] as List).map((e) => e.toString()).toList()
      : <String>[];
  final existing = accusations.map((e) => e.toLowerCase().trim()).toSet();

  final baseAccusations = [
    'A déjà stalké son ex sur les réseaux à 3h du matin.',
    'Ment souvent quand il/elle dit « J’arrive dans 5 minutes ».',
    'A déjà fait semblant de recevoir un appel pour éviter quelqu’un.',
    'A déjà gardé une veste ou un truc emprunté sans jamais le rendre.',
    'A déjà envoyé un message à la mauvaise personne en parlant d’elle.',
    'Regarde encore son téléphone en douce aux toilettes.',
    'A déjà annulé une sortie au dernier moment pour rester sous la couette.',
    'A déjà mangé le reste de quelqu’un d’autre dans le frigo.',
    'Serait capable d’oublier son propre anniversaire.',
    'A déjà ri à une blague qu’il/elle n’a pas comprise.',
    'Tient le moins bien l’alcool de tout le groupe.',
    'Est le/la plus mauvais(e) perdant(e) de la soirée.',
  ];

  int added = 0;
  for (final a in baseAccusations) {
    if (added >= targetAdd) break;
    if (existing.add(a.toLowerCase().trim())) {
      accusations.add(a);
      added++;
    }
  }

  final templates = <String Function()>[
    () =>
        'A déjà ${_pick(['ghosté quelqu’un', 'menti sur son âge', 'oublié un prénom juste après l’avoir entendu', 'fait semblant de dormir'])} ${_pick(['en soirée', 'cette année', 'en vacances', 'ce mois-ci'])}.',
    () =>
        'Serait le/la plus capable de ${_pick(['perdre ses clés', 'louper son avion', 'envoyer un message gênant à son ex', 'finir dernier au karaoké', 's’endormir avant minuit'])}.',
    () =>
        'A déjà jugé en secret ${_pick(['la tenue de quelqu’un ici', 'la playlist du groupe', 'les goûts culinaires de ses amis', 'le choix de film d’un pote'])}.',
  ];

  int attempts = 0;
  while (added < targetAdd && attempts < targetAdd * 25) {
    attempts++;
    final text = templates[_rng.nextInt(templates.length)]();
    if (existing.add(text.toLowerCase())) {
      accusations.add(text);
      added++;
    }
  }

  _writeJson(path, {'accusations': accusations});
  print('• Tribunal        : +$added accusations (Total : ${accusations.length})');
}