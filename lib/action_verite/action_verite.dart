import 'dart:math';
import 'package:flutter/material.dart';

// ==========================================
// 1. MODÈLE DE DÉFI & BANQUE D'ACTIONS/VÉRITÉS
// ==========================================
class Challenge {
  final String text;
  final int penaltySips;

  Challenge({required this.text, required this.penaltySips});
}

final List<Challenge> truths = [
  // --- Classiques & Bizarres ---
  Challenge(text: "Quelle est la chose la plus embarrassante que tu as faite en public ?", penaltySips: 3),
  Challenge(text: "Quel est ton plus grand secret que personne autour de cette table ne connaît ?", penaltySips: 5),
  Challenge(text: "Si tu devais éliminer quelqu'un de cette pièce en premier en cas d'apocalypse, ce serait qui ?", penaltySips: 4),
  Challenge(text: "Quelle est l'habitude la plus bizarre que tu as quand tu es seul ?", penaltySips: 3),
  Challenge(text: "Quelle est la recherche la plus bizarre dans ton historique Internet ?", penaltySips: 4),
  Challenge(text: "As-tu déjà fait semblant de connaître quelqu'un dans la rue juste pour éviter une autre personne ?", penaltySips: 2),
  Challenge(text: "Quel est le plat le plus répugnant que tu aies cuisiné et quand même mangé ?", penaltySips: 3),
  Challenge(text: "Quelle est la peur la plus stupide ou irrationnelle que tu as ?", penaltySips: 2),
  Challenge(text: "As-tu déjà volé quelque chose (même un petit truc sans importance) ?", penaltySips: 4),
  Challenge(text: "Quelle est la plus grande honte que tu aies payée au travail ou à l'école ?", penaltySips: 3),
  Challenge(text: "Combien de jours d'affilée es-tu déjà resté sans te laver ?", penaltySips: 4),
  Challenge(text: "As-tu déjà fait pipi dans une piscine ou sous la douche en étant adulte ?", penaltySips: 2),

  // --- Relations & Amour ---
  Challenge(text: "Quelle a été ta pire expérience de rendez-vous amoureux ?", penaltySips: 3),
  Challenge(text: "Quel est le joueur ici présent que tu trouves le plus charmant ?", penaltySips: 4),
  Challenge(text: "Quelle est la dernière personne avec qui tu as flirté en message ?", penaltySips: 3),
  Challenge(text: "Quel est ton plus grand regret dans une relation passée ?", penaltySips: 4),
  Challenge(text: "As-tu déjà avoué tes sentiments à quelqu'un juste parce que tu étais bourré ?", penaltySips: 3),
  Challenge(text: "Qui autour de cette table serait le pire coup d'un soir selon toi ?", penaltySips: 5),
  Challenge(text: "Es-tu déjà tombé amoureux du partenaire d'un de tes amis ?", penaltySips: 5),
  Challenge(text: "As-tu déjà stalké un ex pendant plus de 30 minutes d'affilée ?", penaltySips: 3),
  Challenge(text: "As-tu déjà ghosté quelqu'un au lieu de lui dire la vérité ?", penaltySips: 3),
  Challenge(text: "Quelle est la raison la plus ridicule pour laquelle tu as rompu ou recalé quelqu'un ?", penaltySips: 3),
  Challenge(text: "As-tu déjà embrassé la même nuit deux personnes différentes ?", penaltySips: 4),
  Challenge(text: "Quelle est la pire disquette que tu as sortie pour séduire quelqu'un ?", penaltySips: 3),

  // --- Soirées & Mensonges ---
  Challenge(text: "Quel est le plus gros mensonge que tu as dit à tes parents ?", penaltySips: 4),
  Challenge(text: "As-tu déjà triché à un examen ou lors d'un jeu de société ?", penaltySips: 2),
  Challenge(text: "As-tu déjà prétendu être malade pour esquiver une soirée avec les gens ici ?", penaltySips: 4),
  Challenge(text: "Quelle est la pire cuite de ta vie et qu'as-tu fait ce soir-là ?", penaltySips: 4),
  Challenge(text: "As-tu déjà cassé un objet chez un ami sans jamais lui avouer que c'était toi ?", penaltySips: 4),
  Challenge(text: "Quel est le plus gros mensonge sur ton CV ou lors d'un entretien d'embauche ?", penaltySips: 3),
  Challenge(text: "As-tu déjà bavé sur quelqu'un en dormant ?", penaltySips: 2),
  Challenge(text: "Quelle est la pire chose que tu aies dite sur quelqu'un dans cette pièce derrière son dos ?", penaltySips: 5),
  Challenge(text: "As-tu déjà envoyé un message compromettant à la mauvaise personne ?", penaltySips: 4),
  Challenge(text: "Quel est ton plaisir coupable le plus honteux (musique, film, télé-réalité) ?", penaltySips: 2),
// --- Secrets & Bizarreries ---
  Challenge(text: "Quelle est la théorie du complot la plus folle à laquelle tu crois secrètement ?", penaltySips: 3),
  Challenge(text: "Quelle est la chose la plus dégoûtante que tu aies faite quand personne ne regardait ?", penaltySips: 4),
  Challenge(text: "As-tu déjà parlé tout seul dans ton miroir comme si tu étais dans une interview ?", penaltySips: 2),
  Challenge(text: "Quel est l'achat le plus inutile et stupide que tu aies fait de ta vie ?", penaltySips: 3),
  Challenge(text: "Quelle est la pire odeur que tu aimes secrètement respirer ?", penaltySips: 3),
  Challenge(text: "As-tu déjà prétendu ne pas voir quelqu'un dans la rue pour ne pas avoir à lui dire bonjour ?", penaltySips: 2),
  Challenge(text: "Quel est le mensonge le plus absurde que tu as fait croire à un enfant ?", penaltySips: 2),
  Challenge(text: "As-tu déjà fouillé dans la pharmacie ou les placards de quelqu'un chez qui tu étais invité ?", penaltySips: 4),
  Challenge(text: "Quelle est la chose la plus ridicule qui t'a fait pleurer récemment ?", penaltySips: 2),
  Challenge(text: "As-tu déjà mangé de la nourriture tombée par terre après plus de 5 secondes ?", penaltySips: 2),
  Challenge(text: "Quelle est la pire superstition que tu respectes vraiment ?", penaltySips: 2),
  Challenge(text: "As-tu déjà fait semblant de comprendre une blague alors que tu n'avais rien compris ?", penaltySips: 2),
  Challenge(text: "Quel est le rêve le plus étrange ou perturbant dont tu te souviennes ?", penaltySips: 3),
  Challenge(text: "Quelle est la pire excuse que tu aies donnée pour annuler un plan à la dernière minute ?", penaltySips: 3),
  Challenge(text: "As-tu déjà failli mettre le feu à ta cuisine ou à ta maison ?", penaltySips: 3),
  Challenge(text: "Si tu devais changer de prénom, quel prénom ridicule choisirais-tu ?", penaltySips: 2),

  // --- Relations & Drague ---
  Challenge(text: "Quelle est la pire tenue que tu aies portée pour essayer d'impressionner quelqu'un ?", penaltySips: 3),
  Challenge(text: "As-tu déjà stalké les réseaux sociaux de l'ex de ton partenaire actuel ?", penaltySips: 4),
  Challenge(text: "Quel est le plus grand red flag chez quelqu'un que tu as ignoré par amour ou attirance ?", penaltySips: 3),
  Challenge(text: "As-tu déjà envoyé un message à ton ex juste parce que tu t'ennuyais ?", penaltySips: 4),
  Challenge(text: "Qui dans ce groupe penses-tu être le plus mauvais en drague ?", penaltySips: 4),
  Challenge(text: "As-tu déjà menti sur tes compétences au lit ?", penaltySips: 5),
  Challenge(text: "Quel est le pire endroit où tu aies jamais embrassé quelqu'un ?", penaltySips: 3),
  Challenge(text: "As-tu déjà eu un crush sur le/la prof de tes cours ?", penaltySips: 2),
  Challenge(text: "Quelle est la chose la plus gênante que tes parents t'ont surpris en train de faire ?", penaltySips: 5),
  Challenge(text: "As-tu déjà gardé un vêtement d'un(e) ex après la rupture ?", penaltySips: 3),
  Challenge(text: "Quelle est la pire phrase d'accroche qu'on t'a sortie sur une appli de rencontre ?", penaltySips: 2),
  Challenge(text: "As-tu déjà prétendu aimer une musique ou un film juste pour plaire à un crush ?", penaltySips: 3),
  Challenge(text: "Si tu devais sortir avec un personnage de dessin animé, ce serait qui ?", penaltySips: 3),
  Challenge(text: "As-tu déjà trompé quelqu'un ou aidé quelqu'un à tromper son partenaire ?", penaltySips: 5),
  Challenge(text: "Quel est le surnom le plus ridicule qu'on t'ait donné dans une relation ?", penaltySips: 2),
  Challenge(text: "As-tu déjà flirté avec quelqu'un juste pour obtenir un service ou un verre gratuit ?", penaltySips: 3),

  // --- Soirées & Ambiance ---
  Challenge(text: "Quelle est la chose la plus folle que tu aies faite sous l'effet de l'alcool ?", penaltySips: 4),
  Challenge(text: "As-tu déjà vomi dans un endroit totalement inapproprié en soirée ?", penaltySips: 4),
  Challenge(text: "Qui autour de la table penses-tu être le plus susceptible de finir en prison un jour ?", penaltySips: 4),
  Challenge(text: "As-tu déjà fait semblant d'être bourré pour justifier un comportement débile ?", penaltySips: 3),
  Challenge(text: "Quel joueur ici présent met le plus de temps à répondre aux messages ?", penaltySips: 2),
  Challenge(text: "As-tu déjà squatté une soirée où tu n'étais absolument pas invité ?", penaltySips: 3),
  Challenge(text: "Quelle est la pire chanson que tu connaisses par cœur du début à la fin ?", penaltySips: 2),
  Challenge(text: "As-tu déjà menti sur ton âge pour entrer quelque part ou plaire à quelqu'un ?", penaltySips: 3),
  Challenge(text: "Si tu devais échanger ta vie avec un des joueurs ici pour une semaine, ce serait qui ?", penaltySips: 3),
  Challenge(text: "As-tu déjà perdu une somme d'argent importante au jeu ou dans une bêtise ?", penaltySips: 3),
  Challenge(text: "Quel est le pire cadeau qu'on t'ait jamais offert et que tu as fait semblant d'aimer ?", penaltySips: 3),
  Challenge(text: "As-tu déjà dit 'je t'aime' sans le penser vraiment ?", penaltySips: 5),
  Challenge(text: "Quelle est ta plus grande insécurité physique que tu essaies de cacher ?", penaltySips: 4),
  Challenge(text: "As-tu déjà critiqué la nourriture de quelqu'un chez qui tu étais invité à manger ?", penaltySips: 3),
  Challenge(text: "Quel est le travail de tes rêves que tu sais que tu n'auras jamais ?", penaltySips: 2),
  Challenge(text: "Si tu gagnais au loto demain, quelle est la première chose inutile que tu achèterais ?", penaltySips: 2),
  Challenge(text: "As-tu déjà failli te faire arrêter par la police ?", penaltySips: 4),
  Challenge(text: "Quel joueur ici a la pire garde-robe selon toi ?", penaltySips: 4),
];

