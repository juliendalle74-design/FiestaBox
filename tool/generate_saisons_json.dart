import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Mapping entre la clé JSON de saisons.json et la fenêtre (mois/jour) de fin
/// alignée sur `SeasonManager.daysRemaining` dans `season_theme.dart`.
class _SeasonWindow {
  final String key;
  final int startMonth;
  final int startDay;
  final int endMonth;
  final int endDay;
  final bool wrapsYear;

  const _SeasonWindow({
    required this.key,
    required this.startMonth,
    required this.startDay,
    required this.endMonth,
    required this.endDay,
    this.wrapsYear = false,
  });
}

const List<_SeasonWindow> _windows = [
  _SeasonWindow(key: 'noel', startMonth: 12, startDay: 1, endMonth: 12, endDay: 28),
  _SeasonWindow(key: 'nouvel_an', startMonth: 12, startDay: 29, endMonth: 1, endDay: 5, wrapsYear: true),
  _SeasonWindow(key: 'aurore_hivernale', startMonth: 12, startDay: 1, endMonth: 12, endDay: 31),
  _SeasonWindow(key: 'sports_d_hiver', startMonth: 1, startDay: 1, endMonth: 1, endDay: 31),
  _SeasonWindow(key: 'nouvel_an_chinois', startMonth: 1, startDay: 20, endMonth: 2, endDay: 5),
  _SeasonWindow(key: 'saint_valentin', startMonth: 2, startDay: 6, endMonth: 2, endDay: 16),
  _SeasonWindow(key: 'carnaval', startMonth: 2, startDay: 17, endMonth: 2, endDay: 28),
  _SeasonWindow(key: 'saint_patrick', startMonth: 3, startDay: 14, endMonth: 3, endDay: 20),
  _SeasonWindow(key: 'printemps', startMonth: 3, startDay: 1, endMonth: 4, endDay: 30),
  _SeasonWindow(key: 'paques', startMonth: 4, startDay: 1, endMonth: 4, endDay: 20),
  _SeasonWindow(key: '1er_mai', startMonth: 5, startDay: 1, endMonth: 5, endDay: 5),
  _SeasonWindow(key: 'fete_des_meres', startMonth: 5, startDay: 20, endMonth: 5, endDay: 31),
  _SeasonWindow(key: 'fete_des_peres', startMonth: 6, startDay: 14, endMonth: 6, endDay: 18),
  _SeasonWindow(key: 'fete_de_la_musique', startMonth: 6, startDay: 19, endMonth: 6, endDay: 23),
  _SeasonWindow(key: 'ete', startMonth: 6, startDay: 1, endMonth: 8, endDay: 31),
  _SeasonWindow(key: 'automne', startMonth: 9, startDay: 1, endMonth: 11, endDay: 30),
  _SeasonWindow(key: 'halloween', startMonth: 10, startDay: 20, endMonth: 11, endDay: 2),
  _SeasonWindow(key: 'thanksgiving', startMonth: 11, startDay: 20, endMonth: 11, endDay: 28),
];

const List<String> _twists = [
  'en 5 secondes chrono',
  'avec une voix de dessin animé',
  'en gardant un verre à la main',
  'sans cligner des yeux',
  'en parlant en verlan',
  'debout sur un pied',
  'en chuchotant',
  'avec un accent dramatique',
  'en mode commentateur sportif',
  'en mimant tout',
  'avec un sourire figé',
  'en regardant le plafond',
  'sans dire « euh »',
  'en 1 phrase maximum',
  'avec le bras levé',
  'en rythme',
  'en mode présentateur TV',
  'en finissant par « Santé ! »',
  'en ralentissant',
  'avec une pose héroïque',
];

