import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../fiesta_mix/fiesta_mix_manager.dart';
import '../player_avatar.dart';
import '../season_theme.dart';
import '../select_players_screen.dart';

// ==========================================
// 0. UTILITAIRES PARTAGÉS (JOUEURS & THÈME)
// ==========================================
Future<SeasonConfig> _loadCurrentSeason() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString('selected_season');
  if (saved != null) {
    final appSeason = AppSeason.values.firstWhere(
      (e) => e.name == saved,
      orElse: () => AppSeason.auto,
    );
    return SeasonManager.getSeason(appSeason);
  }
  return SeasonManager.getCurrentSeason();
}

// ==========================================
// 1. MODÈLES, DÉFIS PERDANTS & SECOURS LOCAL
// ==========================================
class UndercoverPlayer {
  final String name;
  String role; // 'Civil' ou 'Undercover'
  String secretWord;
  bool isDead;

  UndercoverPlayer({
    required this.name,
    this.role = '',
    this.secretWord = '',
    this.isDead = false,
  });
}

class UndercoverPair {
  final String id;
  final String civil;
  final String undercover;

  UndercoverPair({
    required this.id,
    required this.civil,
    required this.undercover,
  });

  factory UndercoverPair.fromJson(Map<String, dynamic> json) {
    return UndercoverPair(
      id: json['id']?.toString() ?? '',
      civil: json['civil']?.toString() ?? '',
      undercover: json['undercover']?.toString() ?? '',
    );
  }
}

final List<UndercoverPair> _fallbackPairs = [
  UndercoverPair(id: 'fb_u1', civil: 'Café', undercover: 'Thé'),
  UndercoverPair(id: 'fb_u2', civil: 'Bière', undercover: 'Vin'),
  UndercoverPair(id: 'fb_u3', civil: 'Burger', undercover: 'Pizza'),
  UndercoverPair(id: 'fb_u4', civil: 'Chien', undercover: 'Chat'),
];