final List<Challenge> dares = [
  // --- Physiques & Ridicules ---
  Challenge(text: "Fais ta meilleure imitation d'une poule qui pond un œuf pendant 30 secondes.", penaltySips: 3),
  Challenge(text: "Parle avec un accent étranger au choix jusqu'à ton prochain tour.", penaltySips: 3),
  Challenge(text: "Danse le air-guitar de toutes tes forces sur une chanson imaginaire pendant 20s.", penaltySips: 2),
  Challenge(text: "Fais 10 pompes ou 15 squats en comptant très fort.", penaltySips: 3),
  Challenge(text: "Laisse quelqu'un te coiffer de la façon la plus ridicule possible.", penaltySips: 4),
  Challenge(text: "Fais une démonstration de pole dance imaginaire avec un balai ou une chaise.", penaltySips: 3),
  Challenge(text: "Reste en position de planche pendant 45 secondes sans parler.", penaltySips: 3),
  Challenge(text: "Imite un présentateur de journal télévisé qui annonce la fin du monde.", penaltySips: 3),
  Challenge(text: "Mets un glaçon dans ton t-shirt et laisse-le fondre sans le toucher.", penaltySips: 4),
  Challenge(text: "Marche comme un crabe d'un bout à l'autre de la pièce.", penaltySips: 2),
  Challenge(text: "Fais un relooking express à ton voisin de gauche avec des objets du salon.", penaltySips: 3),

  // --- Interactions & Téléphone ---
  Challenge(text: "Laisse la personne à ta droite envoyer un message écrit par elle à l'un de tes contacts.", penaltySips: 5),
  Challenge(text: "Fais une déclaration d'amour théâtrale au joueur de ton choix.", penaltySips: 3),
  Challenge(text: "Chuchote un secret totalement absurde à l'oreille de la personne à ta gauche.", penaltySips: 2),
  Challenge(text: "Envoie un vocal en train de chanter la Reine des Neiges à ton 5ème contact WhatsApp.", penaltySips: 5),
  Challenge(text: "Laisse un joueur regarder les 3 dernières photos de ta galerie sans te défendre.", penaltySips: 4),
  Challenge(text: "Fixe les yeux de la personne en face de toi pendant 1 minute sans ciller ni rire.", penaltySips: 3),
  Challenge(text: "Demande en mariage l'un des joueurs comme si ta vie en dépendait.", penaltySips: 3),
  Challenge(text: "Laisse le groupe publier une story absurde sur ton compte Instagram/Snapchat.", penaltySips: 5),
  Challenge(text: "Appelle un fast-food ou un commerce et demande-leur s'ils livrent sur la Lune.", penaltySips: 4),

  // --- Boisson & Gustatif ---
  Challenge(text: "Bois 2 gorgées sans utiliser tes mains.", penaltySips: 3),
  Challenge(text: "Mange une cuillère de condiment fort ou de sauce au choix du groupe.", penaltySips: 4),
  Challenge(text: "Bois un cul-sec préparé en mélangeant deux boissons au choix des autres.", penaltySips: 5),
  Challenge(text: "Croque dans un oignon cru ou un citron sans faire de grimace.", penaltySips: 4),
  Challenge(text: "Garde une gorgée de ta boisson dans la bouche jusqu'à ton prochain tour.", penaltySips: 3),
  Challenge(text: "Nourris le joueur à ta droite avec une cuillère les yeux bandés.", penaltySips: 3),
  // --- Physiques & Mimes ---
  Challenge(text: "Fais 20 Jumping Jacks en criant 'Je suis une étoile filante !' à chaque saut.", penaltySips: 3),
  Challenge(text: "Imite le bruit et la démarche d'un dinosaure T-Rex en colère pendant 30 secondes.", penaltySips: 3),
  Challenge(text: "Fais le pont ou touche tes pieds sans plier les genoux pendant 20 secondes.", penaltySips: 2),
  Challenge(text: "Fais une démonstration de marche de mannequin Haute Couture dans toute la pièce.", penaltySips: 3),
  Challenge(text: "Mime une scène d'accouchement dramatique sans parler.", penaltySips: 4),
  Challenge(text: "Tourne 10 fois sur toi-même puis essaie de marcher droit sur 3 mètres.", penaltySips: 3),
  Challenge(text: "Reste immobile comme une statue de cire pendant 2 tours complets.", penaltySips: 4),
  Challenge(text: "Fais semblant d'être un rocher pendant 45 secondes sur le sol.", penaltySips: 2),
  Challenge(text: "Imite le miaulement d'un chat qui veut à manger jusqu'à ce que quelqu'un te caresse la tête.", penaltySips: 3),
  Challenge(text: "Mime un combat au sabre laser épique avec un ennemi invisible.", penaltySips: 2),
  Challenge(text: "Fais une série de 10 abdominaux en chantant l'hymne national ou une chanson connue.", penaltySips: 3),
  Challenge(text: "Rentre ton t-shirt dans ton pantalon et remonte ton pantalon au maximum jusqu'au prochain tour.", penaltySips: 3),
  Challenge(text: "Fais de l'air-drum sur un solo de batterie imaginaire pendant 30 secondes.", penaltySips: 2),
  Challenge(text: "Essaie de lécher ton propre coude ou ton nez pendant 20 secondes.", penaltySips: 2),
  Challenge(text: "Marche à quatre pattes et aboie si quelqu'un te parle jusqu'à ton prochain tour.", penaltySips: 4),
  Challenge(text: "Fais une simulation de chute dramatique d'escalier au milieu du salon.", penaltySips: 3),

  // --- Téléphone & Réseaux ---
  Challenge(text: "Mets ta photo de profil WhatsApp ou Insta avec une grimace atroce pendant 1 heure.", penaltySips: 5),
  Challenge(text: "Envoie 'Je sais ce que tu as fait' au 3ème contact de ta liste de messages.", penaltySips: 5),
  Challenge(text: "Lis à haute voix la toute dernière note enregistrée sur ton téléphone.", penaltySips: 3),
  Challenge(text: "Laisse un joueur envoyer une émote '❤️' sous la dernière photo du crush de ton choix.", penaltySips: 5),
  Challenge(text: "Appelle un ami et chante-lui 'Joyeux Anniversaire' sans rien expliquer puis raccroche.", penaltySips: 4),
  Challenge(text: "Montre à tout le monde le temps d'écran quotidien sur ton téléphone.", penaltySips: 3),
  Challenge(text: "Publie un statut Facebook ou Insta qui dit 'Je vends ma collection de chaussettes usées, MP'.", penaltySips: 5),
  Challenge(text: "Laisse la personne à ta gauche choisir le fond d'écran de ton téléphone.", penaltySips: 3),
  Challenge(text: "Envoie un vocal où tu imites le bruit d'un hélicoptère à ton groupe de famille.", penaltySips: 5),
  Challenge(text: "Lis avec un ton dramatique le dernier mail d'un professeur ou d'un patron dans ta boîte mail.", penaltySips: 3),

  // --- Interactions & Ridicule ---
  Challenge(text: "Parle en rimes jusqu'à ton prochain tour sous peine de boire 1 gorgée par faute.", penaltySips: 4),
  Challenge(text: "Fais un massage des épaules de 1 minute à la personne à ta droite.", penaltySips: 2),
  Challenge(text: "Mets tes chaussettes sur tes mains jusqu'à la fin de la partie.", penaltySips: 3),
  Challenge(text: "Laisse un joueur te faire un tatouage au stylo sur le bras ou le visage.", penaltySips: 4),
  Challenge(text: "Fais le service des verres de tout le monde en t'inclinant et en disant 'Oui Mon Seigneur/Ma Dame'.", penaltySips: 3),
  Challenge(text: "Demande la permission de parler à la personne en face de toi jusqu'à ton prochain tour.", penaltySips: 3),
  Challenge(text: "Fais un discours d'adieu émouvant comme si tu partais pour une mission sur Mars.", penaltySips: 3),
  Challenge(text: "Parle en chuchotant comme si tu étais recherché par le FBI pendant 2 tours.", penaltySips: 3),
  Challenge(text: "Mets tes vêtements à l'envers (devant-derrière) jusqu'au prochain tour.", penaltySips: 3),
  Challenge(text: "Lèche la joue de la personne située à ta gauche.", penaltySips: 4),
  Challenge(text: "Fais un compliment très spécifique et exagéré à chaque joueur autour de la table.", penaltySips: 2),
  Challenge(text: "Comporte-toi comme un majordome anglais très classe pendant 3 minutes.", penaltySips: 3),
  Challenge(text: "Laisse le groupe te donner un nouveau prénom que tu dois utiliser toute la soirée.", penaltySips: 3),
  Challenge(text: "Assieds-toi par terre sous la table jusqu'à ton prochain tour.", penaltySips: 3),

  // --- Boisson & Nourriture ---
  Challenge(text: "Bois une gorgée du verre de la personne à ta droite.", penaltySips: 3),
  Challenge(text: "Assaisonne ton verre avec une pincée de sel ou de poivre et bois une gorgée.", penaltySips: 4),
  Challenge(text: "Garde un glaçon dans ta bouche jusqu'à ce qu'il fonde complètement.", penaltySips: 3),
  Challenge(text: "Mange une chips ou un gâteau apéro posé sur le front d'un autre joueur sans les mains.", penaltySips: 4),
  Challenge(text: "Fais un shot d'eau vinaigrée ou de jus de citron pur.", penaltySips: 4),
  Challenge(text: "Bois 3 gorgées en faisant des bruits de déglutition très forts.", penaltySips: 2),
  Challenge(text: "Laisse quelqu'un te donner à boire comme si tu étais un bébé.", penaltySips: 3),
  Challenge(text: "Fais un toast poétique de 30 secondes en l'honneur de la boisson que tu bois.", penaltySips: 2),
  Challenge(text: "Mange un morceau d'aliment choisi par les autres en gardant les yeux fermés.", penaltySips: 3),
  Challenge(text: "Mélange ton verre avec celui de ton voisin et bois 2 gorgées.", penaltySips: 4),
];

