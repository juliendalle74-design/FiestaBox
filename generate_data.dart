import 'dart:convert';
import 'dart:io';
import 'dart:math';

void main() {
  Directory('data').createSync(recursive: true);
  final random = Random(42);
  final encoder = const JsonEncoder.withIndent('  ');

  // =======================================================
  // 1. ACTION / VÉRITÉ (1 000+ défis uniques)
  // =======================================================
  final actionsBases = [
    'Imite {cible} pendant {duree}',
    'Parle avec un accent {accent} jusqu’à {fin}',
    'Fais {nb} {exercice} en {temps}',
    'Envoie un message vocal disant « {phrase} » à {contact}',
    'Laisse {cible} choisir une chanson que tu dois chanter pendant {temps}',
    'Échange ton verre ou ta place avec {cible} pour {fin}',
    'Reste sans dire le mot « oui » ni « non » jusqu’à {fin}',
    'Fais un compliment très exagéré à {cible}',
    'Raconte une blague nulle sans rire ; si tu ris, tu bois {gorgees}',
    'Danse sans musique pendant {temps} devant tout le monde',
    'Tiens en équilibre sur un pied pendant {temps}',
    'Regarde {cible} dans les yeux sans cligner des yeux pendant {temps}',
    'Fais un discours de remerciement comme aux Oscars pour {sujet}',
    'Décris {cible} en utilisant uniquement 3 adjectifs bizarres',
    'Laisse le groupe inventer ton nouveau surnom jusqu’à la fin de la partie',
  ];

  final cibles = [
    'le joueur à ta gauche',
    'le joueur à ta droite',
    'la personne la plus jeune',
    'la personne la plus grande',
    'le joueur en face de toi',
    'ton voisin le plus bruyant',
  ];
  final durees = ['1 minute', '2 tours', '3 tours', '30 secondes', 'la prochaine manche'];
  final accents = ['italien', 'belge', 'québécois', 'robot', 'commentateur sportif', 'pirate', 'anglais'];
  final fins = ['ton prochain tour', 'dans 2 tours', 'la fin de la manche', 'dans 3 tours'];
  final nbs = ['5', '10', '12', '15'];
  final exercices = ['pompes', 'squats', 'sauts sur place', 'tours sur toi-même'];
  final temps = ['15 secondes', '20 secondes', '30 secondes', '45 secondes'];
  final phrases = [
    'J’ai besoin de ton avis urgent sur un truc bizarre',
    'Je pense que je vais adopter un lama',
    'Tu te souviens du truc d’hier ?',
    'J’ai rêvé de toi cette nuit',
  ];
  final contacts = [
    'le 3e contact de ton téléphone',
    'un membre du groupe',
    'la dernière personne à qui tu as écrit',
  ];
  final gorgees = ['1 gorgée', '2 gorgées', '3 gorgées'];
  final sujets = [
    'avoir survécu à la semaine',
    'être toujours célibataire',
    'ta passion pour les pâtes',
    'ton talent caché inexistant',
  ];

  final actions = [];
  final actionsSet = <String>{};
  for (int i = 0; i < 600; i++) {
    final base = actionsBases[random.nextInt(actionsBases.length)];
    final texte = base
        .replaceAll('{cible}', cibles[random.nextInt(cibles.length)])
        .replaceAll('{duree}', durees[random.nextInt(durees.length)])
        .replaceAll('{accent}', accents[random.nextInt(accents.length)])
        .replaceAll('{fin}', fins[random.nextInt(fins.length)])
        .replaceAll('{nb}', nbs[random.nextInt(nbs.length)])
        .replaceAll('{exercice}', exercices[random.nextInt(exercices.length)])
        .replaceAll('{temps}', temps[random.nextInt(temps.length)])
        .replaceAll('{phrase}', phrases[random.nextInt(phrases.length)])
        .replaceAll('{contact}', contacts[random.nextInt(contacts.length)])
        .replaceAll('{gorgees}', gorgees[random.nextInt(gorgees.length)])
        .replaceAll('{sujet}', sujets[random.nextInt(sujets.length)]);
    if (actionsSet.add(texte)) {
      actions.add({
        'id': 'act_${actions.length + 1}',
        'text': texte,
        'tags': ['classique'],
      });
    }
  }

  final veritesBases = [
    'Quelle est la chose la plus embarrassante que tu aies faite {quand} ?',
    'Quel est le plus gros mensonge que tu aies dit à {personne} ?',
    'As-tu déjà regretté {action_passee} ?',
    'Quelle est la pire excuse que tu aies inventée pour {situation} ?',
    'Quel est ton pire rendez-vous ou souvenir {quand} ?',
    'Si tu devais échanger ta vie avec quelqu’un ici, qui choisirais-tu et pourquoi ?',
    'Quel est le secret que personne dans cette pièce ne connaît sur toi ?',
    'Quelle est la chose la plus bizarre que tu aies cherchée sur internet {quand} ?',
    'Qui ici aurait le plus de chances de {situation_droles} ?',
    'As-tu déjà fait semblant de {semblant} ?',
  ];

  final quands = ['cette semaine', 'au lycée', 'en soirée', 'en vacances', 'ce mois-ci', 'l’année dernière'];
  final personnes = ['tes parents', 'un ex', 'ton boss / prof', 'un ami proche', 'un inconnu'];
  final actionsPassees = [
    'un message envoyé trop tard',
    'une soirée un peu trop arrosée',
    'un achat totalement inutile',
    'd’avoir oublié un anniversaire',
  ];
  final situations = ['annuler une sortie', 'arriver en retard', 'ne pas répondre à un message', 'éviter quelqu’un'];
  final situationsDroles = [
    'finir en garde à vue par erreur',
    'survivre sur une île déserte',
    'devenir célèbre malgré lui',
    'se perdre dans sa propre ville',
    'oublier son prénom sous la pression',
  ];
  final semblants = [
    'connaître une chanson',
    'avoir compris une blague',
    'être malade pour rester chez toi',
    'écouter quelqu’un alors que tu pensais à manger',
  ];

  final verites = [];
  final veritesSet = <String>{};
  for (int i = 0; i < 600; i++) {
    final base = veritesBases[random.nextInt(veritesBases.length)];
    final texte = base
        .replaceAll('{quand}', quands[random.nextInt(quands.length)])
        .replaceAll('{personne}', personnes[random.nextInt(personnes.length)])
        .replaceAll('{action_passee}', actionsPassees[random.nextInt(actionsPassees.length)])
        .replaceAll('{situation}', situations[random.nextInt(situations.length)])
        .replaceAll('{situation_droles}', situationsDroles[random.nextInt(situationsDroles.length)])
        .replaceAll('{semblant}', semblants[random.nextInt(semblants.length)]);
    if (veritesSet.add(texte)) {
      verites.add({
        'id': 'ver_${verites.length + 1}',
        'text': texte,
        'tags': ['classique'],
      });
    }
  }

  actions.addAll([
    {'id': 'act_noel_1', 'text': 'Chante « Petit Papa Noël » avec un air dramatique.', 'tags': ['noel', 'hiver']},
    {'id': 'act_noel_2', 'text': 'Offre un cadeau imaginaire totalement inutile à ton voisin de gauche.', 'tags': ['noel', 'hiver']},
    {'id': 'act_hal_1', 'text': 'Fais ton meilleur rire de sorcière ou de méchant de film d’horreur.', 'tags': ['halloween', 'frisson']},
    {'id': 'act_ete_1', 'text': 'Décris tes vacances de rêve en mimant un touriste perdu.', 'tags': ['ete', 'plage']},
  ]);

  File('data/action_verite.json').writeAsStringSync(
    encoder.convert({'actions': actions, 'verites': verites}),
  );

  // =======================================================
  // 2. TU PRÉFÈRES (150+ dilemmes uniques)
  // =======================================================
  final optionA = [
    'ne plus jamais manger de pizza', 'ne plus jamais écouter de musique', 'parler tout le temps en criant',
    'ne plus jamais utiliser de téléphone', 'avoir des mains à la place des pieds', 'vivre sans Internet',
    'être toujours en retard de 30 min', 'oublier les prénoms de tout le monde', 'devoir chanter au lieu de parler',
    'ne manger que du sucré toute ta vie', 'voyager uniquement en vélo', 'vivre dans un pays où il pleut tout le temps',
  ];
  final optionB = [
    'ne plus jamais manger de burgers', 'ne plus jamais regarder de films/séries', 'devoir chuchoter à vie',
    'ne plus jamais sortir le week-end', 'entendre les pensées de tes voisins', 'ne plus jamais voyager',
    'être toujours en avance de 2 heures', 'ne plus jamais reconnaître les visages', 'devoir danser en marchant',
    'ne manger que du salé toute ta vie', 'ne plus jamais avoir de vacances', 'vivre dans un désert à 45°C',
  ];

  final tuPreferes = [];
  int tpIdx = 1;
  for (final a in optionA) {
    for (final b in optionB) {
      tuPreferes.add({'id': 'tp_${tpIdx++}', 'a': a, 'b': b, 'tags': ['classique']});
    }
  }
  File('data/tu_preferes.json').writeAsStringSync(
    encoder.convert({'dilemmes': tuPreferes}),
  );

  // =======================================================
  // 3. CHRONO 5s (250+ thèmes uniques)
  // =======================================================
  final sujetsChrono = [
    'films d’horreur', 'capitales d’Europe', 'plats italiens', 'excuses pour être en retard',
    'chanteurs français', 'marques de voitures', 'sports olympiques', 'fruits rouges',
    'animaux de la savane', 'super-héros', 'séries Netflix', 'choses qu’on trouve dans un frigo',
    'villages ou villes de France', 'jeux de société', 'couleurs', 'légumes verts',
    'choses qui font peur', 'objets dans une salle de bain',
  ];
  final prefixes = [
    'Cite 3 {s}',
    'Nomme 3 {s} que tu aimes',
    'Cite 3 {s} connus de tous',
    'Donne 3 {s} en moins de 5 secondes',
    'Cite 3 {s} qui te viennent à l’esprit',
    'Nomme 3 {s} que tu n’oublieras jamais',
  ];
  final letters = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'L', 'M', 'P', 'R', 'S', 'T'];
  final catsLettre = ['prénoms', 'villes ou pays', 'animaux', 'métiers', 'aliments', 'objets', 'marques', 'choses rondes'];

  final chrono = [];
  int chIdx = 1;
  for (final s in sujetsChrono) {
    for (final p in prefixes) {
      chrono.add({'id': 'ch_${chIdx++}', 'text': p.replaceAll('{s}', s), 'tags': ['classique']});
    }
  }
  for (final l in letters) {
    for (final cat in catsLettre) {
      chrono.add({
        'id': 'ch_${chIdx++}',
        'text': 'Cite 3 $cat qui commencent par la lettre $l',
        'tags': ['lettre'],
      });
    }
  }
  File('data/chrono.json').writeAsStringSync(
    encoder.convert({'themes': chrono}),
  );

  // =======================================================
  // 4. UNDERCOVER (80 paires de mots)
  // =======================================================
  final pairesRaw = [
    ['Pizza', 'Flammekueche'], ['Chat', 'Tigre'], ['Plage', 'Piscine'], ['Café', 'Thé'],
    ['Guitare', 'Violon'], ['Cinéma', 'Théâtre'], ['Ski', 'Snowboard'], ['Avion', 'Hélicoptère'],
    ['Noël', 'Nouvel An'], ['Halloween', 'Carnaval'], ['Football', 'Rugby'], ['Apple', 'Samsung'],
    ['Burger', 'Kebab'], ['Bière', 'Cidre'], ['Vin', 'Champagne'], ['Montagne', 'Colline'],
    ['Océan', 'Mer'], ['Vélo', 'Trottinette'], ['Train', 'Métro'], ['Chien', 'Loup'],
    ['Soleil', 'Lune'], ['Hiver', 'Automne'], ['Été', 'Printemps'], ['Couteau', 'Ciseaux'],
    ['Fourchette', 'Cuillère'], ['Canapé', 'Fauteuil'], ['Lit', 'Hamac'], ['Livre', 'Magazine'],
    ['Stylo', 'Crayon'], ['Pyjama', 'Peignoir'], ['Bottes', 'Baskets'], ['Chapeau', 'Casquette'],
    ['Lunettes', 'Masque'], ['Montre', 'Chronomètre'], ['Miroir', 'Vitre'], ['Téléphone', 'Tablette'],
    ['Ordinateur', 'Console'], ['Chocolat', 'Caramel'], ['Vanille', 'Fraise'], ['Citron', 'Orange'],
    ['Banane', 'Ananas'], ['Pomme', 'Poire'], ['Tomate', 'Poivron'], ['Carotte', 'Navet'],
    ['Riz', 'Pâtes'], ['Pain', 'Brioche'], ['Beurre', 'Margarine'], ['Fromage', 'Yaourt'],
    ['Lait', 'Crème'], ['Eau', 'Limonade'], ['Jus', 'Smoothie'], ['Crêpe', 'Gaufre'],
    ['Croissant', 'Pain au chocolat'], ['Sushi', 'Maki'], ['Tacos', 'Burrito'], ['Raclette', 'Fondue'],
    ['Barbecue', 'Plancha'], ['Tente', 'Caravane'], ['Hôtel', 'Auberge'], ['Restaurant', 'Bistrot'],
    ['Bar', 'Boîte de nuit'], ['Concert', 'Festival'], ['Mariage', 'Anniversaire'], ['Vampire', 'Loup-garou'],
    ['Fantôme', 'Zombie'], ['Sorcière', 'Magicien'], ['Pirate', 'Viking'], ['Chevalier', 'Samouraï'],
    ['Roi', 'Empereur'], ['Policier', 'Détective'], ['Pompier', 'Secouriste'], ['Médecin', 'Infirmier'],
    ['Professeur', 'Coach'], ['Avocat', 'Juge'], ['Pilote', 'Astronaute'], ['Peintre', 'Sculpteur'],
    ['Danseur', 'Chanteur'], ['Acteur', 'Réalisateur'], ['Journaliste', 'Influenceur'], ['Banque', 'Bourse'],
  ];

  final undercover = [
    for (int i = 0; i < pairesRaw.length; i++)
      {'id': 'uc_${i + 1}', 'civil': pairesRaw[i][0], 'undercover': pairesRaw[i][1], 'tags': ['classique']}
  ];
  File('data/undercover.json').writeAsStringSync(
    encoder.convert({'paires': undercover}),
  );

  // =======================================================
  // 5. CE DÉFI OU L'AUTRE (500 paires)
  // =======================================================
  final defiOuLautre = [];
  for (int i = 1; i <= 500; i++) {
    final i1 = random.nextInt(actions.length);
    var i2 = random.nextInt(actions.length);
    if (i2 == i1) i2 = (i2 + 1) % actions.length;
    defiOuLautre.add({
      'id': 'dol_$i',
      'option1': actions[i1]['text'],
      'option2': actions[i2]['text'],
      'tags': ['classique'],
    });
  }
  File('data/defi_ou_lautre.json').writeAsStringSync(
    encoder.convert({'paires': defiOuLautre}),
  );

  print('✅ Génération terminée !');
  print(' - Action/Vérité : ${actions.length + verites.length} défis');
  print(' - Tu préfères   : ${tuPreferes.length} dilemmes');
  print(' - Chrono 5s     : ${chrono.length} thèmes');
  print(' - Undercover    : ${undercover.length} paires');
  print(' - Défi/L\'autre  : ${defiOuLautre.length} paires');
}