// Défis si les CIVILS perdent
final List<String> _civilsLoseChallenges = [
  "Les Civils doivent applaudir les Undercovers pendant 20 secondes sans rigoler.",
  "Chaque Civil doit faire un compliment ultra exagéré aux Undercovers.",
  "Les Civils parlent en chuchotant jusqu'à la prochaine partie !",
  "Les Civils avouent comment ils se sont fait avoir et désignent le plus naïf.",
  "Les Civils font 10 squats chacun en remerciant les Undercovers.",
  "Les Civils doivent s'incliner devant les Undercovers comme devant la royauté.",
  "Chaque Civil doit dire 'Je suis désolé d'avoir douté de ton génie' à un Undercover.",
  "Les Civils n'ont plus le droit de dire 'Oui' ni 'Non' pendant 5 minutes.",
  "Les Civils doivent chanter 'Joyeux Anniversaire' aux Undercovers en chœur.",
  "Chaque Civil fait une révérence théâtrale aux gagnants.",
  "Les Civils doivent parler avec un accent étranger au choix jusqu'à la prochaine manche.",
  "Chaque Civil doit faire 5 pompes (ou boire 3 gorgées).",
  "Les Civils doivent garder un sourire figé pendant 30 secondes sans cligner des yeux.",
  "Les Civils lèvent leur verre et portent un toast officiel au talent des Undercovers.",
  "Chaque Civil doit avouer son plus gros fail de la soirée.",
  "Les Civils doivent mimer une défaite dramatique au ralenti pendant 10 secondes.",
  "Chaque Civil doit échanger sa place avec le joueur à sa gauche.",
  "Les Civils doivent tenir une jambe en l'air pendant 20 secondes.",
  "Les Civils n'ont plus le droit d'utiliser leurs prénoms pendant 1 tour : ils s'appellent 'Chef'.",
  "Chaque Civil doit faire un high-five respectueux à chaque Undercover.",
  "Les Civils doivent raconter en 1 phrase pourquoi ils étaient persuadés de gagner.",
  "Chaque Civil doit faire une grimace photo-finish et la tenir 10 secondes.",
  "Les Civils doivent réciter l'alphabet à l'envers (les 10 dernières lettres) en équipe.",
  "Chaque Civil doit imiter un chat triste pendant 10 secondes.",
  "Les Civils doivent tapoter le sommet de leur tête en se frottant le ventre pendant 15 secondes.",
  "Chaque Civil doit donner un surnom ridicule au groupe des Civils.",
  "Les Civils doivent rester totalement immobiles comme des statues pendant 25 secondes.",
  "Chaque Civil doit faire un compliment sincère à la personne en face de lui.",
  "Les Civils doivent se mettre à l'envers sur leur chaise pendant 1 minute.",
  "Chaque Civil doit chanter le refrain d'une chanson enfantine.",
  "Les Civils doivent faire la ola pour célébrer la victoire des Undercovers.",
  "Chaque Civil doit dire 'Je me suis fait berner' avec une voix de robot.",
  "Les Civils doivent taper 10 fois dans leurs mains en rythme avant de boire.",
  "Chaque Civil doit boire sa prochaine gorgée avec la main non dominante.",
  "Les Civils doivent garder les bras croisés jusqu'au début de la prochaine manche.",
  "Chaque Civil doit imiter son propre rire de façon ultra exagérée.",
  "Les Civils doivent remercier les Undercovers pour cette 'leçon de vie'.",
  "Chaque Civil doit dire un mot compliqué qui décrit sa défaite.",
  "Les Civils doivent faire un air de chien battu pendant 15 secondes.",
  "Chaque Civil doit toucher son nez avec son coude (ou essayer sérieusement).",
  "Les Civils doivent se lever et s'asseoir 5 fois de suite en silence.",
  "Chaque Civil doit avouer quel joueur il soupçonnait à tort depuis le début.",
  "Les Civils doivent applaudir avec un seul doigt pendant 10 secondes.",
  "Chaque Civil doit parler en rimes pendant sa prochaine phrase.",
  "Les Civils doivent tenir la chaise comme si elle allait s'envoler pendant 15 secondes.",
  "Chaque Civil doit faire un clin d'œil séducteur à un Undercover.",
  "Les Civils doivent compter jusqu'à 10 en chœur, mais en chuchotant.",
  "Chaque Civil doit faire un mini discours d'excuse de 10 secondes.",
  "Les Civils doivent lever les deux mains en l'air pendant 20 secondes.",
  "Chaque Civil doit imiter le cri de la poule pour assumer sa défaite.",
  "Les Civils doivent faire un 'check' secret inventé sur le moment avec les Undercovers.",
  "Chaque Civil doit citer 3 qualités qu'il admire chez les Undercovers.",
  "Les Civils doivent garder la bouche fermée et fredonner 'Marseillaise' pendant 10 secondes.",
  "Chaque Civil doit faire semblant de pleurer comme dans une télénovela.",
  "Les Civils doivent se serrer la main entre perdants en disant 'On fera mieux la prochaine fois'.",
  "Chaque Civil doit faire 15 secondes de chaise contre le mur.",
  "Les Civils doivent applaudir en rythme avec leurs pieds pendant 10 secondes.",
  "Chaque Civil doit dire une phrase entièrement en anglais (même approximatif).",
  "Les Civils doivent se mettre d'accord pour élire le 'MVP de la naïveté' parmi eux.",
  "Chaque Civil doit imiter une statue de la Liberté pendant 15 secondes.",
  "Les Civils doivent pousser un long soupir dramatique tous en même temps.",
  "Chaque Civil doit faire tourner ses pouces dans le sens inverse l'un de l'autre.",
  "Les Civils doivent dire 'Bravo maître' à chaque fois qu'un Undercover parle pendant 2 minutes.",
  "Chaque Civil doit raconter sa pire excuse pour être arrivé en retard.",
  "Les Civils doivent chanter une berceuse de 5 secondes pour les Undercovers.",
  "Chaque Civil doit garder ses lunettes (ou en mimer) façon détective raté.",
  "Les Civils doivent faire 5 tours sur eux-mêmes (doucement) !",
  "Chaque Civil doit imiter une vache ou un mouton au choix.",
  "Les Civils doivent faire une salutation militaire aux Undercovers.",
  "Chaque Civil doit dire la couleur de ses chaussettes ou avouer qu'il n'en porte pas.",
  "Les Civils doivent tapoter doucement la table façon tambour de défaite.",
  "Chaque Civil doit dire 'J'ai tout compris... mais trop tard.'",
  "Les Civils doivent pointer du doigt le joueur qui s'est fait le plus manipuler.",
  "Chaque Civil doit faire 10 secondes de danse de la défaite.",
  "Les Civils doivent garder les coudes collés au corps pendant 1 minute.",
  "Chaque Civil doit avouer son plus gros mensonge innocent de la semaine.",
  "Les Civils doivent applaudir les Undercovers sans faire aucun bruit.",
  "Chaque Civil doit mimer un photographe qui immortalise les gagnants.",
  "Les Civils doivent dire à l'unisson : 'On a rien vu venir !'",
  "Chaque Civil doit faire semblant de nager la brasse pendant 10 secondes.",
  "Les Civils doivent tenir leur verre avec les deux mains comme un bébé pendant 2 minutes.",
  "Chaque Civil doit choisir un animal qui représente sa prestation de détective.",
  "Les Civils doivent chanter la gamme musicale du grave à l'aigu.",
  "Chaque Civil doit faire un compliment sur la coupe de cheveux d'un Undercover.",
  "Les Civils doivent regarder le plafond pendant 15 secondes en réfléchissant à leurs erreurs.",
  "Chaque Civil doit faire une voix de narrateur de documentaire pour résumer la partie.",
  "Les Civils doivent s'auto-décerner un applaudissement d'encouragement.",
  "Chaque Civil doit dire quel plat il rêverait de manger là tout de suite.",
  "Les Civils doivent secouer la tête en rythme pendant 10 secondes.",
  "Chaque Civil doit faire semblant de signer un autographe dans les airs.",
  "Les Civils doivent dire 3 fois très vite : 'Un Undercover très couvert'.",
  "Chaque Civil doit imiter un pingouin qui marche sur la glace pendant 10 secondes.",
  "Les Civils doivent poser leurs mains sur la table et ne plus les bouger pendant 20 secondes.",
  "Chaque Civil doit faire un cœur avec ses doigts à l'équipe gagnante.",
  "Les Civils doivent imiter le bruit d'une sirène de police qui arrive trop tard.",
  "Chaque Civil doit raconter une blague nulle (si personne ne rit, c'est réussi !).",
  "Les Civils doivent dire 'On demande une revanche !' tous en même temps.",
  "Chaque Civil doit garder les yeux fermés pendant 15 secondes.",
  "Les Civils doivent faire une pose de super-héros blessé.",
  "Chaque Civil doit applaudir la meilleure phrase bluffée par un Undercover.",
];