// ==========================================
// 2. ÉCRAN DE CONFIGURATION DES JOUEURS
// ==========================================
class TruthOrDareSetupScreen extends StatefulWidget {
  const TruthOrDareSetupScreen({super.key});

  @override
  State<TruthOrDareSetupScreen> createState() => _TruthOrDareSetupScreenState();
}

class _TruthOrDareSetupScreenState extends State<TruthOrDareSetupScreen> {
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
          content: const Text('Il faut au moins 2 joueurs pour jouer à Action ou Vérité !'),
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
        builder: (context) => TruthOrDareGameBoard(initialPlayers: _players),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text(
          '🔥 Configuration Action / Vérité',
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
                border: Border.all(color: const Color(0xFFFF2A75).withValues(alpha: 0.5)),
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
                    icon: const Icon(Icons.add_circle, color: Color(0xFFFF2A75), size: 32),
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
                        'Ajoutez au moins 2 joueurs pour démarrer la soirée',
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
                              backgroundColor: const Color(0xFFFF2A75),
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
                  backgroundColor: const Color(0xFFFF2A75),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _startGame,
                child: const Text(
                  'COMMENCER LA PARTIE 🔥',
                  style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w900),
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
class TruthOrDareGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  const TruthOrDareGameBoard({super.key, required this.initialPlayers});

  @override
  State<TruthOrDareGameBoard> createState() => _TruthOrDareGameBoardState();
}

class _TruthOrDareGameBoardState extends State<TruthOrDareGameBoard> {
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};

