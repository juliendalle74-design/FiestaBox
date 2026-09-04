import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

// ==========================================
// 1. BANQUE DE QUESTIONS DIVERSIFIÉE
// ==========================================
final List<String> chronoQuestions = [
  // --- 1 à 25 : Alcool, Soirée & Pop Culture ---
  "Cite 3 marques de bière !",
  "Cite 3 cocktails à base de rhum !",
  "Cite 3 alcools forts transparents !",
  "Cite 3 cocktails qui contiennent du citron !",
  "Cite 3 snacks idéaux pour l'apéro !",
  "Cite 3 excuses bidons pour arriver en retard !",
  "Cite 3 raisons de louper un cours ou le travail !",
  "Cite 3 phrases qu'on entend toujours en soirée !",
  "Cite 3 séries disponibles sur Netflix !",
  "Cite 3 super-héroïnes ou super-héros Marvel !",
  "Cite 3 personnages de Star Wars !",
  "Cite 3 acteurs ayant joué Batman ou James Bond !",
  "Cite 3 films d'animation Disney !",
  "Cite 3 méchants dans des films d'horreur !",
  "Cite 3 chaînes YouTube célèbres !",
  "Cite 3 télé-réalités connues !",
  "Cite 3 mangas très populaires !",
  "Cite 3 jeux vidéo qui se jouent en multijoueur !",
  "Cite 3 rappeurs français connus !",
  "Cite 3 chansons incontournables de soirée !",
  "Cite 3 réseaux sociaux !",
  "Cite 3 influenceurs ou streamers connus !",
  "Cite 3 jeux de société classiques !",
  "Cite 3 personnages de la saga Harry Potter !",
  "Cite 3 consoles de jeux vidéo !",

  // --- 26 à 50 : Nourriture & Cuisine ---
  "Cite 3 fast-foods célèbres !",
  "Cite 3 ingrédients pour faire une pizza !",
  "Cite 3 fruits tropicaux !",
  "Cite 3 types de fromages français !",
  "Cite 3 sauces qu'on met dans un kebab ou burger !",
  "Cite 3 parfums de glace populaires !",
  "Cite 3 plats traditionnels français !",
  "Cite 3 légumes verts !",
  "Cite 3 choses qu'on mange au petit-déjeuner !",
  "Cite 3 plats italiens hors pizza et pâtes !",
  "Cite 3 viennoiseries !",
  "Cite 3 gâteaux ou pâtisseries !",
  "Cite 3 épices très utilisées en cuisine !",
  "Cite 3 aliments qu'on cuit au barbecue !",
  "Cite 3 types de pâtes !",
  "Cite 3 fruits rouges !",
  "Cite 3 marques de sodas !",
  "Cite 3 aliments sucrés qu'on étale sur du pain !",
  "Cite 3 ingrédients pour préparer une salade !",
  "Cite 3 boissons chaudes !",
  "Cite 3 plats asiatiques connus !",
  "Cite 3 choses à mettre dans un sandwich !",
  "Cite 3 types de viandes ou poissons !",
  "Cite 3 desserts au chocolat !",
  "Cite 3 condiments !",

  // --- 51 à 75 : Vie quotidienne & Objets ---
  "Cite 3 objets qu'on trouve dans une salle de bain !",
  "Cite 3 applications de ton téléphone !",
  "Cite 3 objets qu'on a toujours dans sa poche ou son sac !",
  "Cite 3 meubles qu'on trouve dans une chambre !",
  "Cite 3 objets dans une cuisine !",
  "Cite 3 fournitures scolaires !",
  "Cite 3 vêtements d'hiver !",
  "Cite 3 vêtements d'été !",
  "Cite 3 choses qui marchent avec des piles !",
  "Cite 3 marques de chaussures de sport !",
  "Cite 3 marques de vêtements célèbres !",
  "Cite 3 appareils électroménagers !",
  "Cite 3 choses qu'on oublie souvent en partant en vacances !",
  "Cite 3 objets qu'on trouve sur une table de nuit !",
  "Cite 3 marques de téléphones !",
  "Cite 3 types de bijoux !",
  "Cite 3 objets en plastique du quotidien !",
  "Cite 3 produits de beauté ou de soin !",
  "Cite 3 choses qu'on trouve dans un portefeuille !",
  "Cite 3 outils de bricolage !",
  "Cite 3 choses qui font du bruit dans une maison !",
  "Cite 3 objets qu'on trouve dans une trousse de secours !",
  "Cite 3 types de vêtements d'intérieur !",
  "Cite 3 accessoires pour cheveux !",
  "Cite 3 choses qu'on jette à la poubelle tous les jours !",

  // --- 76 à 100 : Géographie, Villes & Pays ---
  "Cite 3 pays qui commencent par 'A' !",
  "Cite 3 pays qui commencent par 'M' !",
  "Cite 3 capitales asiatiques !",
  "Cite 3 capitales européennes !",
  "Cite 3 villes françaises hors Paris !",
  "Cite 3 pays bordés par l'Océan Atlantique !",
  "Cite 3 grandes villes des États-Unis !",
  "Cite 3 pays francophones !",
  "Cite 3 îles ou archipels paradisiaques !",
  "Cite 3 fleuves ou rivières connus !",
  "Cite 3 mers ou océans !",
  "Cite 3 pays d'Amérique du Sud !",
  "Cite 3 pays où il fait très chaud toute l'année !",
  "Cite 3 pays avec un drapeau rouge !",
  "Cite 3 pays d'Afrique !",
  "Cite 3 monuments connus dans le monde !",
  "Cite 3 villes espagnoles !",
  "Cite 3 pays qui ont déjà gagné la Coupe du Monde de football !",
  "Cite 3 stations de ski !",
  "Cite 3 mers ou lacs célèbres !",
  "Cite 3 pays voisins de la France !",
  "Cite 3 états des États-Unis !",
  "Cite 3 langues parlées en Europe !",
  "Cite 3 pays connus pour leur gastronomie !",
  "Cite 3 destinations touristiques populaires !",

  // --- 101 à 125 : Animaux & Nature ---
  "Cite 3 races de chiens !",
  "Cite 3 animaux marins !",
  "Cite 3 animaux sauvages d'Afrique !",
  "Cite 3 oiseaux qui ne volent pas !",
  "Cite 3 animaux qui hibernent !",
  "Cite 3 insectes volants !",
  "Cite 3 animaux de la ferme !",
  "Cite 3 races de chats !",
  "Cite 3 reptiles !",
  "Cite 3 animaux qui vivent dans la forêt !",
  "Cite 3 fleurs célèbres !",
  "Cite 3 arbres qu'on trouve en France !",
  "Cite 3 animaux préhistoriques !",
  "Cite 3 animaux qui pondent des œufs !",
  "Cite 3 animaux dangereux pour l'homme !",
  "Cite 3 poissons qu'on peut manger !",
  "Cite 3 animaux qui ont une coquille ou une carapace !",
  "Cite 3 phénomènes météorologiques !",
  "Cite 3 saisons de l'année !",
  "Cite 3 choses qu'on trouve dans un jardin !",
  "Cite 3 animaux qui vivent dans la banquise !",
  "Cite 3 bruits d'animaux !",
  "Cite 3 animaux herbivores !",
  "Cite 3 animaux carnivores !",
  "Cite 3 félins !",

  // --- 126 à 150 : Sports, Loisirs & Transports ---
  "Cite 3 sports qui se jouent avec un ballon !",
  "Cite 3 sports d'hiver !",
  "Cite 3 sports de combat !",
  "Cite 3 marques de voitures allemandes !",
  "Cite 3 marques de voitures françaises !",
  "Cite 3 moyens de transport écologiques !",
  "Cite 3 moyens de transport en commun !",
  "Cite 3 sports individuels !",
  "Cite 3 positions au football !",
  "Cite 3 épreuves d'athlétisme !",
  "Cite 3 compétitions sportives mondiales !",
  "Cite 3 sports qui se pratiquent dans l'eau !",
  "Cite 3 instruments de musique à cordes !",
  "Cite 3 instruments de musique à vent !",
  "Cite 3 styles de musique !",
  "Cite 3 activités de plein air !",
  "Cite 3 passe-temps qu'on fait chez soi !",
  "Cite 3 danses traditionnelles ou modernes !",
  "Cite 3 sports qui utilisent une raquette !",
  "Cite 3 métiers de l'aéronautique ou des transports !",
  "Cite 3 véhicules à deux roues !",
  "Cite 3 types de bateaux !",
  "Cite 3 constructeurs automobiles asiatiques !",
  "Cite 3 grandes marques de sport !",
  "Cite 3 activités créatives !",

  // --- 151 à 175 : Mots, Langue & Culture Générale ---
  "Cite 3 mots qui riment avec 'Fête' !",
  "Cite 3 mots qui riment avec 'Amour' !",
  "Cite 3 mots qui riment avec 'Nuit' !",
  "Cite 3 prénoms féminins qui commencent par 'L' !",
  "Cite 3 prénoms masculins qui commencent par 'A' !",
  "Cite 3 verbes du premier groupe !",
  "Cite 3 synonymes du mot 'Grand' !",
  "Cite 3 mots d'argot pour dire 'Argent' !",
  "Cite 3 mots d'argot pour dire 'Ami' !",
  "Cite 3 mots anglais utilisés fréquemment en français !",
  "Cite 3 couleurs primaires ou secondaires !",
  "Cite 3 matières scientifiques enseignées à l'école !",
  "Cite 3 métiers qui nécessitent un uniforme !",
  "Cite 3 métiers du domaine médical !",
  "Cite 3 inventeurs ou scientifiques connus !",
  "Cite 3 peintres célèbres !",
  "Cite 3 époques historiques !",
  "Cite 3 planètes du système solaire !",
  "Cite 3 métaux précieux ou courants !",
  "Cite 3 personnages de la mythologie grecque ou romaine !",
  "Cite 3 formes géométriques !",
  "Cite 3 organes du corps humain !",
  "Cite 3 sentiments ou émotions !",
  "Cite 3 fêtes célèbres dans l'année !",
  "Cite 3 éléments du tableau périodique !",

  // --- 176 à 200 : Humour, Drôle & Absurde ---
  "Cite 3 choses à ne PAS dire lors d'un premier rendez-vous !",
  "Cite 3 choses à ne PAS faire dans un ascenseur plein !",
  "Cite 3 pires cadeaux à recevoir à son anniversaire !",
  "Cite 3 choses qu'on fait quand personne ne regarde !",
  "Cite 3 raisons de larguer quelqu'un !",
  "Cite 3 phobies courantes !",
  "Cite 3 choses qui agacent dans les transports !",
  "Cite 3 choses à ne pas dire à un enterrement !",
  "Cite 3 mauvaises habitudes au lit !",
  "Cite 3 choses qui font pleurer les gens !",
  "Cite 3 bruits agaçants au quotidien !",
  "Cite 3 choses qu'on trouve sous un lit !",
  "Cite 3 façons de se faire remarquer en public !",
  "Cite 3 choses impossibles à faire avec une seule main !",
  "Cite 3 super-pouvoirs qu'on aimerait tous avoir !",
  "Cite 3 mensonges que tout le monde dit !",
  "Cite 3 endroits bizarres où s'endormir !",
  "Cite 3 façons de perdre son temps sur Internet !",
  "Cite 3 choses qu'on oublie toujours d'acheter en faisant les courses !",
  "Cite 3 choses qui font peur la nuit !",
  "Cite 3 pires pizzas qui existent !",
  "Cite 3 trucs qu'on dit quand on se cogne l'orteil !",
  "Cite 3 excuses pour ne pas aller au sport !",
  "Cite 3 objets qu'on perd tout le temps chez soi !",
  "Cite 3 choses totalement inutiles mais satisfaisantes !"
];
// ==========================================
// 2. ÉCRAN DE CONFIGURATION DES JOUEURS
// ==========================================
class ChronoScreen extends StatefulWidget {
  const ChronoScreen({super.key});

