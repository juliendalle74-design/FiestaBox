import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final songs = <Map<String, dynamic>>[
    // --- FACILE ---
    {
      'artist': 'Jean-Jacques Goldman',
      'title': 'Quand la musique est bonne',
      'start': 'Quand la musique est bonne, quand la musique sonne, quand elle ne triche pas...',
      'missing': 'Quand la musique est bonne, quand elle guide mes pas.',
      'difficulty': 'Facile',
      'sips': 2,
      'stopSeconds': 10,
    },
    {
      'artist': 'Indochine',
      'title': 'L’Aventurier',
      'start': 'Et soudain surgit face au vent...',
      'missing': 'Le vrai héros de tous les temps.',
      'difficulty': 'Facile',
      'sips': 2,
      'stopSeconds': 10,
    },
    {
      'artist': 'Stromae',
      'title': 'Papaoutai',
      'start': 'Dites-moi d’où il vient, enfin je saurai...',
      'missing': 'Où je vais.',
      'difficulty': 'Facile',
      'sips': 2,
      'stopSeconds': 10,
    },
    {
      'artist': 'Orelsan',
      'title': 'Basique',
      'start': 'Simple, basique, vous n’avez pas les bases...',
      'missing': 'Vous n’avez pas les bases.',
      'difficulty': 'Facile',
      'sips': 2,
      'stopSeconds': 10,
    },
    {
      'artist': 'Aya Nakamura',
      'title': 'Djadja',
      'start': 'Oh Djadja, y a pas moyen Djadja...',
      'missing': 'J’suis pas ta catin Djadja, genre en catchana baby tu dead ça.',
      'difficulty': 'Facile',
      'sips': 2,
      'stopSeconds': 10,
    },
    {
      'artist': 'Magic System',
      'title': '1er Gaou',
      'start': 'On dit premier gaou n’est pas gaou oh...',
      'missing': 'C’est deuxième gaou qui est niata oh.',
      'difficulty': 'Facile',
      'sips': 2,
      'stopSeconds': 10,
    },
    {
      'artist': 'Anaïs Delva',
      'title': 'Libérée, Délivrée',
      'start': 'Libérée, délivrée, je ne mentirai plus jamais...',
      'missing': 'Libérée, délivrée, c’est décidé, je m’en vais.',
      'difficulty': 'Facile',
      'sips': 2,
      'stopSeconds': 10,
    },
    {
      'artist': 'Émile et Images',
      'title': 'Les Démons de minuit',
      'start': 'Ils m’entraînent au bout de la nuit...',
      'missing': 'Les démons de minuit.',
      'difficulty': 'Facile',
      'sips': 2,
      'stopSeconds': 10,
    },
    {
      'artist': 'Gilbert Montagné',
      'title': 'Les Sunlights des tropiques',
      'start': 'Sous les sunlights des tropiques, la vie devient...',
      'missing': 'Magnifique, on oublie tous ses soucis.',
      'difficulty': 'Facile',
      'sips': 2,
      'stopSeconds': 10,
    },

    // --- MOYEN ---
    {
      'artist': 'Claude François',
      'title': 'Alexandrie Alexandra',
      'start': 'Alexandrie, Alexandra, Alexandrie où l’amour a...',
      'missing': 'Déjà la couleur du feu.',
      'difficulty': 'Moyen',
      'sips': 3,
      'stopSeconds': 10,
    },
    {
      'artist': 'Téléphone',
      'title': 'Un autre monde',
      'start': 'Je rêvais d’un autre monde, où la Terre serait ronde...',
      'missing': 'Où la lune serait blonde et la vie serait féconde.',
      'difficulty': 'Moyen',
      'sips': 3,
      'stopSeconds': 10,
    },
    {
      'artist': 'Johnny Hallyday',
      'title': 'Allumer le feu',
      'start': 'Tourner le temps à l’orage, revenir à l’état sauvage...',
      'missing': 'Forcer les portes, les barrages.',
      'difficulty': 'Moyen',
      'sips': 3,
      'stopSeconds': 10,
    },
    {
      'artist': 'Louise Attaque',
      'title': 'J’t’emmène au vent',
      'start': 'Allez viens j’t’emmène au vent, je t’emmène au-dessus des gens...',
      'missing': 'Et je voudrais que tu te rappelles notre amour est éternel.',
      'difficulty': 'Moyen',
      'sips': 3,
      'stopSeconds': 10,
    },
    {
      'artist': 'Céline Dion',
      'title': 'Pour que tu m’aimes encore',
      'start': 'J’ai compris tous les mots, j’ai bien compris merci...',
      'missing': 'Raisonnable et nouveau, c’est ainsi par ici.',
      'difficulty': 'Moyen',
      'sips': 3,
      'stopSeconds': 10,
    },
    {
      'artist': 'Gims',
      'title': 'Bella',
      'start': 'Elle répondait au nom de Bella, les gens du coin ne voulaient que la...',
      'missing': 'Chercher, elle faisait tourner la tête de tous les mecs.',
      'difficulty': 'Moyen',
      'sips': 3,
      'stopSeconds': 10,
    },
    {
      'artist': 'Jean-Jacques Goldman',
      'title': 'Envole-moi',
      'start': 'J’me suis toujours senti seul, perdu dans cette foule...',
      'missing': 'Envole-moi, envole-moi, loin de cette fatalité qui colle à ma peau.',
      'difficulty': 'Moyen',
      'sips': 3,
      'stopSeconds': 10,
    },
    {
      'artist': 'Kyo',
      'title': 'Dernière danse',
      'start': 'J’ai longtemps parcouru son corps, effleuré cent fois son visage...',
      'missing': 'J’ai trouvé de l’or et même quelques étoiles.',
      'difficulty': 'Moyen',
      'sips': 3,
      'stopSeconds': 10,
    },
    {
      'artist': 'Mylène Farmer',
      'title': 'Désenchantée',
      'start': 'Tout est chaos, à côté, tous mes idéaux...',
      'missing': 'Des mots abîmés.',
      'difficulty': 'Moyen',
      'sips': 3,
      'stopSeconds': 10,
    },
    {
      'artist': 'Tryo',
      'title': 'L’hymne de nos campagnes',
      'start': 'Si tu es né dans une cité HLM, je te dédicace ce poème...',
      'missing': 'En espérant qu’au fond de tes yeux ternes.',
      'difficulty': 'Moyen',
      'sips': 3,
      'stopSeconds': 10,
    },

    // --- DIFFICILE ---
    {
      'artist': 'Manau',
      'title': 'La Tribu de Dana',
      'start': 'Le vent souffle sur les plaines de la Bretagne armoricaine...',
      'missing': 'Je jette un dernier regard sur ma femme, mon fils et mon domaine.',
      'difficulty': 'Difficile',
      'sips': 4,
      'stopSeconds': 10,
    },
    {
      'artist': 'Partenaire Particulier',
      'title': 'Partenaire Particulier',
      'start': 'Partenaire particulier, cherche partenaire particulière...',
      'missing': 'Débloquée, pas trop timide et une bonne dose de savoir-vivre.',
      'difficulty': 'Difficile',
      'sips': 4,
      'stopSeconds': 10,
    },
    {
      'artist': 'Michel Sardou',
      'title': 'Les Lacs du Connemara',
      'start': 'Terre brûlée au vent, des landes de pierres, autour des lacs...',
      'missing': 'C’est pour les vivants un peu d’enfer, le Connemara.',
      'difficulty': 'Difficile',
      'sips': 4,
      'stopSeconds': 10,
    },
    {
      'artist': 'Noir Désir',
      'title': 'Le vent nous portera',
      'start': 'Je n’ai pas peur de la route, faut voir, faut qu’on y goûte...',
      'missing': 'Des méandres au creux des reins.',
      'difficulty': 'Difficile',
      'sips': 4,
      'stopSeconds': 10,
    },
    {
      'artist': 'Serge Gainsbourg',
      'title': 'La Javanaise',
      'start': 'J’avoue j’en ai bavé pas vous mon amour, avant d’avoir eu vent de vous...',
      'missing': 'Ne vous déplaise, en dansant la javanaise.',
      'difficulty': 'Difficile',
      'sips': 4,
      'stopSeconds': 10,
    },
    {
      'artist': 'Daniel Balavoine',
      'title': 'L’Aziza',
      'start': 'Ta couleur et tes mots, tout me va, que tu vives ici ou là-bas...',
      'missing': 'Danse avec moi si tu veux, je te jure que c’est vrai.',
      'difficulty': 'Difficile',
      'sips': 4,
      'stopSeconds': 10,
    },
  ];

  final client = HttpClient();
  final output = <Map<String, dynamic>>[];

  for (final song in songs) {
    final query = '${song['artist']} ${song['title']}';
    final uri = Uri.parse(
      'https://api.deezer.com/search?q=${Uri.encodeComponent(query)}&limit=1',
    );

    var previewUrl = '';
    try {
      final request = await client.getUrl(uri);
      final response = await request.close().timeout(const Duration(seconds: 10));
      final body = await response.transform(utf8.decoder).join();
      final data = jsonDecode(body) as Map<String, dynamic>;
      final results = (data['data'] as List<dynamic>?) ?? [];

      if (results.isNotEmpty) {
        final first = results.first as Map<String, dynamic>;
        previewUrl = (first['preview'] as String?) ?? '';
      }
      print(previewUrl.isNotEmpty
          ? 'OK  : $query'
          : 'VIDE: $query (aucun extrait trouvé)');
    } catch (e) {
      print('ERR : $query -> $e');
    }

    output.add({
      ...song,
      'previewUrl': previewUrl,
    });

    await Future.delayed(const Duration(milliseconds: 250));
  }

  client.close();

  final file = File('assets/data/noblp.json');
  await file.parent.create(recursive: true);
  await file.writeAsString(
    const JsonEncoder.withIndent('  ').convert(output),
    encoding: utf8,
  );

  print('\nTerminé : ${output.length} chansons enregistrées dans assets/data/noblp.json');
}