  int _currentPlayerIndex = 0;
  String _currentChallengeText = "Choisis ton destin...";
  String _currentType = "";
  int _currentPenalty = 0;
  bool _hasChosen = false;

  @override
  void initState() {
    super.initState();
    _players = List.from(widget.initialPlayers);
    for (var p in _players) {
      _sipsTracker[p] = 0;
    }
    _resetTurn();
  }

  void _resetTurn() {
    setState(() {
      _currentChallengeText = "Choisis ton destin...";
      _currentType = "";
      _currentPenalty = 0;
      _hasChosen = false;
    });
  }

  void _nextPlayer() {
    setState(() {
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
      _resetTurn();
    });
  }

  void _selectTruth() {
    final challenge = truths[Random().nextInt(truths.length)];
    setState(() {
      _currentType = "VÉRITÉ";
      _currentChallengeText = challenge.text;
      _currentPenalty = challenge.penaltySips;
      _hasChosen = true;
    });
  }

  void _selectDare() {
    final challenge = dares[Random().nextInt(dares.length)];
    setState(() {
      _currentType = "ACTION";
      _currentChallengeText = challenge.text;
      _currentPenalty = challenge.penaltySips;
      _hasChosen = true;
    });
  }

  void _onChallengeSuccess() {
    _nextPlayer();
  }

