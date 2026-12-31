import 'package:material_ui/material_ui.dart';
import 'season_theme.dart';

class GameRuleLine {
  final String text;
  final Color? color;
  final bool bold;

  const GameRuleLine(this.text, {this.color, this.bold = false});
}

class GameRules {
  static const Map<String, List<GameRuleLine>> byKey = {
    'action_verite': [
      GameRuleLine('À tour de rôle, chaque joueur choisit entre :'),
      GameRuleLine('• VÉRITÉ : répondre honnêtement à une question sans filtre.', color: Color(0xFF38BDF8), bold: true),
      GameRuleLine('• ACTION : réaliser un défi devant tout le monde.', color: Color(0xFFFF5722), bold: true),
      GameRuleLine('Refuser un défi ou mentir ? C’est la pénalité immédiate !', color: Color(0xFFFFB800), bold: true),
    ],
    'tu_preferes': [
      GameRuleLine('1. À chaque tour, le joueur actif lit le dilemme.'),
      GameRuleLine('2. Tout le monde vote en même temps (Option A ou Option B).'),
      GameRuleLine('3. La MINORITÉ boit le nombre de gorgées indiquées !', color: Color(0xFFFF2A75), bold: true),
      GameRuleLine('4. Égalité parfaite : tout le monde boit 1 gorgée !', color: Color(0xFFFFB800), bold: true),
    ],
    'chrono': [
      GameRuleLine('1. Un thème s’affiche et le chrono de 5 secondes démarre.'),
      GameRuleLine('2. Le joueur désigné doit citer 3 réponses valables avant la fin du temps.'),
      GameRuleLine('3. Trop lent ou réponse refusée ? C’est perdu !', color: Color(0xFFFF2A75), bold: true),
    ],
    'undercover': [
      GameRuleLine('Chaque joueur reçoit secrètement un mot sur le téléphone.'),
      GameRuleLine('• Les Civils ont tous le même mot.', color: Color(0xFF10B981), bold: true),
      GameRuleLine('• L’Undercover a un mot très proche.', color: Color(0xFFFF2A75), bold: true),
      GameRuleLine('• Donnez un indice (1 seul mot) à tour de rôle sans être trop évident.'),
      GameRuleLine('• Votez pour éliminer le suspect jusqu’à démasquer l’imposteur !', color: Color(0xFFFFB800), bold: true),
    ],
    'defi_ou_lautre': [
      GameRuleLine('1. À chaque tour, un premier défi est proposé visiblement.'),
      GameRuleLine('2. Accepte CE DÉFI 🔥 ou tente L’AUTRE DÉFI 🎭 (mystère, souvent plus corsé).'),
      GameRuleLine('3. Réussi ➔ Tu distribues les gorgées en jeu ! 🎉', color: Color(0xFF10B981), bold: true),
      GameRuleLine('4. Échoué / Refusé ➔ Tu bois les gorgées indiquées ! 💥', color: Color(0xFFFF2A75), bold: true),
    ],
    'tremie': [
      GameRuleLine('• 🎲 Double : Distribue la valeur du dé (ex : Double 4 = 4 gorgées) à qui tu veux et rejoue !'),
      GameRuleLine('• 🚨 1 et 2 : Tu deviens la TRÉMIE. Si tu l’es déjà, tu restes coincé !', color: Color(0xFFFF2A75), bold: true),
      GameRuleLine('• 💥 Le 3 : Chaque 3 fait boire 1 gorgée à la Trémie en cours et te fait rejouer !', color: Color(0xFFFFB800), bold: true),
      GameRuleLine('• 🔒 Libération : Chaque tour passé sans faire 1 et 2 réduit tes tours de Trémie accumulés de 1.'),
    ],
    'bizkit': [
      GameRuleLine('Lancez les 2 dés à tour de rôle et appliquez la règle affichée.'),
      GameRuleLine('• Total 7 : tout le monde lève le bras en criant « Bizkit ! », le dernier boit.', color: Color(0xFFFFB800), bold: true),
      GameRuleLine('• Doubles : distribuez des gorgées ou inventez une règle.'),
      GameRuleLine('• Un 3 vous désigne comme le Bizkit.', color: Color(0xFFFF2A75), bold: true),
    ],
    'pyramide': [
      GameRuleLine('Chaque joueur mémorise ses 4 cartes face cachée.'),
      GameRuleLine('• Une pyramide est retournée étage par étage.'),
      GameRuleLine('• Même valeur (ou bluff) : distribuez les gorgées de l’étage !', color: Color(0xFF10B981), bold: true),
      GameRuleLine('• « Menteur ! » : celui qui a tort boit le double.', color: Color(0xFFFF2A75), bold: true),
    ],
    'quitte_ou_double': [
      GameRuleLine('Tentez de faire grimper votre cagnotte de gorgées.'),
      GameRuleLine('• Sécurisez pour distribuer vos gorgées.', color: Color(0xFF10B981), bold: true),
      GameRuleLine('• Ou tentez le « Quitte ou Double » : ça double… ou vous buvez tout !', color: Color(0xFFFF2A75), bold: true),
    ],
    'autoroute': [
      GameRuleLine('Traversez une ligne droite de 7 cartes face cachée.'),
      GameRuleLine('• Devinez si la prochaine carte est Plus Haute ou Plus Basse.'),
      GameRuleLine('• Une erreur = crash ! Vous buvez les cartes parcourues et repartez de zéro.', color: Color(0xFFFF2A75), bold: true),
    ],
    'cercle_maudit': [
      GameRuleLine('22 cartes sont disposées en cercle. Touche la zone où tu veux lancer ton jeton !'),
      GameRuleLine('• 2 à 5 : tu bois le nombre de gorgées indiqué'),
      GameRuleLine('• 6 à 8 : tu distribues le nombre de gorgées', color: Color(0xFF10B981), bold: true),
      GameRuleLine('• 9 : le joueur d’avant boit 2 gorgées'),
      GameRuleLine('• 10 : tu bois et tu rejoues'),
      GameRuleLine('• Valet : le joueur d’après boit 2 gorgées'),
      GameRuleLine('• Dame : tout le monde boit', color: Color(0xFFFFB800), bold: true),
      GameRuleLine('• Roi : invente une règle'),
      GameRuleLine('• As : cul sec !', color: Color(0xFFFF2A75), bold: true),
      GameRuleLine('• Aucune carte touchée : tu bois 1 gorgée !'),
    ],
    'dealer': [
      GameRuleLine('Un joueur est le Dealer et tire une carte secrète.'),
      GameRuleLine('• Chaque joueur a 2 essais (indication Plus ou Moins après le 1er).'),
      GameRuleLine('• Trouvé au 1er essai : le Dealer boit 5 gorgées. Au 2e : 3 gorgées.', color: Color(0xFF10B981), bold: true),
      GameRuleLine('• Raté : tu bois la différence avec la vraie carte.', color: Color(0xFFFF2A75), bold: true),
      GameRuleLine('• Après 3 échecs d’affilée, le Dealer passe la main !'),
    ],
    'paroles': [
      GameRuleLine('Le début d’une chanson culte s’affiche à l’écran.'),
      GameRuleLine('• Chante la suite exacte de mémoire.'),
      GameRuleLine('• Appuie sur « Révéler les paroles » pour vérifier.'),
      GameRuleLine('• Erreur ou trou de mémoire : bois le nombre de gorgées indiqué !', color: Color(0xFFFF2A75), bold: true),
    ],
    'blind_test': [
      GameRuleLine('Formez deux équipes (A et B) ou jouez en individuel.'),
      GameRuleLine('• Un extrait musical se lance : soyez les plus rapides à trouver le titre ou l’artiste.'),
      GameRuleLine('• L’équipe qui perd la manche boit 3 gorgées !', color: Color(0xFFFF2A75), bold: true),
    ],
    'kinito': [
      GameRuleLine('Ordre : 21 (Kinito) > Doubles (66 à 11) > 65 à 31', color: Color(0xFFFFB800), bold: true),
      GameRuleLine('• Maintiens appuyé sur le gobelet et secoue-le (ou secoue le téléphone).'),
      GameRuleLine('• Clique sur le gobelet pour révéler tes dés en secret.'),
      GameRuleLine('• Annonce ton score (vérité ou bluff). Le perdant boit et relance !'),
      GameRuleLine('• 31 : relance • 41 : +1 gorgée • 51 : tous + sens inversé • 61 : gorgées x2'),
      GameRuleLine('• Doubles : la valeur du dé en gorgées !'),
      GameRuleLine('• 21 (Kinito) : CUL SEC ! 3 essais si tu crois, 1 seul si tu regardes.', color: Color(0xFFFF2A75), bold: true),
    ],
    'roulette': [
      GameRuleLine('1. Appuie sur la roue (ou sur le bouton) pour la faire tourner.'),
      GameRuleLine('2. Applique immédiatement la malédiction tirée au sort !'),
      GameRuleLine('• Gages, distributions, duels PFC ou immunité.', color: Color(0xFF10B981), bold: true),
      GameRuleLine('• Si tu tombes sur « CUL SEC ! », c’est 5 grosses gorgées ou cul sec !', color: Color(0xFFFF2A75), bold: true),
    ],
    'bombe': [
      GameRuleLine('1. Lance la bombe : un thème s’affiche à l’écran.'),
      GameRuleLine('2. Cite une réponse valable puis passe vite le téléphone à ton voisin.'),
      GameRuleLine('• Le chrono est caché (entre 8 et 25s) et les vibrations s’accélèrent.', color: Color(0xFFFFB800), bold: true),
      GameRuleLine('• BOUM ! Celui qui tient le téléphone quand ça explose boit 4 gorgées !', color: Color(0xFFFF2A75), bold: true),
    ],
    'tribunal': [
      GameRuleLine('1. Lisez le chef d’accusation et désignez le joueur concerné.'),
      GameRuleLine('2. Lancez le chrono : l’accusé(e) a 20 secondes pour plaider sa cause.'),
      GameRuleLine('3. Le reste du groupe vote pour le verdict :'),
      GameRuleLine('• COUPABLE : l’accusé(e) boit 4 gorgées !', color: Color(0xFFFF2A75), bold: true),
      GameRuleLine('• INNOCENT : tout le jury boit 2 gorgées pour fausse accusation !', color: Color(0xFF10B981), bold: true),
    ],
  };

  /// Affiche les règles dans une pop-up (utilisable dans tous les jeux)
  static void showDialogFor(
    BuildContext context, {
    required String gameKey,
    required String title,
    required SeasonConfig season,
  }) {
    final lines = byKey[gameKey] ?? const [];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          '📜 Règles : $title',
          style: TextStyle(color: season.primary, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: lines
                .map(
                  (line) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      line.text,
                      style: TextStyle(
                        color: line.color ?? Colors.white70,
                        fontWeight: line.bold ? FontWeight.bold : FontWeight.normal,
                        height: 1.4,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Compris !',
              style: TextStyle(color: season.primary, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}