  @override
  State<ChronoScreen> createState() => _ChronoScreenState();
}

class _ChronoScreenState extends State<ChronoScreen> {
  final List<String> _players = [];
  final TextEditingController _controller = TextEditingController();

  void _addPlayer() {
    if (_controller.text.trim().isNotEmpty) {
      setState(() {
        _players.add(_controller.text.trim());
        _controller.clear();
      });
    }
  }

  void _startGame() {
    if (_players.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Il faut au moins 2 joueurs pour lancer Le Chrono !'),
          backgroundColor: const Color(0xFFFF2A75),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChronoGameBoard(initialPlayers: _players),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text(
          '⏱️ Configuration Chrono 5s',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF13102B),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF00F0FF).withValues(alpha: 0.5)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: "Nom du joueur...",
                        hintStyle: TextStyle(color: Colors.white38),
                        border: InputBorder.none,
                      ),
                      onSubmitted: (_) => _addPlayer(),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: Color(0xFF00F0FF), size: 32),
                    onPressed: _addPlayer,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _players.isEmpty
                  ? Center(
                      child: Text(
                        'Ajoutez au moins 2 joueurs pour démarrer',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _players.length,
                      itemBuilder: (context, index) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF00F0FF),
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                              ),
                            ),
                            title: Text(
                              _players[index],
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, color: Color(0xFFFF2A75)),
                              onPressed: () => setState(() => _players.removeAt(index)),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00F0FF),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _startGame,
                child: const Text(
                  'LANCER LE CHRONO ⚡',
                  style: TextStyle(fontSize: 16, color: Colors.black, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 3. ÉCRAN PRINCIPAL DU JEU (GAME BOARD)
// ==========================================
class ChronoGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  const ChronoGameBoard({super.key, required this.initialPlayers});

  @override
  State<ChronoGameBoard> createState() => _ChronoGameBoardState();
}

class _ChronoGameBoardState extends State<ChronoGameBoard> {
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};

  int _currentPlayerIndex = 0;
  String _currentQuestion = "";
  int _secondsLeft = 5;
  Timer? _timer;
  bool _isTimerRunning = false;
  bool _timeOver = false;

  @override
  void initState() {
    super.initState();
    _players = List.from(widget.initialPlayers);
    for (var p in _players) {
      _sipsTracker[p] = 0;
    }
    _pickNewQuestion();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _pickNewQuestion() {
    _timer?.cancel();
    setState(() {
      _currentQuestion = chronoQuestions[Random().nextInt(chronoQuestions.length)];
      _secondsLeft = 5;
      _isTimerRunning = false;
      _timeOver = false;
    });
  }

  void _startTimer() {
    if (_isTimerRunning) return;
    setState(() {
      _secondsLeft = 5;
      _isTimerRunning = true;
      _timeOver = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft > 1) {
        setState(() {
          _secondsLeft--;
        });
      } else {
        _timer?.cancel();
        setState(() {
          _secondsLeft = 0;
          _isTimerRunning = false;
          _timeOver = true;
        });
        _onTimeOut();
      }
    });
  }

  void _onTimeOut() {
    String currentPlayer = _players[_currentPlayerIndex];
    _sipsTracker[currentPlayer] = (_sipsTracker[currentPlayer] ?? 0) + 3;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF13102B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          "💥 TROP TARD !",
          style: TextStyle(color: Color(0xFFFF2A75), fontSize: 22, fontWeight: FontWeight.bold),
        ),
        content: Text(
          "$currentPlayer n'a pas donné les 3 réponses à temps !\n\nSentence : $currentPlayer boit 3 gorgées ! 🍺",
          style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.4),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF2A75),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(context);
              _nextPlayer();
            },
            child: const Text(
              "SANTÉ 🍺",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          )
        ],
      ),
    );
  }

  void _onSuccess() {
    _timer?.cancel();
    String winner = _players[_currentPlayerIndex];
    int remainingSips = 3;
    Map<String, int> distribution = {for (var p in _players) p: 0};

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: const Color(0xFF13102B),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Column(
              children: [
                const Text(
                  "🎉 RÉUSSI !",
                  style: TextStyle(color: Color(0xFF10B981), fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  "$winner distribue 3 gorgées !",
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Gorgées à donner : $remainingSips 🍺',
                    style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _players.length,
                itemBuilder: (context, index) {
                  String player = _players[index];
                  int assigned = distribution[player]!;
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          player,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: player == winner ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline, color: Colors.white38),
                              onPressed: assigned > 0
                                  ? () {
                                      setDialogState(() {
                                        distribution[player] = assigned - 1;
                                        remainingSips++;
                                      });
                                    }
                                  : null,
                            ),
                            Text(
                              '$assigned',
                              style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline, color: Color(0xFF10B981)),
                              onPressed: remainingSips > 0
                                  ? () {
                                      setDialogState(() {
                                        distribution[player] = assigned + 1;
                                        remainingSips--;
                                      });
                                    }
                                  : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: remainingSips == 0 ? const Color(0xFF10B981) : Colors.grey.shade800,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: remainingSips == 0
                    ? () {
                        setState(() {
                          distribution.forEach((p, sips) {
                            _sipsTracker[p] = (_sipsTracker[p] ?? 0) + sips;
                          });
                        });
                        Navigator.pop(context);
                        _nextPlayer();
                      }
                    : null,
                child: const Text('C\'EST DISTRIBUÉ !', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _nextPlayer() {
    setState(() {
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
      _pickNewQuestion();
    });
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF13102B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('📜 Règles : Le Chrono 5s', style: TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "1. À ton tour, appuie sur 'LANCER LE CHRONO' et lis la question.",
                style: TextStyle(color: Colors.white70, height: 1.4),
              ),
              SizedBox(height: 8),
              Text(
                "2. Tu as exactement 5 SECONDES pour donner 3 réponses valides !",
                style: TextStyle(color: Colors.white70, height: 1.4),
              ),
              SizedBox(height: 8),
              Text(
                "3. Si tu réussis à temps ➔ Tu distribues 3 gorgées !",
                style: TextStyle(color: Color(0xFF10B981), height: 1.4, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                "4. Si le temps s'écoule ➔ Tu bois 3 gorgées !",
                style: TextStyle(color: Color(0xFFFF2A75), height: 1.4, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Compris !', style: TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  void _showLeaderboardDialog() {
    var sortedEntries = _sipsTracker.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF13102B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('🏆 Compteur de Gorgées', style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: sortedEntries.length,
            itemBuilder: (context, index) {
              var entry = sortedEntries[index];
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: index == 0 ? const Color(0xFFFFB800) : Colors.white10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${index + 1}. ${entry.key}",
                      style: TextStyle(color: Colors.white, fontWeight: index == 0 ? FontWeight.bold : FontWeight.normal),
                    ),
                    Text("${entry.value} 🍺", style: const TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold)),
                  ],
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer', style: TextStyle(color: Colors.white70)),
          )
        ],
      ),
    );
  }

  void _showAddPlayerDialog() {
    final TextEditingController newPlayerCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF13102B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('👤 Ajouter un joueur', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: newPlayerCtrl,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "Nom du nouveau joueur...",
            hintStyle: TextStyle(color: Colors.white38),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler', style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00F0FF),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              String name = newPlayerCtrl.text.trim();
              if (name.isNotEmpty && !_players.contains(name)) {
                setState(() {
                  _players.add(name);
                  _sipsTracker[name] = 0;
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Ajouter', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String currentPlayerName = _players[_currentPlayerIndex];
    String initial = currentPlayerName.isNotEmpty ? currentPlayerName[0].toUpperCase() : "?";

    Color timerColor = _timeOver
        ? const Color(0xFFFF2A75)
        : (_isTimerRunning ? const Color(0xFF00F0FF) : const Color(0xFFA855F7));

    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text(
          '⏱️ Le Chrono 5s',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded, color: Color(0xFF00F0FF)),
            tooltip: 'Règles du jeu',
            onPressed: _showRulesDialog,
          ),
          IconButton(
            icon: const Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF10B981)),
            tooltip: 'Ajouter un joueur',
            onPressed: _showAddPlayerDialog,
          ),
          IconButton(
            icon: const Icon(Icons.emoji_events_outlined, color: Color(0xFFFFB800)),
            tooltip: 'Classement Gorgées',
            onPressed: _showLeaderboardDialog,
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.white54),
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // BADGE JOUEUR ACTIF
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF13102B),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFF00F0FF).withValues(alpha: 0.5),
                  width: 1.2,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Color(0xFF00F0FF), Color(0xFFA855F7)],
                      ),
                    ),
                    child: Center(
                      child: Text(
                        initial,
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "JOUEUR EN CHRONO",
                          style: TextStyle(
                            color: const Color(0xFF00F0FF).withValues(alpha: 0.9),
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.1,
                          ),
                        ),
                        Text(
                          currentPlayerName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // CARTE QUESTION
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF13102B),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFA855F7).withValues(alpha: 0.5), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFA855F7).withValues(alpha: 0.15),
                    blurRadius: 20,
                  )
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFA855F7).withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      "3 RÉPONSES EN 5 SECONDES",
                      style: TextStyle(
                        color: Color(0xFFA855F7),
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _currentQuestion,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // CERCLE COMPTEUR NÉON
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: timerColor.withValues(alpha: 0.08),
                border: Border.all(color: timerColor, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: timerColor.withValues(alpha: 0.35),
                    blurRadius: 25,
                    spreadRadius: 2,
                  )
                ],
              ),
              child: Center(
                child: Text(
                  "$_secondsLeft",
                  style: TextStyle(
                    color: timerColor,
                    fontSize: 80,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // MESSAGE DE STATUT
            SizedBox(
              height: 30,
              child: Center(
                child: _timeOver
                    ? const Text(
                        "💥 TROP TARD ! Bois 3 gorgées !",
                        style: TextStyle(
                          color: Color(0xFFFF2A75),
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      )
                    : (_isTimerRunning
                        ? const Text(
                            "⚡ VITE, VITE, VITE !",
                            style: TextStyle(
                              color: Color(0xFF00F0FF),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          )
                        : Text(
                            "Appuie sur LANCER pour démarrer le décompte",
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 13),
                          )),
              ),
            ),

            const Spacer(),

            // BOUTONS D'ACTION (LANCER, RÉUSSI, ÉCHOUÉ)
            if (!_isTimerRunning) ...[
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00F0FF),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 6,
                  ),
                  onPressed: _startTimer,
                  child: const Text(
                    'LANCER LE CHRONO ⏱️',
                    style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF2A75),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: _onTimeOut,
                        child: const Text(
                          'ÉCHOUÉ 💥',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: _onSuccess,
                        child: const Text(
                          'RÉUSSI 🎉',
                          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}