// Défis si les UNDERCOVERS perdent
final List<String> _undercoversLoseChallenges = [
  "Les Undercovers doivent imiter une poule pendant 15 secondes.",
  "Les Undercovers servent à boire aux Civils avant la prochaine manche.",
  "Chaque Undercover doit raconter une anecdote gênante.",
  "Les Undercovers font 10 squats chacun.",
  "Les Undercovers parlent avec un accent étranger jusqu'à la prochaine partie.",
  "Chaque Undercover doit expliquer où il s'est trahi pendant le débat.",
  "Les Undercovers doivent faire une révérence d'excuse aux Civils.",
  "Chaque Undercover doit avouer son plus gros mensonge récent.",
  "Les Undercovers n'ont plus le droit de mentir pendant les 5 prochaines minutes.",
  "Chaque Undercover doit faire 5 pompes (ou 10 jumping jacks).",
  "Les Undercovers doivent chanter 'On est grillés' sur un air de leur choix.",
  "Chaque Undercover doit donner son téléphone à un Civil pour qu'il choisisse un fond d'écran (ou boire).",
  "Les Undercovers doivent rester debout pendant les 2 prochaines minutes.",
  "Chaque Undercover doit imiter le cri d'un animal choisi par les Civils.",
  "Les Undercovers doivent applaudir les Civils en disant 'Bien joué Sherlock !'",
  "Chaque Undercover doit révéler le mot qu'il pensait être celui des Civils.",
  "Les Undercovers doivent garder les mains derrière le dos pendant 1 minute.",
  "Chaque Undercover doit faire un compliment sincère à celui qui l'a démasqué.",
  "Les Undercovers doivent parler en voix très aiguë pendant 30 secondes.",
  "Chaque Undercover doit faire une grimace tenue pendant 10 secondes.",
  "Les Undercovers doivent ranger les verres vides de la table.",
  "Chaque Undercover doit citer 3 de ses pires défauts.",
  "Les Undercovers doivent imiter un robot en panne pendant 15 secondes.",
  "Chaque Undercover doit faire le tour de la table en marchant comme un crabe.",
  "Les Undercovers doivent tenir en équilibre sur un pied pendant 25 secondes.",
  "Chaque Undercover doit improviser un rap de 4 lignes sur son échec.",
  "Les Undercovers doivent dire 'Je promets de ne plus être suspect' 3 fois.",
  "Chaque Undercover doit montrer la dernière photo de sa galerie (sauf photo intime).",
  "Les Undercovers doivent chuchoter toutes leurs phrases jusqu'à la prochaine partie.",
  "Chaque Undercover doit imiter une célébrité choisie par le groupe.",
  "Les Undercovers doivent faire 20 secondes de planche.",
  "Chaque Undercover doit laisser les Civils lui inventer un surnom pour la soirée.",
  "Les Undercovers doivent boire leur prochaine gorgée sans utiliser leurs mains (ou avec la main faible).",
  "Chaque Undercover doit avouer son plus grand guilty pleasure musical.",
  "Les Undercovers doivent mimer un espion qui se fait attraper par des lasers.",
  "Chaque Undercover doit dire à voix haute ce qu'il a vraiment pensé du mot secret.",
  "Les Undercovers doivent rester silencieux pendant 1 minute entière.",
  "Chaque Undercover doit faire un wink/clin d'œil dramatique à chaque Civil.",
  "Les Undercovers doivent compter jusqu'à 20 en sautant à chaque chiffre pair.",
  "Chaque Undercover doit imiter une alarme de voiture pendant 10 secondes.",
  "Les Undercovers doivent poser pour une 'photo de garde à vue' (mimée).",
  "Chaque Undercover doit avouer quelle a été sa pire excuse pour sécher un événement.",
  "Les Undercovers doivent applaudir les mains au-dessus de la tête pendant 15 secondes.",
  "Chaque Undercover doit parler au ralenti pendant sa prochaine phrase.",
  "Les Undercovers doivent faire 10 secondes de moonwalk (ou essayer).",
  "Chaque Undercover doit donner 3 compliments à la personne à sa droite.",
  "Les Undercovers doivent toucher leurs orteils pendant 15 secondes sans plier les genoux.",
  "Chaque Undercover doit imiter le rire d'un méchant de film.",
  "Les Undercovers doivent se frapper la poitrine en disant 'C'était moi !'",
  "Chaque Undercover doit dire le nom de son crush d'enfance.",
  "Les Undercovers doivent jouer les serveurs pour remplir les verres d'eau de la table.",
  "Chaque Undercover doit faire une imitation de dinosaure pendant 10 secondes.",
  "Les Undercovers doivent réciter une comptine avec un air très sérieux.",
  "Chaque Undercover doit expliquer sa stratégie secrète en 2 phrases.",
  "Les Undercovers doivent faire 10 cercles avec les bras tendus.",
  "Chaque Undercover doit dire un mot en verlan dans chacune de ses 3 prochaines phrases.",
  "Les Undercovers doivent garder les yeux écarquillés pendant 15 secondes.",
  "Chaque Undercover doit faire un salut d'honneur au Civil qui a lancé le bon vote.",
  "Les Undercovers doivent imiter un commentateur sportif qui décrit leur propre défaite.",
  "Chaque Undercover doit boire 2 gorgées à la santé des détectives.",
  "Les Undercovers doivent chanter un duo improvisé sur l'air de 'Frère Jacques'.",
  "Chaque Undercover doit mimer qu'il est menotté pendant 30 secondes.",
  "Les Undercovers doivent avouer s'ils ont paniqué dès le premier tour.",
  "Chaque Undercover doit faire 5 talons-fesses très rapides.",
  "Les Undercovers doivent parler avec une voix très grave façon bande-annonce.",
  "Chaque Undercover doit citer un film dans lequel il serait un horrible espion.",
  "Les Undercovers doivent tenir leurs oreilles en même temps pendant 20 secondes.",
  "Chaque Undercover doit faire une blague (ou lire un jeu de mots nul).",
  "Les Undercovers doivent lever les bras en l'air et dire 'Je me rends !'",
  "Chaque Undercover doit imiter une mouche qui tourne autour de la table.",
  "Les Undercovers doivent tapoter sur la table en rythme pour les Civils.",
  "Chaque Undercover doit avouer son plus gros achat inutile récent.",
  "Les Undercovers doivent marcher en arrière sur 3 pas en s'excusant.",
  "Chaque Undercover doit faire une mimique de surprise totale.",
  "Les Undercovers doivent rester debout sur la pointe des pieds pendant 15 secondes.",
  "Chaque Undercover doit remercier les Civils de l'avoir 'libéré de son mensonge'.",
  "Les Undercovers doivent dire 'Je suis un piètre imposteur' en souriant.",
  "Chaque Undercover doit mimer qu'il joue de la guitare électrique pendant 10 secondes.",
  "Les Undercovers doivent faire la chorégraphie de la Macarena (au moins le refrain).",
  "Chaque Undercover doit avouer quelle personne il a essayé d'accuser à sa place.",
  "Les Undercovers doivent respirer fort comme Dark Vador pendant 15 secondes.",
  "Chaque Undercover doit faire une danse improvisée de 10 secondes.",
  "Les Undercovers doivent secouer leurs mains comme s'ils sortaient de l'eau.",
  "Chaque Undercover doit citer 3 excuses bidons qu'il aurait pu sortir.",
  "Les Undercovers doivent faire une pose de mannequin triste.",
  "Chaque Undercover doit épeler son prénom à l'envers.",
  "Les Undercovers doivent faire une vague mexicaine de la honte.",
  "Les Undercovers doivent mimer qu'ils ouvrent un coffre-fort ultra protégé.",
  "Les Undercovers doivent dire 3 fois vite : 'Je suis un agent très peu discret'.",
  "Chaque Undercover doit avouer la dernière recherche embarrassante sur son téléphone.",
  "Les Undercovers doivent garder le menton levé fièrement pendant 15 secondes.",
  "Les Undercovers doivent faire un bruit de laser de science-fiction.",
  "Les Undercovers doivent demander gentiment la permission de s'asseoir.",
  "Les Undercovers doivent mimer qu'ils sont pris en flagrant délit par un projecteur.",
  "Les Undercovers doivent faire un check de respect avec le vainqueur de la manche.",
  "Chaque Undercover doit résumer son échec en 3 mots exactement.",
  "Les Undercovers doivent faire 10 secondes de silence religieux.",
  "Les Undercovers doivent imiter un chef d'orchestre pendant 10 secondes.",
  "Les Undercovers doivent jurer qu'ils feront mieux la prochaine fois.",
  "Chaque Undercover doit choisir le premier joueur qui commencera la manche suivante.",
];