const Map<String, dynamic> _seedData = {
  "noel": [
    {"id": "n_1", "type": "DÉFI", "text": "Fais ton meilleur « Ho Ho Ho ! » de Père Noël avec la plus grosse voix possible.", "sips": 2},
    {"id": "n_2", "type": "QUIZ", "text": "Cite 3 films de Noël en moins de 5 secondes !", "sips": 3},
    {"id": "n_3", "type": "VOTE", "text": "Qui est le plus susceptible de ne pas aimer ses cadeaux cette année ?", "sips": 2},
    {"id": "n_4", "type": "RÈGLE", "text": "Pendant 2 tours, termine chacune de tes phrases par « sous le sapin ».", "sips": 2},
    {"id": "n_5", "type": "DÉFI", "text": "Chante le refrain de « Petit Papa Noël » comme si tu étais un chanteur d'opéra.", "sips": 3},
    {"id": "n_6", "type": "VOTE", "text": "Qui serait le pire Père Noël (en retard et bourré) ?", "sips": 2},
    {"id": "n_7", "type": "QUIZ", "text": "Cite 3 rennes du Père Noël en 5 secondes.", "sips": 3},
    {"id": "n_8", "type": "DÉFI", "text": "Offre un cadeau imaginaire totalement inutile à la personne à ta gauche.", "sips": 2},
  ],
  "nouvel_an": [
    {"id": "ny_1", "type": "VOTE", "text": "Qui ne tiendra même pas 1 semaine sur ses bonnes résolutions ?", "sips": 3},
    {"id": "ny_2", "type": "DÉFI", "text": "Fais un discours de Nouvel An ultra dramatique de 15 secondes.", "sips": 2},
    {"id": "ny_3", "type": "QUIZ", "text": "Cite 3 pays où on fête le Nouvel An avant la France.", "sips": 3},
    {"id": "ny_4", "type": "RÈGLE", "text": "Tout le monde trinque à la meilleure soirée de l'année !", "sips": 2},
    {"id": "ny_5", "type": "VOTE", "text": "Qui risque de s'endormir avant minuit ?", "sips": 2},
  ],
  "aurore_hivernale": [
    {"id": "ah_1", "type": "QUIZ", "text": "Cite 3 pays où on peut voir des aurores boréales.", "sips": 2},
    {"id": "ah_2", "type": "VOTE", "text": "Qui est le plus frileux autour de cette table ?", "sips": 2},
    {"id": "ah_3", "type": "DÉFI", "text": "Fais semblant d'être gelé sur place sans bouger pendant 15 secondes.", "sips": 2},
    {"id": "ah_4", "type": "RÈGLE", "text": "Pendant 2 tours, tu dois chuchoter pour garder une ambiance mystique.", "sips": 2},
  ],
  "sports_d_hiver": [
    {"id": "sh_1", "type": "QUIZ", "text": "Cite 3 sports d'hiver en moins de 5 secondes.", "sips": 2},
    {"id": "sh_2", "type": "VOTE", "text": "Qui finirait le plus vite dans le filet sur une piste noire ?", "sips": 2},
    {"id": "sh_3", "type": "DÉFI", "text": "Mime un skieur qui fait une énorme chute au ralenti.", "sips": 2},
    {"id": "sh_4", "type": "RÈGLE", "text": "Tout le monde trinque façon après-ski !", "sips": 2},
  ],
  "nouvel_an_chinois": [
    {"id": "nac_1", "type": "QUIZ", "text": "Cite 3 animaux du zodiaque chinois en 5 secondes.", "sips": 3},
    {"id": "nac_2", "type": "DÉFI", "text": "Imite un dragon qui crache du feu pendant 10 secondes.", "sips": 2},
    {"id": "nac_3", "type": "VOTE", "text": "Qui a le plus de chance cette année autour de la table ?", "sips": 2},
    {"id": "nac_4", "type": "DÉFI", "text": "Mime le fait de manger des nouilles avec des baguettes très glissantes.", "sips": 2},
  ],
  "saint_valentin": [
    {"id": "sv_1", "type": "VOTE", "text": "Qui est le plus romantique du groupe ?", "sips": 2},
    {"id": "sv_2", "type": "DÉFI", "text": "Fais une déclaration d'amour exagérée à un objet de la pièce.", "sips": 2},
    {"id": "sv_3", "type": "QUIZ", "text": "Cite 3 comédies romantiques en 5 secondes.", "sips": 3},
    {"id": "sv_4", "type": "RÈGLE", "text": "Pendant 2 tours, appelle tout le monde « mon cœur » ou « bébé ».", "sips": 2},
  ],
  "carnaval": [
    {"id": "ca_1", "type": "DÉFI", "text": "Fais un défilé de mode ridicule en marchant autour de la table.", "sips": 2},
    {"id": "ca_2", "type": "VOTE", "text": "Qui a toujours le meilleur déguisement en soirée ?", "sips": 2},
    {"id": "ca_3", "type": "QUIZ", "text": "Cite 3 villes célèbres pour leur carnaval.", "sips": 3},
    {"id": "ca_4", "type": "DÉFI", "text": "Garde la grimace la plus folle possible pendant 10 secondes.", "sips": 2},
  ],
  "saint_patrick": [
    {"id": "sp_1", "type": "QUIZ", "text": "Cite 3 marques de bière en moins de 5 secondes.", "sips": 2},
    {"id": "sp_2", "type": "VOTE", "text": "Qui finit toujours le dernier au pub ?", "sips": 2},
    {"id": "sp_3", "type": "DÉFI", "text": "Fais une mini-danse irlandaise sur place pendant 10 secondes.", "sips": 2},
    {"id": "sp_4", "type": "RÈGLE", "text": "Tout le monde lève son verre et crie « Sláinte ! ».", "sips": 2},
  ],
  "printemps": [
    {"id": "pr_1", "type": "QUIZ", "text": "Cite 3 fleurs en moins de 5 secondes.", "sips": 2},
    {"id": "pr_2", "type": "VOTE", "text": "Qui est le plus allergique au pollen ici ?", "sips": 2},
    {"id": "pr_3", "type": "DÉFI", "text": "Imite une abeille qui butine autour de la table pendant 10 secondes.", "sips": 2},
    {"id": "pr_4", "type": "RÈGLE", "text": "Bois 2 gorgées si tu portes du vert ou une couleur pastel.", "sips": 2},
  ],
  "paques": [
    {"id": "pa_1", "type": "QUIZ", "text": "Cite 3 marques de chocolat en moins de 5 secondes.", "sips": 2},
    {"id": "pa_2", "type": "VOTE", "text": "Qui mangerait tous les chocolats avant que la chasse commence ?", "sips": 2},
    {"id": "pa_3", "type": "DÉFI", "text": "Fais 5 sauts de lapin sur place.", "sips": 2},
    {"id": "pa_4", "type": "RÈGLE", "text": "Distribue 2 gorgées au plus gourmand de la table.", "sips": 2},
  ],
  "1er_mai": [
    {"id": "m1_1", "type": "VOTE", "text": "Qui a le plus besoin d'un jour férié là tout de suite ?", "sips": 2},
    {"id": "m1_2", "type": "QUIZ", "text": "Cite 3 métiers que tu ne voudrais jamais faire.", "sips": 2},
    {"id": "m1_3", "type": "DÉFI", "text": "Souhaite bonne chance à chaque joueur d'une façon théâtrale.", "sips": 2},
    {"id": "m1_4", "type": "RÈGLE", "text": "Tout le monde trinque à la chance et aux jours fériés !", "sips": 2},
  ],
  "fete_des_meres": [
    {"id": "fm_1", "type": "VOTE", "text": "Qui est la vraie « maman » du groupe qui s'occupe de tout le monde ?", "sips": 2},
    {"id": "fm_2", "type": "DÉFI", "text": "Envoie un « Je t'aime maman » (ou fais un compliment sincère au groupe).", "sips": 2},
    {"id": "fm_3", "type": "QUIZ", "text": "Cite 3 idées de cadeaux clichés pour la Fête des Mères.", "sips": 2},
    {"id": "fm_4", "type": "DÉFI", "text": "Donne le prénom de la mère du joueur à ta droite.", "sips": 3},
  ],
  "fete_des_peres": [
    {"id": "fp_1", "type": "VOTE", "text": "Qui fait les pires blagues de papa du groupe ?", "sips": 2},
    {"id": "fp_2", "type": "DÉFI", "text": "Raconte une blague nulle. Si personne ne rit, tu bois !", "sips": 2},
    {"id": "fp_3", "type": "QUIZ", "text": "Cite 3 outils de bricolage en moins de 5 secondes.", "sips": 2},
    {"id": "fp_4", "type": "DÉFI", "text": "Mime un papa qui gère un barbecue en train de cramer.", "sips": 2},
  ],
  "fete_de_la_musique": [
    {"id": "fmu_1", "type": "DÉFI", "text": "Chante le refrain de ta chanson honteuse préférée pendant 10 secondes.", "sips": 3},
    {"id": "fmu_2", "type": "QUIZ", "text": "Cite 3 rappeurs ou chanteurs français en 5 secondes.", "sips": 2},
    {"id": "fmu_3", "type": "VOTE", "text": "Qui chante le plus faux autour de cette table ?", "sips": 2},
    {"id": "fmu_4", "type": "DÉFI", "text": "Fais un solo de air-guitare épique pendant 10 secondes.", "sips": 2},
  ],
  "ete": [
    {"id": "e_1", "type": "QUIZ", "text": "Cite 3 parfums de glace en moins de 5 secondes !", "sips": 2},
    {"id": "e_2", "type": "VOTE", "text": "Qui attrape le plus vite un coup de soleil en été ?", "sips": 2},
    {"id": "e_3", "type": "DÉFI", "text": "Mime le fait de te faire attaquer par une guêpe pendant 10 secondes.", "sips": 2},
    {"id": "e_4", "type": "RÈGLE", "text": "Tout le monde trinque à la santé des prochaines vacances !", "sips": 2},
    {"id": "e_5", "type": "QUIZ", "text": "Cite 3 destinations de vacances au soleil en 5 secondes.", "sips": 2},
  ],
  "automne": [
    {"id": "au_1", "type": "QUIZ", "text": "Cite 3 boissons chaudes en moins de 5 secondes.", "sips": 2},
    {"id": "au_2", "type": "VOTE", "text": "Qui passe le plus de temps sous un plaid devant Netflix ?", "sips": 2},
    {"id": "au_3", "type": "DÉFI", "text": "Cite 3 légumes d'automne en 5 secondes.", "sips": 2},
    {"id": "au_4", "type": "RÈGLE", "text": "Distribue 2 gorgées à la personne la plus casanière ici.", "sips": 2},
  ],
  "halloween": [
    {"id": "h_1", "type": "DÉFI", "text": "Imite un zombie pendant 15 secondes sans rire.", "sips": 2},
    {"id": "h_2", "type": "QUIZ", "text": "Cite 3 films d'horreur cultes en moins de 5 secondes !", "sips": 3},
    {"id": "h_3", "type": "VOTE", "text": "Qui survivrait le moins longtemps dans un film d'horreur ?", "sips": 3},
    {"id": "h_4", "type": "RÈGLE", "text": "Pendant 2 tours, tu dois faire un rire maléfique avant de parler.", "sips": 2},
    {"id": "h_5", "type": "DÉFI", "text": "Raconte une anecdote effrayante ou invente une histoire de fantôme en 20 secondes.", "sips": 2},
  ],
  "thanksgiving": [
    {"id": "th_1", "type": "DÉFI", "text": "Fais un compliment sincère à la personne à ta gauche.", "sips": 2},
    {"id": "th_2", "type": "VOTE", "text": "Qui mange le plus vite autour de cette table ?", "sips": 2},
    {"id": "th_3", "type": "QUIZ", "text": "Cite 3 plats que tu pourrais manger à l'infini.", "sips": 2},
    {"id": "th_4", "type": "RÈGLE", "text": "Dis une chose pour laquelle tu es reconnaissant aujourd'hui, puis trinquez !", "sips": 2},
  ],
  "default": [
    {"id": "d_1", "type": "DÉFI", "text": "Fais un toast mémorable pour toute la table !", "sips": 2},
    {"id": "d_2", "type": "VOTE", "text": "Qui est le plus gros fêtard autour de cette table ?", "sips": 2},
    {"id": "d_3", "type": "QUIZ", "text": "Cite 3 cocktails célèbres en moins de 5 secondes !", "sips": 3},
  ],
};