  void _onChallengeRefused() {
    String player = _players[_currentPlayerIndex];
    _sipsTracker[player] = (_sipsTracker[player] ?? 0) + _currentPenalty;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF13102B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          "💥 REFUS / ÉCHEC !",
          style: TextStyle(color: Color(0xFFFF2A75), fontSize: 22, fontWeight: FontWeight.bold),
        ),
        content: Text(
          "$player a refusé de répondre ou d'exécuter le défi !\n\nSentence : $player boit $_currentPenalty gorgée(s) ! 🍺",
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

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF13102B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('📜 Règles : Action ou Vérité', style: TextStyle(color: Color(0xFFFF2A75), fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "1. À chaque tour, le joueur actif choisit entre ACTION 🔥 et VÉRITÉ 🤫.",
                style: TextStyle(color: Colors.white70, height: 1.4),
              ),
              SizedBox(height: 8),
              Text(
                "2. Si le joueur répond franchement ou réussit l'action ➔ Il passe son tour sans boire ! 🎉",
                style: TextStyle(color: Color(0xFF10B981), height: 1.4, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                "3. Si le joueur refuse ou échoue ➔ Il doit boire le nombre de gorgées indiquées ! 💥",
                style: TextStyle(color: Color(0xFFFF2A75), height: 1.4, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Compris !', style: TextStyle(color: Color(0xFFFF2A75), fontWeight: FontWeight.bold)),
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
                    Text("${entry.value} 🍺", style: const TextStyle(color: Color(0xFFFF2A75), fontWeight: FontWeight.bold)),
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
              backgroundColor: const Color(0xFFFF2A75),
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
            child: const Text('Ajouter', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Color typeColor = _currentType == "ACTION"
        ? const Color(0xFFFF2A75)
        : (_currentType == "VÉRITÉ" ? const Color(0xFF00F0FF) : const Color(0xFFA855F7));

    String currentPlayerName = _players[_currentPlayerIndex];
    String initial = currentPlayerName.isNotEmpty ? currentPlayerName[0].toUpperCase() : "?";

    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text(
          '🔥 Action ou Vérité',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded, color: Color(0xFFFF2A75)),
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
                  color: typeColor.withValues(alpha: 0.6),
                  width: 1.2,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [typeColor, const Color(0xFFFF7A00)],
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
                          "C'EST AU TOUR DE",
                          style: TextStyle(
                            color: typeColor.withValues(alpha: 0.9),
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
            const SizedBox(height: 20),

            // CARTE DE DÉFI / VÉRITÉ
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF13102B),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: typeColor.withValues(alpha: 0.6), width: 1.8),
                  boxShadow: [
                    BoxShadow(
                      color: typeColor.withValues(alpha: 0.2),
                      blurRadius: 25,
                      spreadRadius: 1,
                    )
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_currentType.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: typeColor.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: typeColor, width: 1.2),
                        ),
                        child: Text(
                          _currentType,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: typeColor,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    Text(
                      _currentChallengeText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        height: 1.4,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (_currentPenalty > 0) ...[
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFB800).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFFB800), width: 1),
                        ),
                        child: Text(
                          "🍺 Pénalité en cas de refus : $_currentPenalty gorgée(s)",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFFFB800),
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ]
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // BOUTONS D'ACTION
            if (!_hasChosen) ...[
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00F0FF),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 6,
                        ),
                        onPressed: _selectTruth,
                        child: const Text(
                          'VÉRITÉ 🤫',
                          style: TextStyle(fontSize: 16, color: Colors.black, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF2A75),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 6,
                        ),
                        onPressed: _selectDare,
                        child: const Text(
                          'ACTION 🔥',
                          style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                  ),
                ],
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
                        onPressed: _onChallengeRefused,
                        child: const Text(
                          'REFUSÉ 💥',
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
                        onPressed: _onChallengeSuccess,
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