Future<List<UndercoverPair>> _loadWordPairs() async {
  const jsonUrl =
      'https://raw.githubusercontent.com/juliendalle74-design/FiestaBox/refs/heads/main/data/undercover.json';
  final prefs = await SharedPreferences.getInstance();
  String? rawJson;

  try {
    final res = await http.get(Uri.parse(jsonUrl)).timeout(const Duration(seconds: 6));
    if (res.statusCode == 200) {
      rawJson = res.body;
      await prefs.setString('cache_undercover', rawJson);
    }
  } catch (_) {
    rawJson = prefs.getString('cache_undercover');
  }

  if (rawJson != null) {
    final decoded = jsonDecode(rawJson);
    if (decoded is Map) {
      final map = Map<String, dynamic>.from(decoded);
      final rawPairs = (map['paires'] as List? ?? []).whereType();
      final pairs = rawPairs
          .map((e) => UndercoverPair.fromJson(Map<String, dynamic>.from(e)))
          .where((p) => p.civil.isNotEmpty && p.undercover.isNotEmpty)
          .toList();
      if (pairs.isNotEmpty) return pairs;
    }
  }

  return List.from(_fallbackPairs);
}

Future<List<UndercoverPlayer>> generateGamePlayers(
  List<String> playerNames,
  int undercoverCount,
) async {
  final pairs = await _loadWordPairs();
  final prefs = await SharedPreferences.getInstance();
  const seenKey = 'seen_undercover_pairs';
  final seen = prefs.getStringList(seenKey) ?? [];

  var available = pairs.where((p) => !seen.contains(p.id)).toList();
  if (available.isEmpty) {
    await prefs.remove(seenKey);
    seen.clear();
    available = List.from(pairs);
  }

  final randomPair = available[Random().nextInt(available.length)];
  seen.add(randomPair.id);
  await prefs.setStringList(seenKey, seen);

  final gamePlayers = playerNames.map((name) => UndercoverPlayer(name: name)).toList();
  gamePlayers.shuffle();

  for (int i = 0; i < gamePlayers.length; i++) {
    if (i < undercoverCount) {
      gamePlayers[i].role = 'Undercover';
      gamePlayers[i].secretWord = randomPair.undercover;
    } else {
      gamePlayers[i].role = 'Civil';
      gamePlayers[i].secretWord = randomPair.civil;
    }
  }

  gamePlayers.shuffle();
  return gamePlayers;
}

// ==========================================
// 2. ÉCRAN DE CONFIGURATION (PARAMÈTRES + SELECT PLAYERS)
// ==========================================
class UndercoverSetupScreen extends StatefulWidget {
  final List<String>? initialPlayers;
  const UndercoverSetupScreen({super.key, this.initialPlayers});

  @override
  State<UndercoverSetupScreen> createState() => _UndercoverSetupScreenState();
}