int _spanDaysForWindow(_SeasonWindow w, int year) {
  final start = DateTime(year, w.startMonth, w.startDay);
  final endYear = w.wrapsYear ? year + 1 : year;
  final end = DateTime(endYear, w.endMonth, w.endDay);
  return max(0, end.difference(start).inDays);
}

List<Map<String, dynamic>> _buildDayChallenges({
  required String seasonKey,
  required int daysLeft,
  required List<Map<String, dynamic>> baseCards,
  required int year,
}) {
  const targetCount = 20;
  final rng = Random(seasonKey.hashCode ^ (daysLeft * 7919) ^ year);
  final result = <Map<String, dynamic>>[];
  final seenTexts = <String>{};

  // 1. Base existante (sans doublon de texte)
  for (var i = 0; i < baseCards.length && result.length < targetCount; i++) {
    final c = Map<String, dynamic>.from(baseCards[i]);
    final text = (c['text'] ?? '').toString().trim();
    if (text.isEmpty || seenTexts.contains(text)) continue;
    seenTexts.add(text);
    c['id'] = '${seasonKey}_j${daysLeft}_${c['id'] ?? i}';
    result.add(c);
  }

  // 2. Compléter jusqu'à 20 avec des variantes J-X uniques
  var attempt = 0;
  while (result.length < targetCount) {
    final src = baseCards[rng.nextInt(baseCards.length)];
    final type = (src['type'] ?? 'DÉFI').toString();
    final baseText = (src['text'] ?? '').toString().trim().replaceAll(RegExp(r'[.!?]+$'), '');
    final twist = _twists[(attempt + daysLeft) % _twists.length];
    final sips = (src['sips'] is int) ? src['sips'] as int : (2 + (attempt % 2));

    final candidate = daysLeft == 0
        ? 'Jour J : $baseText ($twist).'
        : 'J-$daysLeft : $baseText ($twist).';

    attempt++;
    if (seenTexts.contains(candidate)) continue;
    seenTexts.add(candidate);

    result.add({
      'id': '${seasonKey}_j${daysLeft}_${result.length + 1}',
      'type': type,
      'text': candidate,
      'sips': sips,
    });
  }

  return result;
}

void main(List<String> args) {
  final outputPath = args.isNotEmpty ? args.first : 'data/saisons.json';
  final year = DateTime.now().year;

  final byKey = <String, List<Map<String, dynamic>>>{
    for (final entry in _seedData.entries)
      entry.key: (entry.value as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
  };

  final output = <String, dynamic>{};

  for (final window in _windows) {
    final base = byKey[window.key] ?? byKey['default']!;
    final span = _spanDaysForWindow(window, year);
    final byDay = <String, List<Map<String, dynamic>>>{};

    for (var d = 0; d <= span; d++) {
      byDay['$d'] = _buildDayChallenges(
        seasonKey: window.key,
        daysLeft: d,
        baseCards: base,
        year: year,
      );
    }

    output[window.key] = {
      'pool': base,
      'by_day': byDay,
    };
  }

  output['default'] = {
    'pool': byKey['default']!,
    'by_day': {
      '0': _buildDayChallenges(
        seasonKey: 'default',
        daysLeft: 0,
        baseCards: byKey['default']!,
        year: year,
      ),
    },
  };

  final file = File(outputPath);
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(output));
  stdout.writeln('Généré $outputPath (${output.length - 1} saisons, 20 défis/jour).');
}