class _UndercoverSetupScreenState extends State<UndercoverSetupScreen> {
  List<String> _players = [];
  SeasonConfig _season = SeasonManager.getCurrentSeason();
  int _undercoverCount = 1;
  int? _debateSeconds = 60; // null = Illimité
  bool _isLoading = true;
  bool _isStarting = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final season = await _loadCurrentSeason();
    final prefs = await SharedPreferences.getInstance();
    final saved = widget.initialPlayers ?? prefs.getStringList('fiesta_saved_players') ?? [];
    await PlayerAvatarService.loadAll();
    if (!mounted) return;
    setState(() {
      _season = season;
      _players = List.from(saved);
      _isLoading = false;
    });
  }

  void _openPlayerSelector() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SelectPlayersScreen(
          title: '🕵️ Joueurs Undercover',
          startButtonLabel: 'VALIDER LES JOUEURS ✅',
          minPlayers: 3,
          onStart: (players, _) {
            setState(() => _players = List.from(players));
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  Future<void> _startGame() async {
    if (_isStarting) return;
    if (_players.length < 3) {
      _openPlayerSelector();
      return;
    }

    if (_undercoverCount >= _players.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Il doit y avoir au moins autant de Civils que d\'Undercovers !'),
          backgroundColor: const Color(0xFFFF2A75),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    setState(() => _isStarting = true);
    final gamePlayers = await generateGamePlayers(_players, _undercoverCount);
    if (!mounted) return;
    setState(() => _isStarting = false);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UndercoverRevealScreen(
          players: gamePlayers,
          originalPlayerNames: List.from(_players),
          undercoverCount: _undercoverCount,
          debateSeconds: _debateSeconds,
          season: _season,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;
    return Scaffold(
      backgroundColor: s.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              s.backgroundAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    s.background.withValues(alpha: 0.65),
                    s.backgroundBottom.withValues(alpha: 0.92),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: _isLoading
                ? Center(child: CircularProgressIndicator(color: s.primary))
                : Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black.withValues(alpha: 0.4),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                '🕵️ Undercover',
                                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(color: s.primary.withValues(alpha: 0.7)),
                              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            onPressed: _openPlayerSelector,
                            icon: Icon(Icons.group_rounded, color: s.primary),
                            label: Text(
                              _players.isEmpty
                                  ? 'Sélectionner les joueurs (min. 3)'
                                  : 'Gérer les joueurs (${_players.length})',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: s.surface.withValues(alpha: 0.88),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Imposteurs :',
                                style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                              ),
                              Row(
                                children: [1, 2, 3].map((count) {
                                  final isSelected = _undercoverCount == count;
                                  return GestureDetector(
                                    onTap: () => setState(() => _undercoverCount = count),
                                    child: Container(
                                      margin: const EdgeInsets.only(left: 8),
                                      width: 38,
                                      height: 34,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? const Color(0xFFFF2A75)
                                            : Colors.white.withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: isSelected ? Colors.white : Colors.white12,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Text(
                                        '$count',
                                        style: TextStyle(
                                          color: isSelected ? Colors.white : Colors.white60,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: s.surface.withValues(alpha: 0.88),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Débat :',
                                style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                              ),
                              Row(
                                children: [30, 60, 90, null].map((sec) {
                                  final isSelected = _debateSeconds == sec;
                                  return GestureDetector(
                                    onTap: () => setState(() => _debateSeconds = sec),
                                    child: Container(
                                      margin: const EdgeInsets.only(left: 6),
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? s.primary
                                            : Colors.white.withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: isSelected ? Colors.white : Colors.white12,
                                          width: 1.3,
                                        ),
                                      ),
                                      child: Text(
                                        sec == null ? '∞' : '${sec}s',
                                        style: TextStyle(
                                          color: isSelected ? Colors.black : Colors.white60,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),
                        if (_players.isNotEmpty) ...[
                          Text(
                            'JOUEURS PRÊTS (${_players.length})',
                            style: TextStyle(color: s.primary, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.4),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: SingleChildScrollView(
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _players.map((name) {
                                  return Container(
                                    padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
                                    decoration: BoxDecoration(
                                      color: s.surface.withValues(alpha: 0.88),
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        PlayerAvatar(name: name, size: 28, borderColor: s.primary),
                                        const SizedBox(width: 8),
                                        Text(
                                          name,
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ] else
                          const Spacer(),

                        const SizedBox(height: 12),
                        _UndercoverButton3D(
                          label: _isStarting ? 'CHARGEMENT...' : 'DISTRIBUER LES RÔLES 🎲',
                          color: s.primary,
                          textColor: Colors.black,
                          onTap: _startGame,
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 3. ÉCRAN DE RÉVÉLATION SECRÈTE (CARTE 3D FLIP)
// ==========================================
class UndercoverRevealScreen extends StatefulWidget {
  final List<UndercoverPlayer> players;
  final List<String> originalPlayerNames;
  final int undercoverCount;
  final int? debateSeconds;
  final SeasonConfig? season;

  const UndercoverRevealScreen({
    super.key,
    required this.players,
    required this.originalPlayerNames,
    required this.undercoverCount,
    this.debateSeconds,
    this.season,
  });

  @override
  State<UndercoverRevealScreen> createState() => _UndercoverRevealScreenState();
}

class _UndercoverRevealScreenState extends State<UndercoverRevealScreen> {
  late SeasonConfig _season;
  int _currentPlayerIndex = 0;
  bool _isWordRevealed = false;
  bool _navigatedToBoard = false;

  double _rotateX = 0.0;
  double _rotateY = 0.0;

  @override
  void initState() {
    super.initState();
    _season = widget.season ?? SeasonManager.getCurrentSeason();
  }

  void _nextPlayer() {
    if (_navigatedToBoard || !_isWordRevealed) return;
    setState(() {
      _isWordRevealed = false;
      if (_currentPlayerIndex < widget.players.length - 1) {
        _currentPlayerIndex++;
      } else {
        _navigatedToBoard = true;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => UndercoverGameBoard(
              players: widget.players,
              originalPlayerNames: widget.originalPlayerNames,
              undercoverCount: widget.undercoverCount,
              debateSeconds: widget.debateSeconds,
              season: _season,
            ),
          ),
        );
      }
    });
  }

  void _updateTilt(Offset localPosition, Size size) {
    final dx = (localPosition.dx / size.width) - 0.5;
    final dy = (localPosition.dy / size.height) - 0.5;
    setState(() {
      _rotateY = dx * 0.16;
      _rotateX = -dy * 0.16;
    });
  }

  void _resetTilt() {
    setState(() {
      _rotateX = 0.0;
      _rotateY = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;
    final currentPlayer = widget.players[_currentPlayerIndex];
    final bool isLastPlayer = _currentPlayerIndex == widget.players.length - 1;
    final Color cardColor = _isWordRevealed ? const Color(0xFFFF2A75) : const Color(0xFF00F0FF);

    return Scaffold(
      backgroundColor: s.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              s.backgroundAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.25),
                    s.backgroundBottom.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: AbsorbPointer(
              absorbing: _navigatedToBoard,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black.withValues(alpha: 0.4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            '🕵️ Distribution des Rôles',
                            style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: s.surface.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: s.primary.withValues(alpha: 0.5)),
                          ),
                          child: Text(
                            '${_currentPlayerIndex + 1} / ${widget.players.length}',
                            style: TextStyle(color: s.primary, fontWeight: FontWeight.w900, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final size = Size(constraints.maxWidth, constraints.maxHeight);
                          final tiltMatrix = Matrix4.identity()
                            ..setEntry(3, 2, 0.0014)
                            ..rotateX(_rotateX)
                            ..rotateY(_rotateY);

                          return MouseRegion(
                            onHover: (e) => _updateTilt(e.localPosition, size),
                            onExit: (_) => _resetTilt(),
                            child: GestureDetector(
                              onTap: () => setState(() => _isWordRevealed = !_isWordRevealed),
                              onPanUpdate: (d) => _updateTilt(d.localPosition, size),
                              onPanEnd: (_) => _resetTilt(),
                              onTapCancel: _resetTilt,
                              child: TweenAnimationBuilder<Matrix4>(
                                duration: const Duration(milliseconds: 160),
                                curve: Curves.easeOutCubic,
                                tween: Matrix4Tween(begin: tiltMatrix, end: tiltMatrix),
                                builder: (context, matrix, child) => Transform(
                                  alignment: Alignment.center,
                                  transform: matrix,
                                  child: child,
                                ),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 420),
                                  transitionBuilder: (child, animation) {
                                    final rotate = Tween(begin: pi / 2, end: 0.0).animate(
                                      CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
                                    );
                                    return AnimatedBuilder(
                                      animation: rotate,
                                      child: child,
                                      builder: (context, child) {
                                        return Transform(
                                          alignment: Alignment.center,
                                          transform: Matrix4.identity()
                                            ..setEntry(3, 2, 0.0014)
                                            ..rotateY(rotate.value),
                                          child: child,
                                        );
                                      },
                                    );
                                  },
                                  child: _buildRevealCard(
                                    key: ValueKey('$_currentPlayerIndex-$_isWordRevealed'),
                                    player: currentPlayer,
                                    cardColor: cardColor,
                                    season: s,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),

                    Opacity(
                      opacity: _isWordRevealed ? 1.0 : 0.45,
                      child: _UndercoverButton3D(
                        label: isLastPlayer ? 'LANCER LE DÉBAT 🚀' : 'JOUEUR SUIVANT ➡️',
                        color: _isWordRevealed ? const Color(0xFF00F0FF) : Colors.grey.shade700,
                        textColor: Colors.black,
                        onTap: _nextPlayer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRevealCard({
    required Key key,
    required UndercoverPlayer player,
    required Color cardColor,
    required SeasonConfig season,
  }) {
    const double depth = 8.0;
    return Stack(
      key: key,
      children: [
        Positioned(
          top: depth,
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            decoration: BoxDecoration(
              color: cardColor.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(28),
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          bottom: depth,
          child: Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.3),
                radius: 1.1,
                colors: [
                  cardColor.withValues(alpha: _isWordRevealed ? 0.35 : 0.22),
                  season.surface,
                  const Color(0xFF090717),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: cardColor.withValues(alpha: 0.85), width: 2.2),
              boxShadow: [
                BoxShadow(color: cardColor.withValues(alpha: 0.35), blurRadius: 24, spreadRadius: 1),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!_isWordRevealed) ...[
                    PlayerAvatar(
                      name: player.name,
                      size: 112,
                      borderColor: cardColor,
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'PASSE LE TÉLÉPHONE À',
                      style: TextStyle(
                        color: cardColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      player.name.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        shadows: [
                          Shadow(color: cardColor.withValues(alpha: 0.9), blurRadius: 20),
                          const Shadow(color: Colors.black, blurRadius: 8),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: cardColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: cardColor.withValues(alpha: 0.6)),
                      ),
                      child: const Text(
                        'Touche la carte pour voir ton mot secret',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ] else ...[
                    Text(
                      player.name.toUpperCase(),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text('🔐', style: TextStyle(fontSize: 64)),
                    const SizedBox(height: 16),
                    Text(
                      'TON MOT SECRET EST :',
                      style: TextStyle(
                        color: cardColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.6,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      player.secretWord.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1.2,
                        shadows: [
                          Shadow(color: cardColor.withValues(alpha: 0.9), blurRadius: 22),
                          const Shadow(color: Colors.black, blurRadius: 10),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: const Text(
                        'Mémorise-le puis touche pour masquer',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ==========================================
// 4. PLATEAU DE JEU (CHRONO DÉBAT + VOTE)
// ==========================================
class UndercoverGameBoard extends StatefulWidget {
  final List<UndercoverPlayer> players;
  final List<String> originalPlayerNames;
  final int undercoverCount;
  final int? debateSeconds;
  final SeasonConfig? season;

  const UndercoverGameBoard({
    super.key,
    required this.players,
    required this.originalPlayerNames,
    required this.undercoverCount,
    this.debateSeconds,
    this.season,
  });

  @override
  State<UndercoverGameBoard> createState() => _UndercoverGameBoardState();
}

class _UndercoverGameBoardState extends State<UndercoverGameBoard> {
  late SeasonConfig _season;
  final Map<String, int> _sipsTracker = {};
  Timer? _debateTimer;
  int _secondsLeft = 0;
  bool _isEliminationOpen = false;
  bool _navigatedToEnd = false;

  bool get _isUiLocked => _isEliminationOpen || _navigatedToEnd;

  @override
  void initState() {
    super.initState();
    _season = widget.season ?? SeasonManager.getCurrentSeason();
    for (final p in widget.players) {
      _sipsTracker[p.name] = 0;
    }
    if (widget.debateSeconds != null) {
      _secondsLeft = widget.debateSeconds!;
      _startDebateTimer();
    }
  }

  @override
  void dispose() {
    _debateTimer?.cancel();
    super.dispose();
  }

  void _syncMixSips() {
    final mix = FiestaMixManager.instance;
    if (mix.isActive && !mix.isCompleted) {
      mix.recordCurrentGameSips(Map<String, int>.from(_sipsTracker));
    }
  }

  void _startDebateTimer() {
    if (widget.debateSeconds == null || _secondsLeft <= 0) return;
    _debateTimer?.cancel();
    _debateTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft > 1) {
        setState(() => _secondsLeft--);
      } else {
        timer.cancel();
        setState(() => _secondsLeft = 0);
      }
    });
  }

  String _formatTime(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _eliminatePlayer(UndercoverPlayer player) {
    if (_isUiLocked || player.isDead) return;
    _debateTimer?.cancel();
    _isEliminationOpen = true;
    setState(() {
      player.isDead = true;
      _sipsTracker[player.name] = (_sipsTracker[player.name] ?? 0) + 2;
    });
    _syncMixSips();

    final bool isUndercover = player.role == 'Undercover';
    final Color accent = isUndercover ? const Color(0xFF10B981) : const Color(0xFFFF2A75);

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Elimination',
      barrierColor: Colors.black.withValues(alpha: 0.72),
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.75, end: 1.0).animate(curved),
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  constraints: const BoxConstraints(maxWidth: 420),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [_season.surface, const Color(0xFF0A0818)],
                    ),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: accent, width: 2),
                    boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.35), blurRadius: 30)],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(isUndercover ? '🕵️' : '💀', style: const TextStyle(fontSize: 54)),
                      const SizedBox(height: 10),
                      Text(
                        '${player.name} éliminé !',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: accent),
                        ),
                        child: Text(
                          'C\'était un ${player.role.toUpperCase()}',
                          style: TextStyle(color: accent, fontSize: 16, fontWeight: FontWeight.w900),
                        ),
                      ),
                      const SizedBox(height: 22),
                      _UndercoverButton3D(
                        label: 'CONTINUER',
                        color: accent,
                        textColor: Colors.black,
                        onTap: () {
                          _isEliminationOpen = false;
                          Navigator.of(context).pop();
                          final ended = _checkGameEnd();
                          if (!ended && widget.debateSeconds != null) {
                            setState(() => _secondsLeft = widget.debateSeconds!);
                            _startDebateTimer();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ).then((_) {
      _isEliminationOpen = false;
    });
  }

  bool _checkGameEnd() {
    int aliveCivils = widget.players.where((p) => !p.isDead && p.role == 'Civil').length;
    int aliveUndercovers = widget.players.where((p) => !p.isDead && p.role == 'Undercover').length;

    final mix = FiestaMixManager.instance;
    if (mix.isActive && !mix.isCompleted) {
      if (mix.mode == FiestaMixMode.fiveMinutes &&
          mix.gameEndTime != null &&
          DateTime.now().isAfter(mix.gameEndTime!)) {
        _navigatedToEnd = true;
        _syncMixSips();
        mix.finishCurrentGame(context);
        return true;
      }
      if (mix.mode == FiestaMixMode.oneRoundPerPlayer) {
        _syncMixSips();
        mix.registerTurn(context);
        if (!mounted || mix.currentTurn >= mix.players.length) {
          return true;
        }
      }
    }

    if (aliveUndercovers == 0) {
      for (final p in widget.players) {
        if (p.role == 'Undercover') {
          _sipsTracker[p.name] = (_sipsTracker[p.name] ?? 0) + 3;
        }
      }
      _syncMixSips();
      _navigatedToEnd = true;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => UndercoverEndScreen(
            title: "🎉 Victoire des Civils !",
            message: "Tous les imposteurs ont été démasqués !",
            loserLabel: "Gage pour les UNDERCOVERS",
            challengesPool: _undercoversLoseChallenges,
            accent: const Color(0xFF10B981),
            originalPlayerNames: widget.originalPlayerNames,
            undercoverCount: widget.undercoverCount,
            debateSeconds: widget.debateSeconds,
            season: _season,
          ),
        ),
      );
      return true;
    } else if (aliveCivils <= aliveUndercovers) {
      for (final p in widget.players) {
        if (p.role == 'Civil') {
          _sipsTracker[p.name] = (_sipsTracker[p.name] ?? 0) + 3;
        }
      }
      _syncMixSips();
      _navigatedToEnd = true;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => UndercoverEndScreen(
            title: "🕵️ Victoire des Undercovers !",
            message: "Les imposteurs ont réussi à s'imposer !",
            loserLabel: "Gage pour les CIVILS",
            challengesPool: _civilsLoseChallenges,
            accent: const Color(0xFFFF2A75),
            originalPlayerNames: widget.originalPlayerNames,
            undercoverCount: widget.undercoverCount,
            debateSeconds: widget.debateSeconds,
            season: _season,
          ),
        ),
      );
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;
    final bool isLowTime = widget.debateSeconds != null && _secondsLeft <= 10;
    final Color timerColor = isLowTime ? const Color(0xFFFF2A75) : s.primary;

    return Scaffold(
      backgroundColor: s.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              s.backgroundAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.25),
                    s.backgroundBottom.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: AbsorbPointer(
              absorbing: _isUiLocked,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black.withValues(alpha: 0.4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
                            ),
                          ),
                          onPressed: _isUiLocked
                              ? null
                              : () {
                                  _syncMixSips();
                                  Navigator.pop(context);
                                },
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            '🗳️ Plateau de Vote',
                            style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: Colors.white70),
                          onPressed: _isUiLocked
                              ? null
                              : () {
                                  _syncMixSips();
                                  Navigator.of(context).popUntil((route) => route.isFirst);
                                },
                        ),
                      ],
                    ),

                    if (widget.debateSeconds != null) ...[
                      const SizedBox(height: 10),
                      Center(
                        child: Text(
                          _secondsLeft == 0 ? 'TEMPS ÉCOULÉ ! VOTEZ !' : _formatTime(_secondsLeft),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _secondsLeft == 0 ? const Color(0xFFFF2A75) : timerColor,
                            fontSize: _secondsLeft == 0 ? 24 : 52,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            shadows: [
                              Shadow(color: timerColor.withValues(alpha: 0.9), blurRadius: 20),
                              const Shadow(color: Colors.black, blurRadius: 10),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],

                    const SizedBox(height: 10),
                    Text(
                      'Débattez, puis touchez un suspect pour l\'éliminer :',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 14.5, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 1.25,
                        ),
                        itemCount: widget.players.length,
                        itemBuilder: (context, index) {
                          final player = widget.players[index];
                          return GestureDetector(
                            onTap: _isUiLocked || player.isDead ? null : () => _eliminatePlayer(player),
                            child: Opacity(
                              opacity: player.isDead ? 0.38 : 1.0,
                              child: Stack(
                                children: [
                                  Positioned(
                                    top: 5,
                                    left: 0,
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: player.isDead
                                            ? Colors.black54
                                            : s.primary.withValues(alpha: 0.38),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 0,
                                    left: 0,
                                    right: 0,
                                    bottom: 5,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: s.surface.withValues(alpha: 0.94),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: player.isDead
                                              ? Colors.white12
                                              : s.primary.withValues(alpha: 0.65),
                                          width: 1.6,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          PlayerAvatar(
                                            name: player.name,
                                            size: 46,
                                            borderColor: player.isDead ? Colors.grey : s.primary,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            player.name,
                                            style: TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.w900,
                                              color: player.isDead ? Colors.grey : Colors.white,
                                              decoration: player.isDead ? TextDecoration.lineThrough : null,
                                            ),
                                          ),
                                          if (player.isDead) ...[
                                            const SizedBox(height: 4),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFF2A75).withValues(alpha: 0.25),
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                player.role,
                                                style: const TextStyle(
                                                  color: Color(0xFFFF2A75),
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 5. VRAIE PAGE DE FIN DE PARTIE (DÉFI SANS CARTE)
// ==========================================
class UndercoverEndScreen extends StatefulWidget {
  final String title;
  final String message;
  final String loserLabel;
  final List<String> challengesPool;
  final Color accent;
  final List<String> originalPlayerNames;
  final int undercoverCount;
  final int? debateSeconds;
  final SeasonConfig season;

  const UndercoverEndScreen({
    super.key,
    required this.title,
    required this.message,
    required this.loserLabel,
    required this.challengesPool,
    required this.accent,
    required this.originalPlayerNames,
    required this.undercoverCount,
    required this.debateSeconds,
    required this.season,
  });

  @override
  State<UndercoverEndScreen> createState() => _UndercoverEndScreenState();
}

class _UndercoverEndScreenState extends State<UndercoverEndScreen> {
  late String _selectedChallenge;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _pickChallenge();
  }

  void _pickChallenge() {
    _selectedChallenge =
        widget.challengesPool[Random().nextInt(widget.challengesPool.length)];
  }

  Future<void> _replayGame() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    final newGamePlayers = await generateGamePlayers(
      widget.originalPlayerNames,
      widget.undercoverCount,
    );
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => UndercoverRevealScreen(
          players: newGamePlayers,
          originalPlayerNames: widget.originalPlayerNames,
          undercoverCount: widget.undercoverCount,
          debateSeconds: widget.debateSeconds,
          season: widget.season,
        ),
      ),
    );
  }

  void _quitToMenu() {
    FiestaMixManager.instance.stopSession();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.season;
    final accent = widget.accent;

    return Scaffold(
      backgroundColor: s.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              s.backgroundAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.35),
                    s.backgroundBottom.withValues(alpha: 0.92),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: _quitToMenu,
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                        tooltip: 'Retour au menu',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black.withValues(alpha: 0.45),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
                          ),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: _quitToMenu,
                        icon: const Icon(Icons.close_rounded, color: Colors.white70),
                        tooltip: 'Quitter',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black.withValues(alpha: 0.45),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Text('🏆', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 10),
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: accent,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                      shadows: const [Shadow(color: Colors.black87, blurRadius: 14)],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      children: [
                        Text(
                          '🔥 ${widget.loserLabel.toUpperCase()} 🔥',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFFF2A75),
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            shadows: [
                              Shadow(color: Colors.black, blurRadius: 10),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          _selectedChallenge,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            height: 1.25,
                            shadows: [
                              Shadow(color: Colors.black, blurRadius: 16),
                              Shadow(color: Color(0xFFFF2A75), blurRadius: 14),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF2A75),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF2A75).withValues(alpha: 0.55),
                                blurRadius: 18,
                              ),
                            ],
                          ),
                          child: const Text(
                            'OU CUL SEC ! 🍺',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextButton.icon(
                          onPressed: () => setState(_pickChallenge),
                          icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
                          label: const Text(
                            'Changer de défi',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              shadows: [Shadow(color: Colors.black, blurRadius: 8)],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  if (FiestaMixManager.instance.isActive) ...[
                    _UndercoverButton3D(
                      label: 'JEU SUIVANT 🚀',
                      color: accent,
                      textColor: Colors.black,
                      onTap: () =>
                          FiestaMixManager.instance.finishCurrentGame(context),
                    ),
                    const SizedBox(height: 10),
                    _UndercoverButton3D(
                      label: 'ARRÊTER LE MIX',
                      color: Colors.white.withValues(alpha: 0.14),
                      textColor: Colors.white,
                      onTap: _quitToMenu,
                    ),
                  ] else ...[
                    _UndercoverButton3D(
                      label: _isLoading ? 'CHARGEMENT...' : 'REJOUER 🔄',
                      color: accent,
                      textColor: Colors.black,
                      onTap: _replayGame,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _UndercoverButton3D(
                            label: 'MODIFIER JOUEURS',
                            color: Colors.white.withValues(alpha: 0.14),
                            textColor: Colors.white,
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => UndercoverSetupScreen(
                                    initialPlayers: widget.originalPlayerNames,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _UndercoverButton3D(
                            label: 'QUITTER 🚪',
                            color: const Color(0xFFFF2A75),
                            textColor: Colors.white,
                            onTap: _quitToMenu,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// BOUTON 3D STYLE FIESTABOX
// ==========================================
class _UndercoverButton3D extends StatefulWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _UndercoverButton3D({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  State<_UndercoverButton3D> createState() => _UndercoverButton3DState();
}

class _UndercoverButton3DState extends State<_UndercoverButton3D> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    const double depth = 5.0;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: SizedBox(
        height: 58,
        child: Stack(
          children: [
            Positioned(
              top: depth,
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 70),
              top: _pressed ? depth : 0,
              left: 0,
              right: 0,
              bottom: _pressed ? 0 : depth,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  widget.label,
                  style: TextStyle(
                    color: widget.textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}