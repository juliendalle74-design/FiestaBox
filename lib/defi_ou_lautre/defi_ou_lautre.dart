import 'dart:math';
import 'package:flutter/material.dart';

// ==========================================
// 1. MODÈLE DE PAIRE DE DÉFIS & BANQUE
// ==========================================
class DefiPair {
  final String defiA; // Le défi visible de départ
  final int sipsA;
  final String defiB; // Le défi mystère "L'Autre" (souvent plus pimenté)
  final int sipsB;

  DefiPair({
    required this.defiA,
    required this.sipsA,
    required this.defiB,
    required this.sipsB,
  });
}

final List<DefiPair> defiPairsBank = [
  // --- 1 à 25 ---
  DefiPair(
    defiA: "Fais 10 pompes ou 15 squats en comptant très fort.",
    sipsA: 2,
    defiB: "Laisse le joueur à ta droite te dessiner un tatouage au stylo sur le visage.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 qualités de la personne en face de toi.",
    sipsA: 2,
    defiB: "Raconte la chose la plus embarrassante que tu as faite sous l'effet de l'alcool.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le cri d'une poule qui pond un œuf pendant 15 secondes.",
    sipsA: 2,
    defiB: "Laisse le groupe lire tes 3 derniers messages envoyés sur SMS/WhatsApp.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Fais la planche pendant 30 secondes sans parler.",
    sipsA: 2,
    defiB: "Envoie un emoji '❤️' au 3ème contact récent de ton téléphone.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Répète 5 fois très vite : 'Un chasseur sachant chasser sans son chien'.",
    sipsA: 2,
    defiB: "Avoue quel est le joueur ici présent avec qui tu partagerais un secret mortel.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un hélicoptère avec tes lèvres pendant 15 secondes.",
    sipsA: 2,
    defiB: "Montre la photo la plus bizarre présente dans la galerie de ton téléphone.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Marche comme un canard d'un bout à l'autre de la pièce.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche choisir la photo de profil de ton compte Insta pendant 24h.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Danse le air-guitar de toutes tes forces sur une chanson imaginaire.",
    sipsA: 2,
    defiB: "Raconte ton pire souvenir de rendez-vous amoureux.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Donne un compliment sincère à chaque joueur autour de la table.",
    sipsA: 1,
    defiB: "Révèle le plus gros mensonge que tu as dit à tes parents.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 20 Jumping Jacks en criant le nom d'un fruit à chaque saut.",
    sipsA: 2,
    defiB: "Laisse quelqu'un te coiffer de la façon la plus ridicule possible.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 5 capitales européennes en moins de 10 secondes.",
    sipsA: 2,
    defiB: "Avoue quelle est la personne dans ce groupe que tu trouves la plus stylée.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais semblant d'être un présentateur météo au milieu d'un ouragan.",
    sipsA: 2,
    defiB: "Raconte la plus grosse bêtise de ton enfance que tes proches ignorent encore.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Touche tes pieds sans plier les genoux pendant 20 secondes.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite envoyer une émote absurde à ton dernier contact.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais la grimace la plus moche possible jusqu'à ce que tout le monde rie.",
    sipsA: 2,
    defiB: "Déclare ta flamme de manière théâtrale à une chaise du salon.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 marques de voiture allemandes en 5 secondes.",
    sipsA: 2,
    defiB: "Révèle la recherche la plus étrange dans ton historique Internet.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Parle avec un accent étranger au choix jusqu'à ton prochain tour.",
    sipsA: 2,
    defiB: "Laisse le groupe te donner un nouveau surnom pour tout le reste du jeu.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime la préparation d'un cocktail imaginaire en faisant des bruitages.",
    sipsA: 2,
    defiB: "Avoue quel est ton plus grand plaisir coupable (musique, film, émission).",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 5 fentes avant en gardant les bras tendus vers le ciel.",
    sipsA: 2,
    defiB: "Laisse un joueur lire à haute voix ta dernière note enregistrée sur ton téléphone.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Reste immobile comme une statue de cire pendant 30 secondes.",
    sipsA: 2,
    defiB: "Raconte le pire râteau amical ou amoureux que tu aies pris.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le rugissement d'un lion très en colère.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite regarder ton temps d'écran quotidien.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais le bruit d'une tronçonneuse pendant 10 secondes.",
    sipsA: 2,
    defiB: "Dis franchement quel joueur ici présent serait le premier à être éliminé sur une île déserte.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 15 squats rapides en comptant à voix haute.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà fait semblant d'être malade pour éviter une soirée.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 chansons Disney célèbres en moins de 10 secondes.",
    sipsA: 2,
    defiB: "Envoie un message vocal en chantant 'Joyeux Anniversaire' à un ami au hasard.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Chante le refrain de ta chanson préférée en exagérant la voix.",
    sipsA: 2,
    defiB: "Laisse un joueur choisir le fond d'écran de ton téléphone pour la soirée.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais une démonstration de marche de mannequin sur 3 mètres.",
    sipsA: 2,
    defiB: "Raconte la pire chose que tu aies dite sur quelqu'un derrière son dos.",
    sipsB: 5,
  ),

  // --- 26 à 50 ---
  DefiPair(
    defiA: "Tourne 5 fois sur toi-même puis marche en ligne droite.",
    sipsA: 2,
    defiB: "Mange une cuillère d'un condiment choisi par le groupe.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite la démarche d'un robot en panne.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà triché lors d'un examen ou d'un jeu de société.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 5 fruits rouges en 5 secondes.",
    sipsA: 2,
    defiB: "Laisse le groupe lire ton dernier mail reçu.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un combat de karaté contre un ennemi invisible.",
    sipsA: 2,
    defiB: "Révèle quel est ton plus grand regret de ces deux dernières années.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mets tes chaussettes sur tes mains jusqu'au tour suivant.",
    sipsA: 2,
    defiB: "Simule une rupture amoureuse tragique avec le joueur en face de toi.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 10 pompes sur les genoux.",
    sipsA: 2,
    defiB: "Raconte le moment le plus gênant que tu aies vécu en public.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le cri de 3 animaux différents choisis par le groupe.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche choisir le prochain morceau de musique à écouter.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 sports qui se jouent sans ballon.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà stalké les réseaux d'un ex pendant plus de 20 minutes.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Propose un toast poétique en l'honneur du groupe.",
    sipsA: 1,
    defiB: "Mets une chaussette sur ta main et parle uniquement avec elle pendant 2 tours.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais semblant de jouer de la batterie pendant 20 secondes.",
    sipsA: 2,
    defiB: "Montre à tout le monde l'historique de tes 3 dernières recherches Google.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 5 burpees complètes.",
    sipsA: 3,
    defiB: "Appelle un ami et dis-lui juste 'Je sais tout.' avant de raccrocher.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Répète 3 fois : 'Les chaussettes de l'archiduchesse sont-elles sèches ?'.",
    sipsA: 2,
    defiB: "Avoue quel joueur ici présent tu emmènerais en voyage au bout du monde.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite la voix du GPS qui donne des indications au groupe.",
    sipsA: 2,
    defiB: "Laisse un joueur gribouiller une petite forme sur ta main au stylo.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais le pont ou essaie pendant 15 secondes.",
    sipsA: 2,
    defiB: "Révèle la plus grande phobie que tu as.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 super-héros Marvel en moins de 5 secondes.",
    sipsA: 2,
    defiB: "Raconte le plus gros mensonge sur ton CV ou lors d'un entretien.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime la scène du Titanic 'Je vole' tout seul.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite te poser n'importe quelle question intime.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Assieds-toi par terre sous la table pour tout ton prochain tour.",
    sipsA: 2,
    defiB: "Publie une story avec une grimace sans donner d'explications pendant 1h.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Fais un clin d'œil à chaque joueur autour de la table.",
    sipsA: 1,
    defiB: "Raconte la pire excuse que tu aies donnée pour annuler une soirée.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le miaulement d'un chat qui veut à manger.",
    sipsA: 2,
    defiB: "Avoue quelle est la pire habitude que tu as quand tu es seul chez toi.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 10 squats en portant un coussin sur la tête.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite consulter la liste de tes contacts récents.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 mots qui riment avec 'Fête'.",
    sipsA: 2,
    defiB: "Raconte la fois où tu as eu la plus grande honte de ta vie devant un prof ou un patron.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Parle en chuchotant pendant les 2 prochains tours.",
    sipsA: 2,
    defiB: "Dis au groupe quel est selon toi le plus grand défaut du joueur à ta gauche.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime une personne qui marche sur des œufs très chauds.",
    sipsA: 2,
    defiB: "Laisse quelqu'un choisir la prochaine chanson que tu dois fredonner pour faire deviner.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 4 ingrédients qu'on met dans une vraie quiche lorraine.",
    sipsA: 2,
    defiB: "Révèle quel a été ton pire achat impulsif sur Internet.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais la chaise contre le mur pendant 30 secondes.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà cassé quelque chose chez un ami sans lui dire.",
    sipsB: 4,
  ),

  // --- 51 à 75 ---
  DefiPair(
    defiA: "Imite un présentateur de journal télévisé qui annonce la fin du monde.",
    sipsA: 2,
    defiB: "Laisse la personne en face de toi t'inventer une fausse bio Tinder.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 8 fentes sautées alternées.",
    sipsA: 3,
    defiB: "Dis franchement quel est le joueur ici présent qui s'habille le mieux.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cligne des yeux le plus vite possible pendant 15 secondes.",
    sipsA: 1,
    defiB: "Raconte un rêve totalement absurde dont tu te souviens.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime le geste de te brosser les dents de façon exagérée.",
    sipsA: 1,
    defiB: "Avoue quel est le surnom le plus ridicule qu'on t'ait jamais donné.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 pays qui commencent par la lettre 'A'.",
    sipsA: 2,
    defiB: "Laisse le groupe lire ton dernier message privé envoyé sur Insta/Snapchat.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Fais la statue immobile pendant tout le tour du joueur suivant.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà aimé le partenaire de l'un de tes amis.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une abeille qui vole près d'une oreille.",
    sipsA: 2,
    defiB: "Raconte quel est ton plus grand regret amical.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 10 jumping jacks en disant 'Oula' à chaque saut.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche choisir le vêtement que tu dois mettre à l'envers.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Parle en rimes pendant 1 tour sous peine de boire 1 gorgée par faute.",
    sipsA: 3,
    defiB: "Révèle si tu as déjà menti à quelqu'un dans cette pièce aujourd'hui.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 cocktails à base de rhum en moins de 5 secondes.",
    sipsA: 2,
    defiB: "Fais un massage des épaules de 1 minute au joueur à ta droite.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais semblant d'être pris dans une tempête de vent géante.",
    sipsA: 2,
    defiB: "Montre à tout le monde la photo la plus ancienne stockée sur ton téléphone.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite la voix d'un bébé qui réclame son biberon.",
    sipsA: 2,
    defiB: "Avoue quel est le pire cadeau qu'on t'ait jamais offert.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime la pêche à la ligne et la capture d'un poisson géant.",
    sipsA: 2,
    defiB: "Laisse le groupe décider d'un objet à te poser sur la tête pour 2 tours.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 5 pompes sur les poings.",
    sipsA: 3,
    defiB: "Dis au groupe quelle est ta plus mauvaise habitude en soirée.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 animaux sauvages d'Afrique en 5 secondes.",
    sipsA: 2,
    defiB: "Envoie 'Tu me manques...' au 4ème contact récents sur SMS.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Fais semblant de repasser une chemise imaginaire.",
    sipsA: 1,
    defiB: "Raconte la pire blague que tu connaisses.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Donne l'heure exacte à la minute près sans regarder ton téléphone.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite regarder la corbeille de tes photos supprimées.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite un rocher immobile au sol pendant 30 secondes.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà utilisé la brosse à dents de quelqu'un d'autre sans lui dire.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 12 squats complets les bras croisés sur la poitrine.",
    sipsA: 2,
    defiB: "Raconte ton plus grand moment de solitude en public.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 marques de chocolat en moins de 5 secondes.",
    sipsA: 2,
    defiB: "Dis quel joueur ici présent serait le plus susceptible de devenir célèbre.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais une démonstration de beatbox de 15 secondes.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche composer un statut absurde sur ton réseau social.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le bruit du vent qui souffle dans la nuit.",
    sipsA: 1,
    defiB: "Avoue quelle est la chose la plus ridicule qui t'ait fait pleurer.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime la cuisson d'un steak dans une poêle très chaude.",
    sipsA: 2,
    defiB: "Dis quelle est la somme d'argent la plus importante que tu aies jamais perdue.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 3 génuflexions élégantes devant la table.",
    sipsA: 1,
    defiB: "Raconte un secret d'enfance totalement inoffensif mais gênant.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Parle sans bouger les lèvres pendant tout ton tour.",
    sipsA: 2,
    defiB: "Laisse le groupe poser une question à laquelle tu dois répondre par VRAI ou FAUX.",
    sipsB: 3,
  ),

  // --- 76 à 100 ---
  DefiPair(
    defiA: "Cite 3 objets qu'on trouve dans une salle de bain.",
    sipsA: 1,
    defiB: "Laisse quelqu'un te mettre un glaçon dans le dos pendant 15 secondes.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 10 pompes rapides.",
    sipsA: 2,
    defiB: "Révèle quelle est ta plus grande insécurité physique.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le son d'une trompette avec ta bouche pendant 10 secondes.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà espionné le téléphone de quelqu'un.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un joueur de tennis qui fait un service décisif.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite choisir la tenue que tu devras porter à la prochaine soirée.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 jeux vidéo très populaires.",
    sipsA: 2,
    defiB: "Raconte la chose la plus bizarre que tu aies mangée.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais semblant d'être une marionnette contrôlée par ton voisin.",
    sipsA: 2,
    defiB: "Avoue quel est le plus gros mensonge que tu aies proféré aujourd'hui.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Marche à quatre pattes et aboie 3 fois.",
    sipsA: 2,
    defiB: "Laisse le groupe lire ton dernier commentaire posté sur les réseaux.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 sports d'hiver en moins de 5 secondes.",
    sipsA: 2,
    defiB: "Dis franchement si tu as déjà eu un crush sur un prof ou un patron.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite un singe qui cherche des puces sur sa tête.",
    sipsA: 2,
    defiB: "Raconte une anecdote de soirée dont tu n'es pas particulièrement fier.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 15 squats en chantant 'Une souris verte'.",
    sipsA: 2,
    defiB: "Laisse le joueur en face de toi te poser un défi physique immédiat.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 bruits qui t'énervent au quotidien.",
    sipsA: 2,
    defiB: "Avoue quel est le pire surnom amoureux qu'on t'ait donné.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais semblant de faire du hula-hoop pendant 20 secondes.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche regarder tes abonnements Instagram/TikTok.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un chef d'orchestre en pleine symphonie.",
    sipsA: 2,
    defiB: "Révèle la pire chose que tu aies cassée chez toi ou ailleurs.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 légumes verts en moins de 5 secondes.",
    sipsA: 1,
    defiB: "Dis quel joueur ici présent tu choisirais pour faire une coloc.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un pneu qui se dégonfle doucement.",
    sipsA: 1,
    defiB: "Raconte la fois où tu t'es trompé de personne dans la rue.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 5 sauts de grenouille sur place.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite envoyer un mot absurde dans ton groupe de famille.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mime une personne qui met des lentilles de contact avec difficulté.",
    sipsA: 2,
    defiB: "Avoue quel est le film le plus honteux que tu aies adoré.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 langues étrangères parlées en Europe.",
    sipsA: 2,
    defiB: "Dis au groupe quel est le joueur que tu penses être le plus mystérieux.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais le bruit d'une horloge : 'Tac-tic, tac-tic' à l'envers.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche te donner une fessée théâtrale.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le cri du loup qui hurle à la pleine lune.",
    sipsA: 2,
    defiB: "Raconte une fois où tu as failli te faire attraper par la police ou un surveillant.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 10 pompes avec les pieds surélevés si possible.",
    sipsA: 3,
    defiB: "Avoue si tu as déjà gardé un objet appartenant à un ex.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 monuments célèbres dans le monde.",
    sipsA: 1,
    defiB: "Laisse le groupe composer une boisson mystère légère que tu dois goûter.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime le geste de conduire un bolide de Formule 1.",
    sipsA: 2,
    defiB: "Dis quel est le plus gros mensonge qu'on t'ait fait croire.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais une salutation royale à chaque personne de la pièce.",
    sipsA: 1,
    defiB: "Raconte quel est le travail de tes rêves que tu ne feras probablement jamais.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite la voix d'un méchant de dessin animé.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite te choisir un faux prénom pour tout le reste de la soirée.",
    sipsB: 3,
  ),

  // --- 101 à 125 ---
  DefiPair(
    defiA: "Fais 20 squats rapides.",
    sipsA: 2,
    defiB: "Dis franchement quelle est la pire qualité du joueur en face de toi.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 fruits d'été en moins de 5 secondes.",
    sipsA: 1,
    defiB: "Laisse ton voisin de gauche lire la dernière recherche YouTube faite sur ton téléphone.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime une personne bloquée dans un ascenseur.",
    sipsA: 2,
    defiB: "Raconte le pire plat qu'on t'ait servi chez quelqu'un et comment tu as réagi.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une sirène de pompier.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà menti sur ton âge pour entrer quelque part.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais la chaise contre le mur pendant 45 secondes.",
    sipsA: 3,
    defiB: "Laisse le groupe décider d'un gage immédiat pour toi.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 viennoiseries en moins de 5 secondes.",
    sipsA: 1,
    defiB: "Dis quel joueur est le plus susceptible de perdre ses clés ce soir.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Imite le cri d'un hibou dans la nuit.",
    sipsA: 2,
    defiB: "Raconte la plus grande peur irrationnelle que tu aies au quotidien.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 8 fentes avant alternées.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite regarder tes photos enregistrées favorites.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime le geste de faire de la pâte à pizza.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà fait tomber de la nourriture par terre et la mangée après 5 secondes.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 instruments de musique à cordes.",
    sipsA: 1,
    defiB: "Raconte quelle est la pire disquette de drague qu'on t'ait sortie.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais le bruit d'une cloche d'église pendant 10 secondes.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche envoyer un emoji '💩' à la dernière personne contactée.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le comportement d'un pingouin sur la banquise.",
    sipsA: 2,
    defiB: "Dis quel joueur autour de la table a la voix la plus agréable.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 10 pompes les mains écartées.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà fouillé dans la salle de bain de quelqu'un chez qui tu étais invité.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 animaux marins en 5 secondes.",
    sipsA: 1,
    defiB: "Raconte la pire dispute que tu aies eue pour une bêtise.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime la traversée d'un pont suspendu très instable.",
    sipsA: 2,
    defiB: "Laisse la personne en face de toi te poser une question sur ta vie amoureuse.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite un serpent qui rampe et siffle.",
    sipsA: 2,
    defiB: "Révèle la chose la plus bizarre que tu aies faite par jalousie.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 15 jumping jacks en criant le nom d'un pays.",
    sipsA: 2,
    defiB: "Dis franchement quel joueur a le rire le plus contagieux.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 boissons chaudes en moins de 5 secondes.",
    sipsA: 1,
    defiB: "Laisse ton voisin de droite regarder ton application de messagerie sans ouvrir les chats.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais semblant d'être un sommelier qui goûte un grand vin.",
    sipsA: 2,
    defiB: "Avoue quelle est la chanson la plus honteuse que tu connaisses par cœur.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un chat qui essaie d'attraper une pelote de laine.",
    sipsA: 2,
    defiB: "Raconte la pire soirée de réveillon ou d'anniversaire que tu aies passée.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 métiers qui commencent par la lettre 'P'.",
    sipsA: 2,
    defiB: "Laisse le groupe choisir une photo gênante de toi dans ton téléphone à montrer aux autres.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 10 squats sautés.",
    sipsA: 3,
    defiB: "Dis quel joueur tu contacterais en premier en cas d'urgence absolue.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Imite le son d'un réveil matin très strident.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà dit 'Je t'aime' sans le penser vraiment.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mime l'ascension d'une montagne enneigée.",
    sipsA: 2,
    defiB: "Révèle le montant approximatif de ton compte bancaire actuel.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais un gros câlin collectif avec les joueurs de ton choix.",
    sipsA: 1,
    defiB: "Laisse la personne à ta gauche te donner un gage pour ton prochain tour.",
    sipsB: 3,
  ),

  // --- 126 à 150 ---
  DefiPair(
    defiA: "Cite 3 marques de téléphone en moins de 5 secondes.",
    sipsA: 1,
    defiB: "Avoue quel est le mensonge le plus absurde que tu aies fait croire à quelqu'un.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le cri d'un canard en colère.",
    sipsA: 2,
    defiB: "Laisse le groupe te poser une question gênante à laquelle tu dois répondre sans hésiter.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 12 pompes régulières.",
    sipsA: 2,
    defiB: "Raconte quel est ton plus grand complexe physique ou mental.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un magicien qui fait disparaître un lapin.",
    sipsA: 2,
    defiB: "Dis quel est le joueur que tu trouves le plus drôle dans ce groupe.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 types de pâtes italiennes.",
    sipsA: 1,
    defiB: "Laisse la personne à ta droite t'envoyer un message vocal sur son propre téléphone.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais semblant d'être sur des montagnes russes impressionnantes.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà regretté une rupture amoureuse ou amicale.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un pistolet laser de science-fiction.",
    sipsA: 1,
    defiB: "Raconte la pire habitude qu'un de tes ex avait.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 15 squats avec les mains derrière la tête.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche choisir le filtre avec lequel tu dois prendre un selfie.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 objets qu'on trouve dans une chambre.",
    sipsA: 1,
    defiB: "Dis franchement qui autour de la table a la meilleure garde-robe.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime un surfeur sur une grande vague.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà eu un retard important sans aucune excuse valable.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le miaulement d'un petit chaton timide.",
    sipsA: 1,
    defiB: "Raconte un secret d'un ami que tu n'étais pas censé répéter (sans donner le nom).",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 5 fentes arrières sur chaque leg.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite regarder tes 5 dernières captures d'écran.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 animaux qui hibernent en hiver.",
    sipsA: 2,
    defiB: "Dis quel est le joueur que tu penses être le plus romantique.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime le geste de déboucher une bouteille de champagne avec fracas.",
    sipsA: 2,
    defiB: "Avoue la pire chose que tu aies faite par vengeance.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Parle uniquement en posant des questions pendant 1 tour.",
    sipsA: 3,
    defiB: "Laisse le groupe te donner un mot à prononcer au milieu de chaque phrase.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une moto qui passe à toute vitesse.",
    sipsA: 2,
    defiB: "Raconte une anecdote ridicule sur ta vie de tous les jours.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 10 pompes diamant (mains rapprochées) ou sur les genoux.",
    sipsA: 3,
    defiB: "Avoue si tu as déjà menti à un médecin ou à un policier.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 fromages français en moins de 5 secondes.",
    sipsA: 1,
    defiB: "Dis quel joueur tu aimerais avoir comme boss au travail.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime le geste de mettre du parfum de manière très élégante.",
    sipsA: 1,
    defiB: "Laisse la personne à ta gauche te coiffer avec de l'eau ou du gel.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le croassement d'une grenouille dans une mare.",
    sipsA: 2,
    defiB: "Raconte ton plus grand échec cuisant dans un sport ou un loisir.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 20 petits sauts sur place les pieds joints.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà envoyé un message compromettant au mauvais destinataire.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 races de chiens populaires.",
    sipsA: 1,
    defiB: "Laisse ton voisin de droite choisir une musique sur laquelle tu dois faire un mime.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime la scène d'un duel au pistolet comme dans un western.",
    sipsA: 2,
    defiB: "Révèle la pire superstition à laquelle tu obéis parfois.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le chant d'un coq au lever du soleil.",
    sipsA: 2,
    defiB: "Dis quel joueur ici présent te semble le plus calme et posé.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais la planche sur les coudes pendant 40 secondes.",
    sipsA: 3,
    defiB: "Laisse le groupe décider si tu dois boire 3 gorgées ou faire le défi B proposé.",
    sipsB: 4,
  ),

  // --- 151 à 175 ---
  DefiPair(
    defiA: "Fais 15 squats en tenant un verre plein à bout de bras.",
    sipsA: 2,
    defiB: "Raconte la pire honte que tu aies vécue pendant tes études ou au travail.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 sports qui se pratiquent dans l'eau.",
    sipsA: 1,
    defiB: "Laisse le joueur à ta droite lire ton dernier SMS reçu.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite la voix d'un commentateur sportif survolté pendant 20 secondes.",
    sipsA: 2,
    defiB: "Avoue quel est le pire mensonge que tu aies proféré à un(e) ex.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mime une personne qui essaie de monter une tente sous un vent violent.",
    sipsA: 2,
    defiB: "Montre ta photo de profil de réseau social la plus embarrassante du passé.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 ingrédients principaux d'une salade César.",
    sipsA: 1,
    defiB: "Dis franchement qui autour de la table tu refuserais d'avoir comme colocation.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 10 pompes sur les genoux en touchant ton torse au sol.",
    sipsA: 2,
    defiB: "Laisse le groupe décider d'une émote à envoyer à ton 2ème contact WhatsApp.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le cri d'un dindon stressé pendant 10 secondes.",
    sipsA: 2,
    defiB: "Révèle quelle est ta plus grande peur pour ton avenir amical ou amoureux.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais tourner ton pouce autour de l'autre le plus vite possible pendant 20s.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà flirté avec quelqu'un juste pour obtenir un verre gratuit.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 capitales asiatiques en moins de 10 secondes.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche consulter ton historique de streaming (Spotify/Netflix).",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un serveur chic renversant un plateau de verres précieux.",
    sipsA: 2,
    defiB: "Raconte la chose la plus bizarre que tu aies recherchée sur Google à 3h du matin.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais la chaise contre le mur pendant 40 secondes sans bouger.",
    sipsA: 3,
    defiB: "Dis au groupe quel joueur est le plus susceptible de finir en prison un jour.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une tondeuse à gazon qui galère à démarrer.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite écrire une lettre ou un mot absurde sur ton bras.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 fruits tropicaux en moins de 5 secondes.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà fait semblant de ne pas voir quelqu'un dans la rue.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 10 jumping jacks en chantant l'hymne national ou une chanson très connue.",
    sipsA: 2,
    defiB: "Raconte quelle est la pire rumeur qu'on ait inventée sur toi.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime la traversée d'un champ de mines très attentivement.",
    sipsA: 2,
    defiB: "Laisse le groupe lire l'intitulé de tes 3 dernières notes privées.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 marques de bière populaires.",
    sipsA: 1,
    defiB: "Révèle le plus gros montant d'argent que tu aies dépensé dans un truc inutile.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le son d'une flûte à bec jouée très faux.",
    sipsA: 2,
    defiB: "Dis quel joueur autour de la table a le caractère le plus difficile selon toi.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 12 squats sautés en comptant fort.",
    sipsA: 3,
    defiB: "Envoie un vocal où tu imites le bruit d'un animal au contact de ton choix.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Parle uniquement en chuchotant jusqu'à ton prochain tour.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà menti sur tes talents ou compétences pour impressionner.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 matières enseignées au collège.",
    sipsA: 1,
    defiB: "Laisse la personne en face de toi reconfigurer ta coiffure pour la soirée.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un astronaute qui marche en apesanteur sur la Lune.",
    sipsA: 2,
    defiB: "Raconte quelle a été ta pire expérience dans un restaurant ou fast-food.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un moteur de Formule 1 en plein virage.",
    sipsA: 2,
    defiB: "Avoue quel joueur ici présent te semble être le plus grand séducteur/séductrice.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 10 pompes les mains serrées.",
    sipsA: 3,
    defiB: "Laisse ton voisin de droite regarder l'album 'Masqués/Masqués' de tes photos.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Cite 3 types de sodas gazeux.",
    sipsA: 1,
    defiB: "Dis quelle est la pire habitude physique que tu n'arrives pas à perdre.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais une démonstration de marche militaire parfaite sur 4 mètres.",
    sipsA: 2,
    defiB: "Raconte la chose la plus déplacée que tu aies dite sans faire exprès.",
    sipsB: 4,
  ),

  // --- 176 à 200 ---
  DefiPair(
    defiA: "Mime un chat qui essaie d'attraper un poisson dans un bocal.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche t'inventer une anecdote totalement fausse à répéter.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 personnages de la saga Harry Potter.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà été amoureux du/de la meilleur(e) ami(e) d'un proche.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le son d'une cascade d'eau très forte.",
    sipsA: 1,
    defiB: "Révèle le pire surnom affectueux qu'un(e) ex t'ait donné en privé.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 15 squats rapides les mains sur les épaules.",
    sipsA: 2,
    defiB: "Laisse le groupe lire ton dernier message envoyé sur Instagram ou Snapchat.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Cite 3 types de gâteaux de boulangerie.",
    sipsA: 1,
    defiB: "Dis quel est le plus gros mensonge que tu aies raconté pour esquiver un cours/travail.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime une personne qui essaye d'enfiler des jeans ultra serrés.",
    sipsA: 2,
    defiB: "Avoue quel joueur autour de la table a la personnalité la plus imprévisible.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 8 fentes avant sautées alternées.",
    sipsA: 3,
    defiB: "Laisse ton voisin de droite t'envoyer un message vocal depuis ton téléphone.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le cri d'une chouette effraie la nuit.",
    sipsA: 2,
    defiB: "Raconte une fois où tu t'es fait choper en train de faire un truc honteux.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 marques de vêtements de luxe.",
    sipsA: 2,
    defiB: "Révèle quelle est ta plus grande phobie en matière de relations amoureuses.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais la planche pendant 45 secondes sans émettre un bruit.",
    sipsA: 3,
    defiB: "Avoue si tu as déjà eu un crush sur un personnage fictif ou d'animation.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime un boxeur à l'entraînement contre un sac de frappe.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite choisir la photo que tu dois aimer sur Insta.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 pays bordés par la mer Méditerranée.",
    sipsA: 2,
    defiB: "Dis franchement quel est le plus grand défaut du joueur situé à ta droite.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une guitare électrique en plein solo.",
    sipsA: 2,
    defiB: "Raconte la pire boulette que tu aies faite dans un groupe de discussion.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 10 pompes en gardant les pieds écartés.",
    sipsA: 2,
    defiB: "Laisse le groupe te poser une question à laquelle tu dois répondre sans mentir.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 animaux qui vivent dans le désert.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà effacé des messages pour ne pas qu'on les voie.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un chef cuisinier qui prépare un repas gastronomique en panique.",
    sipsA: 2,
    defiB: "Révèle quel joueur est le plus susceptible d'oublier un rendez-vous important.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 20 Jumping Jacks en sautant très haut.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche choisir un mot que tu dois intégrer dans tes phrases.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le cri d'un éléphant en colère.",
    sipsA: 2,
    defiB: "Raconte la chose la plus ridicule pour laquelle tu as pleuré de rire.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 langues parlées en Afrique.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà prétendu aimer une musique juste pour plaire à quelqu'un.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais la chaise contre le mur pendant 50 secondes.",
    sipsA: 3,
    defiB: "Laisse la personne en face de toi te donner un gage immédiat.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de capturer un moustique la nuit.",
    sipsA: 2,
    defiB: "Dis quelle est la pire habitude que tu aies au lit ou en dormant.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 instruments à percussion.",
    sipsA: 1,
    defiB: "Laisse le groupe regarder les 3 derniers comptes que tu as cherchés sur Insta.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le son d'un hélicoptère qui atterrit doucement.",
    sipsA: 2,
    defiB: "Raconte la pire dispute que tu aies eue avec tes parents ou amis.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 12 squats en comptant dans une langue étrangère.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà espionné les conversations de quelqu'un par-dessus son épaule.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un mime coincé dans une boîte en verre invisible.",
    sipsA: 2,
    defiB: "Dis quel joueur ici présent te semble avoir le plus de secrets non dits.",
    sipsB: 3,
  ),

  // --- 201 à 225 ---
  DefiPair(
    defiA: "Cite 3 légumes qu'on mange souvent crus.",
    sipsA: 1,
    defiB: "Laisse ton voisin de droite lire la dernière notification reçue sur ton écran.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 10 pompes avec les mains surélevées si possible.",
    sipsA: 2,
    defiB: "Révèle le mensonge le plus absurde que tu aies dit pour te sortir d'affaire.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le croassement d'un corbeau sur un arbre.",
    sipsA: 2,
    defiB: "Avoue quelle est la chanson la plus honteuse présente dans tes playlists.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de marcher avec des chaussures trop petites.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche te poser 2 questions intimes.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 super-héros de l'univers DC Comics.",
    sipsA: 1,
    defiB: "Raconte ton pire souvenir de vacances en famille ou entre amis.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 15 squats en sautant à la fin de chaque répétition.",
    sipsA: 3,
    defiB: "Dis quel joueur autour de la table tu penses être le plus rancunier.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une fusée au décollement.",
    sipsA: 2,
    defiB: "Laisse le groupe choisir une photo embarrassante à mettre en story 30 min.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mime un pêcheur qui attrape une chaussure au lieu d'un poisson.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà menti à l'un des joueurs présents ce soir.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Cite 3 objets en métal qu'on trouve dans une cuisine.",
    sipsA: 1,
    defiB: "Révèle quel a été le pire achat de vêtements que tu aies fait.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 8 fentes arrière alternées bien exécutées.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche envoyer une émote absurde à ton contact favori.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le miaulement d'un chat très en colère.",
    sipsA: 2,
    defiB: "Dis quelle est la chose la plus bizarre que tu aies faite quand tu étais seul.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime une personne qui essaie de rattraper son bus en courant.",
    sipsA: 2,
    defiB: "Raconte un râteau mémorable que tu as donné ou reçu.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 sports qui se jouent avec une raquette.",
    sipsA: 1,
    defiB: "Laisse la personne à ta droite lire tes 2 derniers messages privés envoyés.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais la planche pendant 35 secondes en levant une leg.",
    sipsA: 3,
    defiB: "Avoue si tu as déjà gardé une rancœur envers quelqu'un pendant des années.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un klaxon de camion très puissant.",
    sipsA: 2,
    defiB: "Dis quel joueur ici présent te semble le plus susceptible d'être en retard.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime la préparation d'un gâteau en mettant trop d'ingrédients.",
    sipsA: 2,
    defiB: "Raconte la pire frayeur que tu aies eue de ta vie.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 marques de chaussures de sport populaires.",
    sipsA: 1,
    defiB: "Laisse le groupe te donner un surnom que tu porteras pour le reste de la soirée.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 10 pompes régulières sans t'arrêter.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà failli te faire virer d'un endroit ou d'un événement.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le rire d'une sorcière de dessin animé.",
    sipsA: 2,
    defiB: "Révèle le plus grand mensonge que tes proches croient encore sur toi.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mime un skieur qui descend une piste noire très pentue.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche regarder les 5 dernières vidéos vues sur TikTok/Shorts.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 objets de décoration qu'on trouve dans un salon.",
    sipsA: 1,
    defiB: "Dis quel est le joueur avec qui tu aimerais passer une journée entière bloqué.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 15 squats en gardant les bras tendus devant toi.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà supprimé une photo juste parce que tu ne te trouvais pas beau/belle.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Imite le son d'un vieux réveil à remontoir mécanique.",
    sipsA: 2,
    defiB: "Raconte quelle est la pire excuse que tu aies entendue pour une rupture.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un gardien de but qui arrête un tir décisif au football.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite poster une émote sur la dernière story de ton choix.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 animaux qui vivent dans l'océan Atlantique.",
    sipsA: 1,
    defiB: "Dis quel joueur autour de la table tu penses être le plus gourmand.",
    sipsB: 2,
  ),

  // --- 226 à 250 ---
  DefiPair(
    defiA: "Fais 10 pompes sur les poings ou sur les genoux.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà critiqué la tenue d'un ami en secret.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une tronçonneuse qui coupe du bois massif.",
    sipsA: 2,
    defiB: "Laisse le groupe lire ton dernier message privé échangé avec un proche.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mime une personne qui essaie de traverser une mare de boue.",
    sipsA: 2,
    defiB: "Raconte la chose la plus ridicule pour laquelle tu t'es battu ou disputé.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 viennoiseries qu'on trouve en boulangerie.",
    sipsA: 1,
    defiB: "Révèle quel a été ton pire râteau ou moment de gêne sur une appli de rencontre.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 20 squats rapides sans pause.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche choisir un mot que tu dois répéter 3 fois par phrase.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le chant d'un coq très tôt le matin.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà fouillé dans l'historique d'un ordinateur/téléphone d'un ami.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente d'attraper une mouche agaçante.",
    sipsA: 2,
    defiB: "Dis quel joueur autour de la table te semble être le plus calme en situation de crise.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 genres littéraires ou de films.",
    sipsA: 1,
    defiB: "Laisse la personne à ta droite envoyer 'Coucou' au 5ème contact de ton répertoire.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais la chaise contre le mur pendant 45 secondes.",
    sipsA: 3,
    defiB: "Raconte la pire rumeur que tu aies colportée dans ton passé.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un pistolet laser en plein tir.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà fait semblant de comprendre un sujet pour ne pas paraître bête.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime un patineur artistique qui fait une pirouette impressionnante.",
    sipsA: 2,
    defiB: "Laisse le groupe choisir une photo de ta galerie à afficher pendant 1 min.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 fruits à coque ou fruits secs.",
    sipsA: 1,
    defiB: "Dis quel joueur est le plus susceptible d'oublier un anniversaire important.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 12 squats sautés en sautant haut.",
    sipsA: 3,
    defiB: "Raconte le pire souvenir d'embauche ou de stage que tu aies vécu.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le cri d'un loup hurlant à la lune.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche regarder la liste de tes contacts récents.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime une personne qui monte une colline très escarpée.",
    sipsA: 2,
    defiB: "Avoue quelle est la plus grande honte que tu aies faite devant ta belle-famille/proches.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Cite 3 sports d'équipe pratiqués aux Jeux Olympiques.",
    sipsA: 1,
    defiB: "Dis au groupe quel joueur a la personnalité la plus similaire à la tienne.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 10 pompes régulières sans repos.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite t'inventer une biographie ridicule à dire aux autres.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un hélicoptère en plein vol.",
    sipsA: 2,
    defiB: "Révèle la chose la plus bizarre que tu aies faite pour attirer l'attention de quelqu'un.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un musicien qui joue du violon avec passion.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà menti à propos de tes goûts musicaux pour paraître cool.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 objets qu'on trouve sur une table de nuit.",
    sipsA: 1,
    defiB: "Laisse le groupe lire la dernière conversation privée que tu as eue sur WhatsApp.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Fais 15 squats en gardant les mains sur les hanches.",
    sipsA: 2,
    defiB: "Raconte quel est ton plus grand regret de l'année passée.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le grognement d'un ours brun très imposant.",
    sipsA: 2,
    defiB: "Dis quel joueur autour de la table tu penses être le plus généreux.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime un jardinier qui passe la tondeuse au soleil.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite choisir la tenue que tu porteras lors du prochain tour.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 types de viandes ou poissons populaires.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà utilisé le compte de streaming de quelqu'un sans son accord.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 8 burpees complètes en comptant fort.",
    sipsA: 3,
    defiB: "Laisse le groupe te donner un ultime gage pour clore le jeu.",
    sipsB: 5,
  ),

  // --- 251 à 275 ---
  DefiPair(
    defiA: "Fais 12 pompes sur les genoux les mains rapprochées.",
    sipsA: 2,
    defiB: "Raconte la fois où tu as fait la pire gaffe devant un groupe d'inconnus.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 marques de montres ou bijoux connues.",
    sipsA: 1,
    defiB: "Laisse la personne à ta gauche regarder tes 3 dernières vidéos likées sur TikTok/Insta.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le son d'un réveil numérique qui bipe fort.",
    sipsA: 2,
    defiB: "Avoue quelle est la pire excuse que tu aies donnée pour ne pas sortir avec tes amis.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un archer qui décoche une flèche vers une cible éloignée.",
    sipsA: 2,
    defiB: "Révèle si tu as déjà eu un coup de cœur secret pour quelqu'un dans cette pièce.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Cite 3 pays qui ont un drapeau contenant la couleur bleue.",
    sipsA: 1,
    defiB: "Dis quel joueur ici présent te semble le plus ordonné dans sa vie.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 15 squats en portant un livre ou un objet sur la tête.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite écrire un message drôle sous la dernière vidéo d'un créateur.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le miaulement d'un chat apeuré.",
    sipsA: 1,
    defiB: "Raconte quelle est la pire bêtise que tu aies faite avec la voiture/vélo de quelqu'un.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un boxeur qui esquive les coups au ralenti.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà jeté un cadeau qu'on t'avait offert au lieu de le garder.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 ustensiles de cuisine indispensables.",
    sipsA: 1,
    defiB: "Laisse la personne à ta droite te donner un nouveau prénom pour les 3 prochains tours.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais la planche sur les bras pendant 40 secondes.",
    sipsA: 3,
    defiB: "Révèle quel a été le pire message que tu aies envoyé par erreur à quelqu'un.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une abeille coincée derrière une vitre.",
    sipsA: 2,
    defiB: "Dis quel joueur autour de la table est selon toi le plus spontané.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de marcher sur un sol verglacé.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche consulter les 3 dernières chansons écoutées dans ton lecteur.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 boissons gazeuses à base de fruits.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà menti sur le montant de tes dépenses à tes proches.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 10 pompes régulières sans vous arrêter.",
    sipsA: 2,
    defiB: "Raconte la pire habitude que tu aies développée pendant tes études ou ton travail.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le cri d'un singe très excité dans la jungle.",
    sipsA: 2,
    defiB: "Laisse le groupe décider d'une photo gênante à montrer à tout le monde.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un sommelier qui débouche et déguste une bouteille rare.",
    sipsA: 2,
    defiB: "Dis au groupe quel est le joueur avec qui tu t'entends le mieux ici.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 sports qui se pratiquent sur la neige ou la glace.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà utilisé un faux nom sur Internet ou sur une appli.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 15 squats en étendant les bras vers l'avant à chaque fois.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche te poser une question sur ton passé amoureux.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une sirène de voiture de police.",
    sipsA: 2,
    defiB: "Raconte quel est le pire film que tu aies vu au cinéma et pourquoi tu l'as détesté.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime un skieur nautique tiré par un bateau à grande vitesse.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite regarder la liste des applis installées sur ton téléphone.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 types de pains différents disponibles en boulangerie.",
    sipsA: 1,
    defiB: "Avoue quel est le joueur que tu penses être le plus bavard en soirée.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 10 jumping jacks en disant 'Hop' à chaque saut.",
    sipsA: 2,
    defiB: "Révèle la chose la plus puérile que tu fasses encore aujourd'hui.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le miaulement d'un chaton réclamant de la nourriture.",
    sipsA: 1,
    defiB: "Laisse la personne à ta droite t'envoyer un message vocal sur son propre téléphone.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de monter une côte à vélo.",
    sipsA: 2,
    defiB: "Dis quel est le plus grand regret que tu aies concernant ton parcours scolaire/pro.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 animaux sauvages vivant en forêt européenne.",
    sipsA: 1,
    defiB: "Laisse le groupe te poser une ultime question intime à laquelle tu dois répondre.",
    sipsB: 5,
  ),

  // --- 276 à 300 ---
  DefiPair(
    defiA: "Fais 8 fentes sautées alternées de manière fluide.",
    sipsA: 3,
    defiB: "Raconte la pire dispute que tu aies eue pour une histoire de jeu de société.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 marques de téléviseurs ou d'ordinateurs.",
    sipsA: 1,
    defiB: "Laisse la personne à ta gauche lire ton tout dernier message SMS envoyé.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une batteuse qui coupe du blé.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà fait semblant d'aimer un plat pour ne pas vexer l'hôte.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un alpiniste accroché à une paroi rocheuse très haute.",
    sipsA: 2,
    defiB: "Révèle quelle est ta plus grande phobie en matière d'insectes ou d'animaux.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 boissons chaudes qu'on sert au petit-déjeuner.",
    sipsA: 1,
    defiB: "Dis quel joueur autour de la table te semble le plus doué pour garder un secret.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 12 squats complets les mains sur les tempes.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite choisir une émote à poster sous la dernière photo de ton crush.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le grognement d'un chien défendant son os.",
    sipsA: 2,
    defiB: "Raconte la chose la plus ridicule pour laquelle tu t'es fait disputer par un prof.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de marcher dans des talons très hauts.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà eu un retard au travail/cours à cause d'une soirée trop arrosée.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 objets qu'on trouve sur un bureau de travail.",
    sipsA: 1,
    defiB: "Laisse la personne à ta droite te choisir un accessoire à porter sur la tête.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 10 pompes régulières sans marquer de pause.",
    sipsA: 2,
    defiB: "Révèle quel a été le pire râteau que tu aies infligé à quelqu'un.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un hélicoptère qui survole une ville.",
    sipsA: 2,
    defiB: "Dis quel joueur autour de la table est selon toi le plus mystérieux.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime un magicien qui rate complètement son tour de magie.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche consulter la liste de tes contacts favoris sur ton téléphone.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 desserts préparés avec du chocolat.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà espionné les conversations WhatsApp de quelqu'un d'autre.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 15 squats rapides les pieds écartés.",
    sipsA: 2,
    defiB: "Raconte le pire achat de vêtement que tu aies fait et que tu n'as jamais porté.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le croassement d'une grenouille au bord de l'eau.",
    sipsA: 2,
    defiB: "Laisse le groupe te donner un gage loufoque pour la fin du jeu.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un surfeur qui tombe à l'eau de façon théâtrale.",
    sipsA: 2,
    defiB: "Dis quel est le joueur que tu choisirais pour faire une équipe dans un jeu télévisé.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 fruits d'automne ou d'hiver.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà dit une grosse bêtise lors d'un entretien d'embauche.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 10 pompes sur les poings ou sur les genoux.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche poser une question gênante à laquelle tu dois répondre.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le son d'un réveil mécanique qui sonne fort.",
    sipsA: 2,
    defiB: "Raconte la pire gaffe que tu aies faite en envoyant un message à la mauvaise personne.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de couper du bois avec une hache lourde.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite regarder ton temps d'écran hebdomadaire.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 sports individuels pratiqués en compétition.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà menti à un ami pour ne pas lui prêter un objet/argent.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 20 petits sauts sur place les bras levés.",
    sipsA: 2,
    defiB: "Révèle quel a été le pire rendez-vous amoureux de toute ta vie.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le miaulement d'un chat très câlin.",
    sipsA: 1,
    defiB: "Laisse la personne à ta droite t'inventer une punition amicale si tu perds.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un pilote d'avion traversant une zone de fortes turbulences.",
    sipsA: 2,
    defiB: "Dis au groupe quel joueur est selon toi le plus susceptible de devenir très riche.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 5 burpees complètes en criant 'Terminé !'.",
    sipsA: 3,
    defiB: "Laisse le groupe décider d'un gage ultime que tu dois réaliser immédiatement.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Fais 15 pompes en comptant à voix haute.",
    sipsA: 2,
    defiB: "Laisse le groupe écrire ce qu'il veut dans ta story Insta pendant 1h.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mime un joueur de bowling qui fait un strike puis fête sa victoire.",
    sipsA: 2,
    defiB: "Avoue le plus gros mensonge que tu aies proféré ce mois-ci.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 marques de boissons énergisantes en moins de 5 secondes.",
    sipsA: 1,
    defiB: "Laisse ton voisin de gauche envoyer une émote '🤡' à ton ex ou crush.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un hélicoptère en faisant des tours sur toi-même.",
    sipsA: 2,
    defiB: "Révèle la recherche la plus gênante dans ton historique YouTube.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 20 squats rapides les mains sur les oreilles.",
    sipsA: 2,
    defiB: "Dis franchement quelle est la personne ici que tu aimerais le moins croiser la nuit.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Parle avec un accent québécois très exagéré pendant 2 tours.",
    sipsA: 2,
    defiB: "Laisse le joueur à ta droite fouiller dans tes 5 derniers mails reçus.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 sports qui se jouent sur de la terre battue ou du gazon.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà flirté avec quelqu'un juste pour rendre une personne jalouse.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente d'attraper une feuille volante sous un grand vent.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche te donner une gifle théâtrale sur la joue.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le rugissement d'un tigre prêt à attaquer.",
    sipsA: 2,
    defiB: "Raconte la chose la plus embarrassante que tes parents t'ont surpris en train de faire.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Fais la planche pendant 50 secondes.",
    sipsA: 3,
    defiB: "Dis quel joueur autour de la table a la garde-robe la plus douteuse selon toi.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 aliments qu'on mange généralement avec les doigts.",
    sipsA: 1,
    defiB: "Laisse ton voisin de droite consulter ta galerie photo pendant 1 minute.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 10 fentes sautées alternées.",
    sipsA: 3,
    defiB: "Révèle la pire habitude que tu as au lit quand personne ne te voit.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une voiture de course qui dérape.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà espionné les réseaux d'un collègue/camarade de classe.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime la traversée d'un marécage très profond.",
    sipsA: 2,
    defiB: "Laisse le groupe composer une boisson bizarre que tu dois boire cul-sec.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Cite 3 chaînes de fast-food qui ne sont pas McDonald's ni Burger King.",
    sipsA: 1,
    defiB: "Dis quel est ton plus grand regret financier de toute ta vie.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 15 Jumping Jacks en criant des prénoms féminins.",
    sipsA: 2,
    defiB: "Laisse la personne en face de toi t'écrire un mot au stylo sur le front.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le son d'une alarme incendie très aiguë.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà volé un objet dans un hôtel ou un restaurant.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un patineur qui tente de réaliser un triple axel.",
    sipsA: 2,
    defiB: "Raconte quelle est la pire rumeur qu'on ait colportée sur toi dans le passé.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 instruments de musique à vent de la famille des cuivres.",
    sipsA: 1,
    defiB: "Laisse ton voisin de gauche envoyer 'Tu fais quoi ?' au 3ème contact récents.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais la chaise contre le mur pendant 1 minute.",
    sipsA: 3,
    defiB: "Révèle avec qui dans cette pièce tu aimerais le moins te retrouver bloqué sur une île.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le cri d'un dauphin qui saute hors de l'eau.",
    sipsA: 2,
    defiB: "Avoue quelle est la phrase de drague la plus ridicule qu'on t'ait dite.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un scientifique qui fait exploser son expérience.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite te changer ton fond d'écran pour 24 heures.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 films qui ont remporté plus de 3 Oscars.",
    sipsA: 2,
    defiB: "Dis au groupe quel joueur est selon toi le plus susceptible de mentir au jeu.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 12 pompes sur les poings.",
    sipsA: 3,
    defiB: "Raconte la fois où tu as eu la plus grosse honte de ta vie devant ton crush.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le miaulement d'un chat très exigeant.",
    sipsA: 1,
    defiB: "Laisse le groupe lire la dernière note enregistrée sur ton téléphone.",
    sipsB: 4,
  ),

  // --- 326 à 350 ---
  DefiPair(
    defiA: "Mime une personne qui tente de marcher dans des chaussures deux fois trop grandes.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà dit 'je t'aime' à quelqu'un juste pour ne pas lui faire de peine.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Cite 3 pays d'Amérique du Sud.",
    sipsA: 1,
    defiB: "Laisse ton voisin de droite regarder la corbeille de tes messages supprimés.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 20 squats rapides en comptant à haute voix.",
    sipsA: 2,
    defiB: "Révèle le plus gros mensonge que tu aies mis sur un CV ou profil professionnel.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un pneu qui éclate soudainement.",
    sipsA: 2,
    defiB: "Dis quelle est la pire phobie absurde que tu aies au quotidien.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un jardinier qui se fait attaquer par des abeilles.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche écrire une story loufoque sur tes réseaux sociaux.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Cite 3 marques de café ou de thé connues.",
    sipsA: 1,
    defiB: "Avoue quel est le pire cadeau que tu aies jamais reçu d'un membre de ta famille.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais la planche dynamique pendant 45 secondes.",
    sipsA: 3,
    defiB: "Raconte une fois où tu t'es fait choper en train de faire un truc totalement illégal.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le chant d'un coq au sommet d'un toit.",
    sipsA: 2,
    defiB: "Laisse le groupe lire tes 3 derniers messages envoyés à ton/ta meilleur(e) ami(e).",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de déboucher une ventouse coincée.",
    sipsA: 2,
    defiB: "Dis quel joueur autour de la table a la garde-robe que tu aimes le moins.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 types defromages à pâte dure.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà flirté avec le partenaire ou l'ex d'un de tes amis.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Fais 15 squats avec les bras croisés sur le torse.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite te poser 2 questions ultra gênantes.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un aspirateur qui avale un gros objet.",
    sipsA: 2,
    defiB: "Raconte la pire dispute que tu aies eue avec un inconnu dans la rue.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un astronaute qui a un problème d'oxygène sur la Lune.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche consulter la liste de tes recherches récents sur Google.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 monstres de films d'horreur classiques.",
    sipsA: 1,
    defiB: "Dis au groupe quel est selon toi le plus gros défaut du joueur en face de toi.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 10 pompes régulières de manière parfaite.",
    sipsA: 2,
    defiB: "Avoue quelle est la pire habitude physique que tu essaies de cacher.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le cri d'un loup hurlant dans la nuit glacée.",
    sipsA: 2,
    defiB: "Laisse le groupe choisir une photo embarrassante de ta galerie à montrer.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime une personne qui glisse sur une peau de banane.",
    sipsA: 2,
    defiB: "Révèle la somme la plus absurde que tu aies dépensée en une seule soirée.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 objets qu'on emporte toujours à la plage.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà failli te faire virer de ton travail ou école.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 8 fentes sautées alternées.",
    sipsA: 3,
    defiB: "Laisse la personne à ta gauche t'envoyer un message vocal sur son propre téléphone.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un pistolet à eau qui fuit.",
    sipsA: 1,
    defiB: "Raconte ton pire souvenir d'anniversaire ou d'événement gâché.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un chef d'orchestre en pleine folie.",
    sipsA: 2,
    defiB: "Dis quel joueur autour de la table a selon toi le plus de secrets.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 animaux de la ferme qui ont des sabots.",
    sipsA: 1,
    defiB: "Laisse ton voisin de droite choisir la tenue que tu devras porter pour la soirée.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais la chaise contre le mur pendant 45 secondes.",
    sipsA: 3,
    defiB: "Avoue si tu as déjà dit une rumeur sur quelqu'un pour te faire bien voir.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le grognement d'un ours mécontent.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite poster une émote sous la photo de ton choix.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un magicien dont le tour rate lamentablement.",
    sipsA: 2,
    defiB: "Raconte la pire gaffe que tu aies faite dans un groupe de discussion privé.",
    sipsB: 4,
  ),

  // --- 351 à 375 ---
  DefiPair(
    defiA: "Cite 3 sports qui se pratiquent en individuel.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà utilisé l'application de quelqu'un d'autre sans son accord.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 12 pompes sur les genoux les mains serrées.",
    sipsA: 2,
    defiB: "Laisse le groupe te donner un gage immédiat de leur choix.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le son d'un klaxon de bateau à vapeur.",
    sipsA: 2,
    defiB: "Révèle quelle est ta plus grande insécurité amoureuse ou amicale.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un surfeur emporté par une vague géante.",
    sipsA: 2,
    defiB: "Dis quel joueur tu penses être le plus susceptible de devenir célèbre.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 fruits à coque qu'on trouve à l'apéro.",
    sipsA: 1,
    defiB: "Laisse ton voisin de gauche lire tes 3 derniers SMS reçus.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 15 squats en sautant fort.",
    sipsA: 3,
    defiB: "Avoue si tu as déjà fait semblant d'aimer un film culte juste pour faire genre.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Imite le cri d'un canard en colère.",
    sipsA: 1,
    defiB: "Raconte la fois où tu as été le plus en retard de toute ta vie.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un alpiniste qui glisse sur la glace.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite regarder la liste de tes contacts favoris.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 marques de voitures asiatiques.",
    sipsA: 1,
    defiB: "Dis quel est le plus gros mensonge qu'on t'ait raconté et que tu as cru longtemps.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 10 pompes régulières de manière très lente.",
    sipsA: 3,
    defiB: "Avoue si tu as déjà fait tomber un objet cher et l'as reposé comme si de rien n'était.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une sirène d'ambulance.",
    sipsA: 2,
    defiB: "Laisse le groupe lire l'intitulé des 3 dernières vidéos vues sur ton téléphone.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de dresser un chien rétif.",
    sipsA: 2,
    defiB: "Raconte la pire disquette que tu aies sortie pour te sortir d'un rendez-vous.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 légumes d'hiver pour faire de la soupe.",
    sipsA: 1,
    defiB: "Dis franchement quel joueur autour de la table te semble le plus mystérieux.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 20 petits sauts à cloche-pied.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite t'inventer une punition amicale si tu perds.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le miaulement d'un chaton apeuré.",
    sipsA: 1,
    defiB: "Avoue quelle est la chanson la plus honteuse présente dans tes playlists.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un peintre qui crée une œuvre d'art moderne.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche te poser une question sur ton passé professionnel.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 boissons gazeuses à base de plantes.",
    sipsA: 1,
    defiB: "Révèle le pire râteau que tu aies pris ou donné dans ta vie.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 12 squats complets en gardant les bras devant toi.",
    sipsA: 2,
    defiB: "Dis quel joueur tu contacterais en tout premier en cas de pépin financier.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un moteur de moto au démarrage.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche envoyer une émote absurde à ton contact préféré.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un gardien de but qui arrête un penalty décisif.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà gardé un objet appartenant à un ex par nostalgie.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 objets qu'on trouve dans un sac à main.",
    sipsA: 1,
    defiB: "Raconte le pire achat impulsif de vêtements que tu aies fait.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 10 pompes sur les genoux les mains très écartées.",
    sipsA: 2,
    defiB: "Laisse le groupe décider d'un mot que tu dois prononcer à la fin de chaque phrase.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le croassement d'une grenouille dans une mare.",
    sipsA: 2,
    defiB: "Dis quel est le joueur que tu penses être le plus romantique dans ce groupe.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de monter une côte très raide à vélo.",
    sipsA: 2,
    defiB: "Révèle la chose la plus déplacée que tu aies dite à un repas de famille.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 genres de musique populaires.",
    sipsA: 1,
    defiB: "Laisse la personne à ta droite regarder tes 3 dernières captures d'écran.",
    sipsB: 4,
  ),

  // --- 376 à 400 ---
  DefiPair(
    defiA: "Fais 15 squats rapides les mains derrière la tête.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà failli te faire attraper en train de tricher à un jeu.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un hélicoptère en approche.",
    sipsA: 2,
    defiB: "Raconte quelle est la pire habitude que ton/ta partenaire ou ex avait.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un boxeur qui s'entraîne devant son miroir.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite écrire un commentaire marrant sous une vidéo.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 animaux sauvages vivant dans la jungle.",
    sipsA: 1,
    defiB: "Dis quel joueur autour de la table a la personnalité la plus similaire à la tienne.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais la planche pendant 40 secondes sans bouger.",
    sipsA: 3,
    defiB: "Laisse la personne à ta gauche te choisir un faux prénom pour tout le reste de la partie.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le cri d'un hibou au fond des bois.",
    sipsA: 1,
    defiB: "Révèle quel a été ton plus grand moment de solitude en entreprise ou à l'école.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente d'enfiler un pull trop étroit.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà menti à un médecin pour avoir un arrêt ou une excuse.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 monuments historiques situés en France.",
    sipsA: 1,
    defiB: "Laisse le groupe lire l'historique de tes 3 derniers appels manqués.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 10 pompes régulières d'une traite.",
    sipsA: 2,
    defiB: "Raconte la pire gaffe amoureuse que tu aies commise par message.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le grognement d'un chien prêt à mordre son jouet.",
    sipsA: 2,
    defiB: "Dis au groupe quel joueur est le plus susceptible d'oublier ton anniversaire.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime un plongeur qui saute d'un grand plongeoir.",
    sipsA: 2,
    defiB: "Laisse la personne en face de toi te poser une question intime.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 viennoiseries feuilletées.",
    sipsA: 1,
    defiB: "Avoue quelle est la plus grande peur que tu aies pour ton avenir.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 12 squats sautés très dynamiques.",
    sipsA: 3,
    defiB: "Laisse ton voisin de gauche consulter ton temps d'écran hebdomadaire.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une fusée au décollage.",
    sipsA: 2,
    defiB: "Raconte la pire superstition à laquelle tu obéis parfois secrètement.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime une personne qui essaie de rattraper son chapeau qui vole.",
    sipsA: 2,
    defiB: "Révèle quel joueur autour de la table a selon toi le plus de charme.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 types de pâtes courtes.",
    sipsA: 1,
    defiB: "Laisse le groupe te donner un gage physique immédiat.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 8 fentes arrière alternées bien exécutées.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà dit du mal d'un ami pour te faire bien voir d'un autre.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le chant d'un rosignol au lever du jour.",
    sipsA: 1,
    defiB: "Dis quel est le plus gros mensonge qu'on t'ait fait croire pendant ton enfance.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un skieur de fond en plein effort.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite t'envoyer un message vocal sur ton propre téléphone.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 fruits d'hiver qu'on consomme en France.",
    sipsA: 1,
    defiB: "Raconte la pire dispute que tu aies eue avec un ami proche.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 10 pompes les mains écartées.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà espionné l'historique d'un ordinateur de travail.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le son d'un réveil mécanique qui sonne à tue-tête.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite regarder tes 3 derniers messages envoyés.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mime un bucheron qui abat un arbre géant.",
    sipsA: 2,
    defiB: "Dis quel joueur autour de la table te semble le plus généreux au quotidien.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 légumes qu'on utilise pour faire des frites ou poutine.",
    sipsA: 1,
    defiB: "Laisse la personne à ta gauche te poser une question sur tes ex.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 5 burpees complètes en criant 'Victoire !'.",
    sipsA: 3,
    defiB: "Laisse le groupe décider d'un gage ultime pour clore le jeu.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Fais 10 pompes puis 10 squats sans t'arrêter.",
    sipsA: 2,
    defiB: "Laisse le groupe lire ton tout dernier message envoyé sur Instagram.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite la démarche d'un crabe sur 3 mètres.",
    sipsA: 2,
    defiB: "Avoue quel est le pire mensonge que tu aies dit à un ami autour de cette table.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Cite 3 sports qui se jouent sur de la glace.",
    sipsA: 1,
    defiB: "Laisse ton voisin de droite choisir une photo de ta galerie à montrer aux autres.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un serveur qui renverse un plateau de verres en plein restaurant.",
    sipsA: 2,
    defiB: "Raconte la chose la plus embarrassante que tu aies faite devant un prof ou patron.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Parle avec une voix de robot pendant tout ton prochain tour.",
    sipsA: 2,
    defiB: "Envoie un emoji '❤️' au 5ème contact de ton répertoire téléphonique.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 marques de voitures françaises en moins de 5 secondes.",
    sipsA: 1,
    defiB: "Avoue quel joueur ici présent tu penses être le plus mauvais en drague.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais la planche pendant 45 secondes sans émettre un seul bruit.",
    sipsA: 3,
    defiB: "Laisse la personne à ta gauche poser une question intime à laquelle tu dois répondre.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le son d'une moto qui passe à toute vitesse.",
    sipsA: 2,
    defiB: "Révèle la recherche la plus bizarre présente dans ton historique Internet.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 15 Jumping Jacks en comptant très fort à voix haute.",
    sipsA: 2,
    defiB: "Laisse le groupe décider d'un surnom absurde que tu porteras tout le reste du jeu.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un chat qui essaie d'attraper un laser au sol.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà flirté avec quelqu'un uniquement pour obtenir un avantage.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 ustensiles de cuisine qui commencent par la lettre 'P'.",
    sipsA: 1,
    defiB: "Raconte le pires râteau amoureux que tu aies jamais pris de ta vie.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 12 squats sautés en gardant les mains derrière la tête.",
    sipsA: 3,
    defiB: "Laisse ton voisin de gauche lire la dernière note privée enregistrée sur ton téléphone.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un hélicoptère avec tes lèvres pendant 15 secondes.",
    sipsA: 2,
    defiB: "Dis franchement quel joueur autour de la table te semble le plus cachottier.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 animaux de la ferme qui pondent des œufs ou donnent du lait.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà utilisé la brosse à dents de quelqu'un d'autre sans le dire.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Fais 10 fentes avant alternées en gardant le dos bien droit.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite regarder l'application de messagerie de ton choix.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le rugissement d'un lion très en colère.",
    sipsA: 2,
    defiB: "Révèle le plus gros montant d'argent que tu aies perdu bêtement au jeu.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de marcher dans des talons aiguilles trop hauts.",
    sipsA: 2,
    defiB: "Raconte quelle est la pire habitude que tu aies quand tu es seul chez toi.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 capitales européennes qui commencent par une voyelle.",
    sipsA: 2,
    defiB: "Laisse le groupe composer une boisson mystère légère que tu dois boire.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 15 pompes sur les genoux les mains très écartées.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà fait semblant d'être malade pour annuler un rdv amical.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le chant d'un coq très tôt le matin.",
    sipsA: 2,
    defiB: "Dis quel joueur ici présent tu emmènerais en priorité sur une île déserte.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime un jardinier qui se fait attaquer par un essaim d'abeilles.",
    sipsA: 2,
    defiB: "Laisse la personne en face de toi t'écrire un mot discret sur le bras.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 types de pains disponibles en boulangerie.",
    sipsA: 1,
    defiB: "Raconte la pire dispute que tu aies eue pour une histoire stupide.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais la chaise contre le mur pendant 45 secondes sans bouger.",
    sipsA: 3,
    defiB: "Laisse ton voisin de droite poster une story absurde sur tes réseaux sociaux.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une tronçonneuse qui galère à démarrer.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà stalké les réseaux sociaux d'un ex pendant plus de 30 min.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 fruits d'été en moins de 5 secondes.",
    sipsA: 1,
    defiB: "Révèle quel a été le pire achat impulsif de toute ta vie.",
    sipsB: 3,
  ),

  // --- 426 à 450 ---
  DefiPair(
    defiA: "Fais 20 squats rapides en comptant très fort.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche regarder la corbeille de tes photos supprimées.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le cri d'une chouette effraie au milieu de la nuit.",
    sipsA: 2,
    defiB: "Raconte la pire disquette de drague qu'on t'ait sortie sur une appli ou en soirée.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un magicien qui rate son tour devant un grand public.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà triché à un jeu de société ou lors d'un examen important.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 super-héros appartenant à l'univers Marvel.",
    sipsA: 1,
    defiB: "Laisse ton voisin de gauche envoyer 'Tu fais quoi ?' à son contact de ton choix.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 10 pompes régulières de manière fluide.",
    sipsA: 2,
    defiB: "Dis franchement quel joueur autour de la table a selon toi le caractère le plus fort.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une voiture de police en pleine intervention.",
    sipsA: 2,
    defiB: "Raconte quelle est la plus grande honte que tu aies vécue aux urgences ou chez le médecin.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un skieur qui descend une piste très pentue au ralenti.",
    sipsA: 2,
    defiB: "Laisse le groupe choisir une vidéo honteuse que tu dois regarder devant tout le monde.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 boissons gazeuses populaires.",
    sipsA: 1,
    defiB: "Avoue quelle est la pire rumeur qu'on ait colportée sur toi dans ton passé.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 12 squats sautés très dynamiques.",
    sipsA: 3,
    defiB: "Laisse la personne à ta droite te donner un nouveau prénom pour les 3 prochains tours.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le croassement d'une grenouille au bord de l'eau.",
    sipsA: 2,
    defiB: "Révèle le plus gros mensonge que tu aies mis sur ton CV ou lors d'un entretien.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un joueur de tennis qui rate son service décisif.",
    sipsA: 2,
    defiB: "Dis quel joueur autour de la table est selon toi le plus généreux au quotidien.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 objets qu'on trouve dans un sac à dos d'école.",
    sipsA: 1,
    defiB: "Laisse ton voisin de droite lire la liste de tes contacts favoris sur ton téléphone.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 15 fentes arrière alternées bien exécutées.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà cassé quelque chose chez un ami sans jamais lui avouer.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le son d'un pistolet laser de science-fiction.",
    sipsA: 1,
    defiB: "Raconte la pire excuse que tu aies entendue pour justifier un retard.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de monter une pente très glissante.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche regarder ton temps d'écran quotidien.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 genres de films populaires.",
    sipsA: 1,
    defiB: "Dis quel est le joueur que tu choisirais pour partir en road-trip improvisé.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 10 pompes les mains serrées.",
    sipsA: 3,
    defiB: "Avoue quelle est la chanson la plus honteuse présente dans tes playlists.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Imite le miaulement d'un petit chaton timide.",
    sipsA: 1,
    defiB: "Laisse le groupe te poser une question intime à laquelle tu dois répondre sans hésiter.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mime un plongeur qui saute d'un grand plongeoir avec hésitation.",
    sipsA: 2,
    defiB: "Raconte ton plus grand souvenir d'échec cuisant dans un sport ou loisir.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 légumes verts en moins de 5 secondes.",
    sipsA: 1,
    defiB: "Laisse ton voisin de gauche choisir le filtre avec lequel tu dois prendre un selfie.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais la planche pendant 40 secondes les yeux fermés.",
    sipsA: 3,
    defiB: "Avoue si tu as déjà eu un retard au travail/cours à cause d'une soirée trop arrosée.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un hélicoptère en approche.",
    sipsA: 2,
    defiB: "Révèle la pire habitude que ton/ta partenaire ou ex avait.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un boxeur qui s'entraîne intensément devant son miroir.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite poster un commentaire rigolo sous une vidéo.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 animaux sauvages vivant en forêt européenne.",
    sipsA: 1,
    defiB: "Dis quel joueur autour de la table a la personnalité la plus similaire à la tienne.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 5 burpees complètes en comptant fort.",
    sipsA: 3,
    defiB: "Laisse le groupe décider d'un gage ultime que tu dois réaliser immédiatement.",
    sipsB: 5,
  ),

  // --- 451 à 475 ---
  DefiPair(
    defiA: "Fais 12 pompes sur les genoux les mains rapprochées.",
    sipsA: 2,
    defiB: "Raconte la fois où tu as fait la pire gaffe devant un groupe d'inconnus.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 marques de montres ou bijoux connues.",
    sipsA: 1,
    defiB: "Laisse la personne à ta gauche regarder tes 3 dernières vidéos likées sur TikTok/Insta.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le son d'un réveil numérique qui b звуit fort.",
    sipsA: 2,
    defiB: "Avoue quelle est la pire excuse que tu aies donnée pour ne pas sortir avec tes amis.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un archer qui décoche une flèche vers une cible éloignée.",
    sipsA: 2,
    defiB: "Révèle si tu as déjà eu un coup de cœur secret pour quelqu'un dans cette pièce.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Cite 3 pays qui ont un drapeau contenant la couleur bleue.",
    sipsA: 1,
    defiB: "Dis quel joueur ici présent te semble le plus ordonné dans sa vie.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 15 squats en portant un livre ou un objet sur la tête.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite écrire un message drôle sous la dernière vidéo d'un créateur.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le miaulement d'un chat apeuré.",
    sipsA: 1,
    defiB: "Raconte quelle est la pire bêtise que tu aies faite avec la voiture/vélo de quelqu'un.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un boxeur qui esquive les coups au ralenti.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà jeté un cadeau qu'on t'avait offert au lieu de le garder.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 ustensiles de cuisine indispensables.",
    sipsA: 1,
    defiB: "Laisse la personne à ta droite te donner un nouveau prénom pour les 3 prochains tours.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais la planche sur les bras pendant 40 secondes.",
    sipsA: 3,
    defiB: "Révèle quel a été le pire message que tu aies envoyé par erreur à quelqu'un.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une abeille coincée derrière une vitre.",
    sipsA: 2,
    defiB: "Dis quel joueur autour de la table est selon toi le plus spontané.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de marcher sur un sol verglacé.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche consulter les 3 dernières chansons écoutées dans ton lecteur.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 boissons gazeuses à base de fruits.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà menti sur le montant de tes dépenses à tes proches.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 10 pompes régulières sans vous arrêter.",
    sipsA: 2,
    defiB: "Raconte la pire habitude que tu aies développée pendant tes études ou ton travail.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le cri d'un singe très excité dans la jungle.",
    sipsA: 2,
    defiB: "Laisse le groupe décider d'une photo embarrassante à montrer à tout le monde.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un sommelier qui débouche et déguste une bouteille rare.",
    sipsA: 2,
    defiB: "Dis au groupe quel est le joueur avec qui tu t'entends le mieux ici.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 sports qui se pratiquent sur la neige ou la glace.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà utilisé un faux nom sur Internet ou sur une appli.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 15 squats en étendant les bras vers l'avant à chaque fois.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche te poser une question sur ton passé amoureux.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une sirène de voiture de police.",
    sipsA: 2,
    defiB: "Raconte quel est le pire film que tu aies vu au cinéma et pourquoi tu l'as détesté.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime un skieur nautique tiré par un bateau à grande vitesse.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite regarder la liste des applis installées sur ton téléphone.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 types de pains différents disponibles en boulangerie.",
    sipsA: 1,
    defiB: "Avoue quel est le joueur que tu penses être le plus bavard en soirée.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 10 jumping jacks en disant 'Hop' à chaque saut.",
    sipsA: 2,
    defiB: "Révèle la chose la plus puérile que tu fasses encore aujourd'hui.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le miaulement d'un chaton réclamant de la nourriture.",
    sipsA: 1,
    defiB: "Laisse la personne à ta droite t'envoyer un message vocal sur son propre téléphone.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de monter une côte à vélo.",
    sipsA: 2,
    defiB: "Dis quel est le plus grand regret que tu aies concernant ton parcours scolaire/pro.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 animaux sauvages vivant en forêt européenne.",
    sipsA: 1,
    defiB: "Laisse le groupe te poser une ultime question intime à laquelle tu dois répondre.",
    sipsB: 5,
  ),

  // --- 476 à 500 ---
  DefiPair(
    defiA: "Fais 8 fentes sautées alternées de manière fluide.",
    sipsA: 3,
    defiB: "Raconte la pire dispute que tu aies eue pour une histoire de jeu de société.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 marques de téléviseurs ou d'ordinateurs.",
    sipsA: 1,
    defiB: "Laisse la personne à ta gauche lire ton tout dernier message SMS envoyé.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une batteuse qui coupe du blé.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà fait semblant d'aimer un plat pour ne pas vexer l'hôte.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un alpiniste accroché à une paroi rocheuse très haute.",
    sipsA: 2,
    defiB: "Révèle quelle est ta plus grande phobie en matière d'insectes ou d'animaux.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 boissons chaudes qu'on sert au petit-déjeuner.",
    sipsA: 1,
    defiB: "Dis quel joueur autour de la table te semble le plus doué pour garder un secret.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 12 squats complets les mains sur les tempes.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite choisir une émote à poster sous la dernière photo de ton crush.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le grognement d'un chien défendant son os.",
    sipsA: 2,
    defiB: "Raconte la chose la plus ridicule pour laquelle tu t'es fait disputer par un prof.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de marcher dans des talons très hauts.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà eu un retard au travail/cours à cause d'une soirée trop arrosée.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 objets qu'on trouve sur un bureau de travail.",
    sipsA: 1,
    defiB: "Laisse la personne à ta droite te choisir un accessoire à porter sur la tête.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 10 pompes régulières sans marquer de pause.",
    sipsA: 2,
    defiB: "Révèle quel a été le pire râteau que tu aies infligé à quelqu'un.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un hélicoptère qui survole une ville.",
    sipsA: 2,
    defiB: "Dis quel joueur autour de la table est selon toi le plus mystérieux.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime un magicien qui rate complètement son tour de magie.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche consulter la liste de tes contacts favoris sur ton téléphone.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 desserts préparés avec du chocolat.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà espionné les conversations WhatsApp de quelqu'un d'autre.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 15 squats rapides les pieds écartés.",
    sipsA: 2,
    defiB: "Raconte le pire achat de vêtement que tu aies fait et que tu n'as jamais porté.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le croassement d'une grenouille au bord de l'eau.",
    sipsA: 2,
    defiB: "Laisse le groupe te donner un gage loufoque pour la fin du jeu.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un surfeur qui tombe à l'eau de façon théâtrale.",
    sipsA: 2,
    defiB: "Dis quel est le joueur que tu choisirais pour faire une équipe dans un jeu télévisé.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 fruits d'automne ou d'hiver.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà dit une grosse bêtise lors d'un entretien d'embauche.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 10 pompes sur les poings ou sur les genoux.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche poser une question gênante à laquelle tu dois répondre.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le son d'un réveil mécanique qui sonne fort.",
    sipsA: 2,
    defiB: "Raconte la pire gaffe que tu aies faite en envoyant un message à la mauvaise personne.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de couper du bois avec une hache lourde.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite regarder ton temps d'écran hebdomadaire.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 sports individuels pratiqués en compétition.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà menti à un ami pour ne pas lui prêter un objet/argent.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 20 petits sauts sur place les bras levés.",
    sipsA: 2,
    defiB: "Révèle quel a été le pire rendez-vous amoureux de toute ta vie.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le miaulement d'un chat très câlin.",
    sipsA: 1,
    defiB: "Laisse la personne à ta droite t'inventer une punition amicale si tu perds.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un pilote d'avion traversant une zone de fortes turbulences.",
    sipsA: 2,
    defiB: "Dis au groupe quel joueur est selon toi le plus susceptible de devenir très riche.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 5 burpees complètes en criant 'Victoire !'.",
    sipsA: 3,
    defiB: "Laisse le groupe décider d'un gage ultime pour clore le jeu.",
    sipsB: 5,
  ),

  // --- 501 à 525 ---
  DefiPair(
    defiA: "Fais 15 squats rapides les mains croisées sur la poitrine.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite envoyer un emoji absurde à ton dernier contact.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 marques de soda à base d'agrumes.",
    sipsA: 1,
    defiB: "Raconte la pire honte que tu aies vécue pendant une soirée trop arrosée.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le son d'une alarme de voiture en pleine nuit.",
    sipsA: 2,
    defiB: "Avoue quelle est la pire habitude physique que tu essaies de cacher.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un patineur sur glace qui fait une figure ratée.",
    sipsA: 2,
    defiB: "Laisse le groupe lire l'intitulé des 3 derniers mails dans ta boîte.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 objets qu'on trouve dans une trousse d'école.",
    sipsA: 1,
    defiB: "Dis quel joueur autour de la table te semble le plus cachottier.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 10 pompes les mains très rapprochées.",
    sipsA: 3,
    defiB: "Révèle le plus gros mensonge que tes proches croient encore sur toi.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le cri d'un dindon stressé.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche consulter la liste de tes contacts récents.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de déboucher un évier avec une ventouse.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà flirté avec le/la partenaire d'un ami.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Cite 3 sports pratiqués avec une raquette.",
    sipsA: 1,
    defiB: "Raconte ton pire souvenir de vacances gâchées.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais la chaise contre le mur pendant 40 secondes.",
    sipsA: 3,
    defiB: "Laisse la personne à ta gauche te donner un nouveau prénom pour 3 tours.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un hélicoptère en vol stationnaire.",
    sipsA: 2,
    defiB: "Dis quel joueur est selon toi le plus susceptible de devenir célèbre.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime un cuisinier en panique qui fait brûler un plat.",
    sipsA: 2,
    defiB: "Laisse le groupe regarder les 3 derniers comptes cherchés sur ton téléphone.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 légumes d'été qu'on mange en salade.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà menti à un médecin ou un prof pour avoir un justificatif.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 12 squats sautés très hauts.",
    sipsA: 3,
    defiB: "Révèle la pire rumeur qu'on ait racontée sur toi dans ton passé.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le miaulement d'un chat exigeant.",
    sipsA: 1,
    defiB: "Laisse ton voisin de droite poster une story absurde sur tes réseaux.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mime un skieur qui descend une piste noire très pentue.",
    sipsA: 2,
    defiB: "Dis au groupe quel joueur te semble être le plus mystérieux.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 marques de téléphones portables connues.",
    sipsA: 1,
    defiB: "Avoue quel a été le pire achat impulsif de ta vie.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 10 pompes régulières sans marquer de pause.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite te poser une question gênante.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un pistolet laser en plein tir.",
    sipsA: 1,
    defiB: "Raconte la pire dispute que tu aies eue pour une futilité.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un jardinier qui tente de couper une haie trop haute.",
    sipsA: 2,
    defiB: "Laisse le groupe choisir une photo de ta galerie à montrer aux autres.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 fruits d'automne disponibles sur le marché.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà dit une grosse gaffe devant ta belle-famille.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 15 jumping jacks en comptant très fort.",
    sipsA: 2,
    defiB: "Révèle quelle est ta plus grande phobie en matière de relations amoureuses.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le son d'un réveil matin très strident.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche regarder la liste de tes contacts favoris.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un boxeur à l'entraînement intensif.",
    sipsA: 2,
    defiB: "Dis quel joueur autour de la table est selon toi le plus spontané.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 types de pains vendus en boulangerie.",
    sipsA: 1,
    defiB: "Laisse le groupe décider d'un gage immédiat pour toi.",
    sipsB: 4,
  ),

  // --- 526 à 550 ---
  DefiPair(
    defiA: "Fais 8 fentes sautées alternées.",
    sipsA: 3,
    defiB: "Raconte la pire anecdote d'embauche que tu aies vécue.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 langues parlées en Amérique du Sud.",
    sipsA: 1,
    defiB: "Laisse ton voisin de droite lire le dernier SMS privé reçu sur ton téléphone.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un moteur de Formule 1 en plein virage.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà triché à un jeu de société ce soir.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un archer qui vise une cible très éloignée.",
    sipsA: 2,
    defiB: "Révèle le pire râteau amoureux que tu aies jamais pris.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 monuments historiques français célèbres.",
    sipsA: 1,
    defiB: "Dis quel joueur autour de la table a la meilleure garde-robe.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 10 pompes sur les poings.",
    sipsA: 3,
    defiB: "Laisse la personne à ta gauche t'inventer une punition amicale.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le chant d'un rosignol au lever du jour.",
    sipsA: 1,
    defiB: "Raconte la chose la plus ridicule qui t'ait fait pleurer de rire.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un plongeur qui saute d'un grand plongeoir.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà espionné l'historique d'un ami.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 boissons chaudes du petit-déjeuner.",
    sipsA: 1,
    defiB: "Laisse le groupe lire l'intitulé de tes 3 dernières notes privées.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais la planche pendant 30 secondes en fermant les yeux.",
    sipsA: 2,
    defiB: "Révèle le plus grand regret que tu aies de ces derniers mois.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le croassement d'un corbeau sur un arbre.",
    sipsA: 2,
    defiB: "Dis quel joueur tu choisirais pour faire une coloc avec toi.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de marcher sur des braises chaudes.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche envoyer une émote absurde à ton contact préféré.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 sports individuels pratiqués en compétition.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà gardé un objet appartenant à un ex.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 15 squats en gardant les mains sur les épaules.",
    sipsA: 2,
    defiB: "Raconte la pire gaffe que tu aies faite sur un groupe WhatsApp.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le son d'un hélicoptère au décollage.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite te poser une question sur ton passé amoureu.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un magicien dont le tour rate complètement.",
    sipsA: 2,
    defiB: "Dis au groupe quel joueur est selon toi le plus généreux.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 animaux de la forêt européenne.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà menti sur ton âge pour entrer quelque part.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 10 pompes régulières sans marquer de pause.",
    sipsA: 2,
    defiB: "Laisse le groupe te donner un mot à répéter 3 fois par phrase.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le grognement d'un ours en colère.",
    sipsA: 2,
    defiB: "Raconte le pires achat impulsif que tu aies fait sur Internet.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un peintre créant une œuvre moderne.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite regarder la corbeille de tes photos supprimées.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 friandises sucrées vendues en boulangerie.",
    sipsA: 1,
    defiB: "Avoue la pire superstition à laquelle tu obéis parfois.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 20 petits sauts sur place les bras levés.",
    sipsA: 2,
    defiB: "Révèle quelle est ta plus grande insécurité physique.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le miaulement d'un chat très câlin.",
    sipsA: 1,
    defiB: "Laisse la personne à ta gauche te coiffer avec de l'eau.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un pilote traversant une forte zone de turbulences.",
    sipsA: 2,
    defiB: "Dis quel est le joueur que tu penses être le plus romantique.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 5 burpees complètes en criant 'C'est bon !'.",
    sipsA: 3,
    defiB: "Laisse le groupe décider d'un gage ultime pour clore le jeu.",
    sipsB: 5,
  ),

  // --- 551 à 575 ---
  DefiPair(
    defiA: "Fais 12 pompes sur les genoux les mains très écartées.",
    sipsA: 2,
    defiB: "Raconte la pire honte que tu aies vécue devant ton/ta belle-famille.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Cite 3 marques de vêtements de sport populaires.",
    sipsA: 1,
    defiB: "Laisse la personne à ta gauche lire ton tout dernier message SMS envoyé.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le son d'un réveil mécanique qui sonne fort.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà fait semblant d'aimer un plat pour ne pas vexer l'hôte.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un alpiniste accroché à une paroi rocheuse très haute.",
    sipsA: 2,
    defiB: "Révèle quelle est ta plus grande phobie en matière d'insectes ou d'animaux.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 boissons chaudes qu'on sert au petit-déjeuner.",
    sipsA: 1,
    defiB: "Dis quel joueur autour de la table te semble le plus doué pour garder un secret.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 12 squats complets les mains sur les tempes.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite choisir une émote à poster sous la dernière photo de ton crush.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le grognement d'un chien défendant son os.",
    sipsA: 2,
    defiB: "Raconte la chose la plus ridicule pour laquelle tu t'es fait disputer par un prof.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de marcher dans des talons très hauts.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà eu un retard au travail/cours à cause d'une soirée trop arrosée.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 objets qu'on trouve sur un bureau de travail.",
    sipsA: 1,
    defiB: "Laisse la personne à ta droite te choisir un accessoire à porter sur la tête.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 10 pompes régulières sans marquer de pause.",
    sipsA: 2,
    defiB: "Révèle quel a été le pire râteau que tu aies infligé à quelqu'un.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un hélicoptère qui survole une ville.",
    sipsA: 2,
    defiB: "Dis quel joueur autour de la table est selon toi le plus mystérieux.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime un magicien qui rate complètement son tour de magie.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche consulter la liste de tes contacts favoris sur ton téléphone.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 desserts préparés avec du chocolat.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà espionné les conversations WhatsApp de quelqu'un d'autre.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 15 squats rapides les pieds écartés.",
    sipsA: 2,
    defiB: "Raconte le pire achat de vêtement que tu aies fait et que tu n'as jamais porté.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le croassement d'une grenouille au bord de l'eau.",
    sipsA: 2,
    defiB: "Laisse le groupe te donner un gage loufoque pour la fin du jeu.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un surfeur qui tombe à l'eau de façon théâtrale.",
    sipsA: 2,
    defiB: "Dis quel est le joueur que tu choisirais pour faire une équipe dans un jeu télévisé.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 fruits d'automne ou d'hiver.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà dit une grosse bêtise lors d'un entretien d'embauche.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 10 pompes sur les poings ou sur les genoux.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche poser une question gênante à laquelle tu dois répondre.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le son d'un réveil mécanique qui sonne fort.",
    sipsA: 2,
    defiB: "Raconte la pire gaffe que tu aies faite en envoyant un message à la mauvaise personne.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de couper du bois avec une hache lourde.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite regarder ton temps d'écran hebdomadaire.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 sports individuels pratiqués en compétition.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà menti à un ami pour ne pas lui prêter un objet/argent.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 20 petits sauts sur place les bras levés.",
    sipsA: 2,
    defiB: "Révèle quel a été le pire rendez-vous amoureux de toute ta vie.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le miaulement d'un chat très câlin.",
    sipsA: 1,
    defiB: "Laisse la personne à ta droite t'inventer une punition amicale si tu perds.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un pilote d'avion traversant une zone de fortes turbulences.",
    sipsA: 2,
    defiB: "Dis au groupe quel joueur est selon toi le plus susceptible de devenir très riche.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 5 burpees complètes en criant 'Victoire !'.",
    sipsA: 3,
    defiB: "Laisse le groupe décider d'un gage ultime pour clore le jeu.",
    sipsB: 5,
  ),

  // --- 576 à 600 ---
  DefiPair(
    defiA: "Fais 10 pompes régulières de manière fluide.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite consulter ton application de messagerie au choix.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 marques de boissons énergisantes connues.",
    sipsA: 1,
    defiB: "Raconte la pire honte que tu aies vécue lors d'une soirée trop arrosée.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le son d'une alarme de voiture en pleine nuit.",
    sipsA: 2,
    defiB: "Avoue quelle est la pire habitude physique que tu essaies de cacher.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un patineur sur glace qui fait une figure ratée.",
    sipsA: 2,
    defiB: "Laisse le groupe lire l'intitulé des 3 derniers mails dans ta boîte.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 objets qu'on trouve dans une trousse d'école.",
    sipsA: 1,
    defiB: "Dis quel joueur autour de la table te semble le plus cachottier.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 10 pompes les mains très rapprochées.",
    sipsA: 3,
    defiB: "Révèle le plus gros mensonge que tes proches croient encore sur toi.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le cri d'un dindon stressé.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche consulter la liste de tes contacts récents.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de déboucher un évier avec une ventouse.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà flirté avec le/la partenaire d'un ami.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Cite 3 sports pratiqués avec une raquette.",
    sipsA: 1,
    defiB: "Raconte ton pire souvenir de vacances gâchées.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais la chaise contre le mur pendant 40 secondes.",
    sipsA: 3,
    defiB: "Laisse la personne à ta gauche te donner un nouveau prénom pour 3 tours.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un hélicoptère en vol stationnaire.",
    sipsA: 2,
    defiB: "Dis quel joueur est selon toi le plus susceptible de devenir célèbre.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime un cuisinier en panique qui fait brûler un plat.",
    sipsA: 2,
    defiB: "Laisse le groupe regarder les 3 derniers comptes cherchés sur ton téléphone.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 légumes d'été qu'on mange en salade.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà menti à un médecin ou un prof pour avoir un justificatif.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 12 squats sautés très hauts.",
    sipsA: 3,
    defiB: "Révèle la pire rumeur qu'on ait racontée sur toi dans ton passé.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le miaulement d'un chat exigeant.",
    sipsA: 1,
    defiB: "Laisse ton voisin de droite poster une story absurde sur tes réseaux.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mime un skieur qui descend une piste noire très pentue.",
    sipsA: 2,
    defiB: "Dis au groupe quel joueur te semble être le plus mystérieux.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 marques de téléphones portables connues.",
    sipsA: 1,
    defiB: "Avoue quel a été le pire achat impulsif de ta vie.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 10 pompes régulières sans marquer de pause.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite te poser une question gênante.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un pistolet laser en plein tir.",
    sipsA: 1,
    defiB: "Raconte la pire dispute que tu aies eue pour une futilité.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un jardinier qui tente de couper une haie trop haute.",
    sipsA: 2,
    defiB: "Laisse le groupe choisir une photo de ta galerie à montrer aux autres.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 fruits d'automne disponibles sur le marché.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà dit une grosse gaffe devant ta belle-famille.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 15 jumping jacks en comptant très fort.",
    sipsA: 2,
    defiB: "Révèle quelle est ta plus grande phobie en matière de relations amoureuses.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le son d'un réveil matin très strident.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche regarder la liste de tes contacts favoris.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un boxeur à l'entraînement intensif.",
    sipsA: 2,
    defiB: "Dis quel joueur autour de la table est selon toi le plus spontané.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 types de pains vendus en boulangerie.",
    sipsA: 1,
    defiB: "Laisse le groupe décider d'un gage ultime pour clore le jeu.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Fais une critique culinaire dramatique de 30 secondes sur un simple verre d'eau.",
    sipsA: 2,
    defiB: "Prends un accent de méchant de film et explique au groupe ton 'plan pour conquérir le monde'.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Vends une chaussette usée au joueur de ton choix comme si c'était un produit de luxe.",
    sipsA: 2,
    defiB: "Appelle un contact au hasard et demande-lui : 'Est-ce que le paquet a été livré ?' puis raccroche.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Fais comme si tu étais un commentateur de catch sur les faits et gestes du joueur à ta droite.",
    sipsA: 2,
    defiB: "Laisse le groupe modifier le prénom d'un de tes contacts par 'Mon Petit Sucre'.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime une personne qui essaie de cacher qu'elle vient de marcher dans une crotte de chien.",
    sipsA: 2,
    defiB: "Raconte la pire théorie du complot à laquelle tu as failli croire un jour.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais semblant d'être un robot en panne de batterie au milieu de la pièce.",
    sipsA: 2,
    defiB: "Avoue quel est le pire mensonge que tu aies proféré pour rompre avec quelqu'un.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mets un objet sur ta tête et fais un tour complet de la pièce sans le faire tomber.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche écrire un statut embarrassant sur tes réseaux.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une imprimante en train de bourrer le papier pendant 15 secondes.",
    sipsA: 2,
    defiB: "Dis franchement quel est le joueur ici que tu penses être le plus susceptible de mentir.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Donne un cours de fitness improvisé de 20 secondes à tous les joueurs autour de la table.",
    sipsA: 2,
    defiB: "Révèle la pire habitude d'hygiène que tu as quand tu es seul chez toi.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un chirurgien très stressé pendant une opération à cœur ouvert.",
    sipsA: 2,
    defiB: "Laisse le joueur à ta droite lire le sujet de tes 3 derniers mails reçus.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 rappeurs français en moins de 5 secondes.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà flirté avec une personne uniquement pour la rendre utile à ton travail/projet.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais une démonstration de salsa tout seul pendant 20 secondes au milieu de la pièce.",
    sipsA: 2,
    defiB: "Laisse le groupe décider d'un gage physique immédiat pour toi.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le cri d'une mouette qui vole la nourriture d'un touriste sur la plage.",
    sipsA: 2,
    defiB: "Raconte la pire honte que tes parents t'ont faite subir devant des amis.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime une personne qui se fait attaquer par une abeille imaginaire en plein entretien.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche envoyer un emoji '💩' à la dernière personne avec qui tu as discuté.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 15 squats en tenant les oreilles du joueur à ta droite (s'il accepte).",
    sipsA: 3,
    defiB: "Avoue quelle est la personne dans ce groupe dont le style vestimentaire te plaît le moins.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 créateurs de contenu sur YouTube/Twitch très connus.",
    sipsA: 1,
    defiB: "Montre au groupe la vidéo la plus bizarre stockée dans tes enregistrements.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite une personne âgée qui essaie de comprendre comment fonctionne TikTok.",
    sipsA: 2,
    defiB: "Raconte la plus grosse bêtise de ton enfance que tes parents ignorent encore.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais le pont ou essaie de toucher tes talons pendant 15 secondes.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite regarder ton temps d'écran hebdomadaire au complet.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime une personne bloquée dans un toboggan aquatique au milieu du parcours.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà triché à un examen important ou lors d'un concours.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Parle uniquement en chuchotant de manière mystérieuse pendant 2 tours.",
    sipsA: 2,
    defiB: "Envoie 'J'ai un secret à te raconter...' au 3ème contact de ton répertoire.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Cite 3 marques de baskets que tu n'as jamais portées.",
    sipsA: 1,
    defiB: "Révèle la somme d'argent la plus absurde que tu aies dépensée pour un objet inutile.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 10 pompes en comptant à haute voix dans une langue étrangère.",
    sipsA: 2,
    defiB: "Laisse le groupe lire l'intitulé des 3 derniers dossiers ou notes sur ton téléphone.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une fusée au décollage avec un compte à rebours.",
    sipsA: 2,
    defiB: "Dis quel joueur autour de la table est selon toi le plus rancunier en amitié.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un catcheur qui fait son entrée sur le ring avec une musique imaginaire.",
    sipsA: 2,
    defiB: "Raconte quel a été le pire rendez-vous amoureux de toute ta vie.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 animaux sauvages qui vivent dans l'Océan Indien.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà dit du mal d'un ami présent pour te faire bien voir d'un autre.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Fais 20 petits sauts sur une seule leg sans perdre l'équilibre.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche te poser une question sur ton passé intime.",
    sipsB: 4,
  ),

  // --- 626 à 650 : Défis Visuels, Téléphone & Réseaux ---
  DefiPair(
    defiA: "Propose un toast poétique à la boisson de la personne en face de toi.",
    sipsA: 1,
    defiB: "Laisse ton voisin de gauche choisir ton fond d'écran pour les prochaines 24h.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 10 squats en maintenant un coussin ou un objet au-dessus de ta tête.",
    sipsA: 2,
    defiB: "Révèle la photo la plus désavantageuse stockée dans la galerie de ton téléphone.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite la voix du GPS qui s'énerve parce que le conducteur s'est trompé de route.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà utilisé le compte de streaming de quelqu'un sans son accord.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un skieur qui tente d'éviter un arbre au dernier moment.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite parcourir tes abonnements récents sur Insta/TikTok.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 ingrédients d'un vrai burger américain classique.",
    sipsA: 1,
    defiB: "Raconte la pire dispute que tu aies eue avec un membre de ta famille.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 12 pompes les mains surélevées sur un meuble ou une chaise stable.",
    sipsA: 2,
    defiB: "Laisse le groupe composer une boisson bizarre avec 3 ingrédients que tu dois goûter.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le cri d'un coq au lever du jour à plein poumon.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà gardé un secret qui a failli détruire une amitié.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente d'attraper une feuille volante sous un vent violent.",
    sipsA: 2,
    defiB: "Dis au groupe quel est selon toi le plus gros défaut du joueur à ta droite.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 consoles de jeux vidéo sorties avant l'an 2010.",
    sipsA: 1,
    defiB: "Laisse ton voisin de droite envoyer un vocal amusant au contact de ton choix.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais la chaise contre le mur pendant 45 secondes sans bouger.",
    sipsA: 3,
    defiB: "Raconte la pire excuse que tu aies donnée pour éviter de venir à un événement.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un pneu qui se dégonfle très lentement.",
    sipsA: 1,
    defiB: "Avoue quelle est la recherche la plus gênante présente dans ton historique Google.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un serveur de restaurant gastronomique très snob qui conseille un plat.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche regarder la corbeille de tes photos supprimées.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 genres littéraires ou cinématographiques.",
    sipsA: 1,
    defiB: "Révèle quel a été ton pire achat impulsif de vêtements sur Internet.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 15 squats rapides sans t'arrêter.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà fait semblant de ne pas voir quelqu'un dans la rue pour l'esquiver.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le son d'une sirène de pompier avec la bouche.",
    sipsA: 2,
    defiB: "Laisse le groupe te donner un faux surnom que tu devras utiliser pour le reste du jeu.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un gardien de but qui arrête un penalty décisif au football.",
    sipsA: 2,
    defiB: "Raconte quel est le plus gros mensonge qu'on t'ait fait croire pendant ton enfance.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 ustensiles de cuisine qu'on trouve dans un tiroir.",
    sipsA: 1,
    defiB: "Dis quel joueur autour de la table te semble être le plus calme en situation de crise.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 10 pompes sur les genoux les mains très rapprochées.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite te poser 2 questions gênantes.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le miaulement d'un chat très en colère.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà menti à propos de tes compétences pour impressionner.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un joueur de bowling qui fait un strike puis fête sa victoire.",
    sipsA: 2,
    defiB: "Révèle quelle est la pire habitude que ton/ta partenaire ou ex avait.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 marques de téléphones portables.",
    sipsA: 1,
    defiB: "Laisse ton voisin de gauche consulter la liste de tes contacts favoris.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 20 Jumping Jacks en comptant très fort.",
    sipsA: 2,
    defiB: "Raconte la pire gaffe que tu aies faite sur un groupe WhatsApp.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un réveil matin très strident.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà espionné les conversations de quelqu'un d'autre.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un alpiniste accroché à une paroi rocheuse très haute.",
    sipsA: 2,
    defiB: "Laisse la personne en face de toi te donner un gage immédiat.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 boissons chaudes qu'on sert au petit-déjeuner.",
    sipsA: 1,
    defiB: "Laisse le groupe décider d'un gage ultime pour clore le jeu.",
    sipsB: 5,
  ),

  // --- 651 à 675 : Absurdes & Épreuves Physiques légères ---
  DefiPair(
    defiA: "Fais 12 squats complets en gardant les bras tendus devant toi.",
    sipsA: 2,
    defiB: "Raconte la pire disquette de drague que tu aies jamais sortie.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 pays qui ont un drapeau contenant la couleur jaune.",
    sipsA: 1,
    defiB: "Laisse la personne à ta gauche regarder les 3 dernières vidéos vues sur ton téléphone.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le bruit d'une tronçonneuse en plein travail.",
    sipsA: 2,
    defiB: "Avoue quel a été le pire râteau que tu aies donné à quelqu'un.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime un mime coincé dans une boîte en verre invisible.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite choisir une émote à envoyer à ton crush.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Cite 3 légumes qu'on utilise souvent pour faire une soupe.",
    sipsA: 1,
    defiB: "Dis quel joueur autour de la table te semble le plus généreux.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 10 pompes régulières de manière fluide.",
    sipsA: 2,
    defiB: "Révèle le plus gros mensonge que tu aies raconté à tes parents.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le croassement d'une grenouille au bord d'un étang.",
    sipsA: 1,
    defiB: "Laisse la personne à ta droite poster un commentaire sous une vidéo au hasard.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de couper du bois avec une hache lourde.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà dit une grosse bêtise lors d'un entretien d'embauche.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 objets qu'on trouve dans une chambre à coucher.",
    sipsA: 1,
    defiB: "Raconte quelle est la pire habitude physique que tu essaies de cacher.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais la planche pendant 35 secondes en fermant les yeux.",
    sipsA: 3,
    defiB: "Laisse ton voisin de gauche lire le dernier SMS privé reçu sur ton téléphone.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le son d'un hélicoptère qui survole une forêt.",
    sipsA: 2,
    defiB: "Dis quel joueur autour de la table te semble le plus spontané.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime un magicien dont le tour rate complètement.",
    sipsA: 2,
    defiB: "Avoue quelle est la chanson la plus honteuse présente dans tes playlists.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 fruits d'automne disponibles sur le marché.",
    sipsA: 1,
    defiB: "Laisse la personne à ta gauche te poser une question sur ton passé amoureux.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 15 squats rapides les pieds écartés.",
    sipsA: 2,
    defiB: "Révèle le pire achat impulsif de vêtements que tu aies fait.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le cri d'un hibou au fond d'un bois sombre.",
    sipsA: 1,
    defiB: "Laisse le groupe te donner un gage amical pour le prochain tour.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un surfeur qui tombe à l'eau de façon très théâtrale.",
    sipsA: 2,
    defiB: "Dis quel joueur tu choisirais pour faire une équipe dans un jeu télévisé.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 sports d'équipe pratiqués aux Jeux Olympiques.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà menti à un ami pour ne pas lui prêter un objet/argent.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 10 pompes sur les poings ou sur les genoux.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite regarder ton temps d'écran hebdomadaire.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le son d'un réveil mécanique qui sonne fort.",
    sipsA: 2,
    defiB: "Raconte la pire gaffe que tu aies faite en envoyant un message à la mauvaise personne.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de monter une côte très raide à vélo.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite t'inventer une punition amicale si tu perds.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Cite 3 types de viandes ou poissons populaires.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà fait tombé un objet cher et l'as reposé comme si de rien n'était.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 20 petits sauts sur place les bras levés.",
    sipsA: 2,
    defiB: "Révèle quel a été le pire rendez-vous amoureux de toute ta vie.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le miaulement d'un chat très câlin.",
    sipsA: 1,
    defiB: "Laisse le groupe lire la dernière conversation privée que tu as eue.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mime un pilote d'avion traversant une forte zone de turbulences.",
    sipsA: 2,
    defiB: "Dis au groupe quel joueur est selon toi le plus susceptible de devenir très riche.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Fais 5 burpees complètes en criant 'Terminé !'.",
    sipsA: 3,
    defiB: "Laisse le groupe décider d'un gage ultime pour clore la partie.",
    sipsB: 5,
  ),

  // --- 676 à 700 : Culture générale, Défis de voix & Gestuel ---
  DefiPair(
    defiA: "Fais 10 pompes régulières sans marquer de pause.",
    sipsA: 2,
    defiB: "Laisse ton voisin de droite consulter ton application de messagerie au choix.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 marques de boissons énergisantes connues.",
    sipsA: 1,
    defiB: "Raconte la pire honte que tu aies vécue lors d'une soirée trop arrosée.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le son d'une alarme de voiture en pleine nuit.",
    sipsA: 2,
    defiB: "Avoue quelle est la pire habitude physique que tu essaies de cacher.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un patineur sur glace qui fait une figure ratée.",
    sipsA: 2,
    defiB: "Laisse le groupe lire l'intitulé des 3 derniers mails dans ta boîte.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 objets qu'on trouve dans une trousse d'école.",
    sipsA: 1,
    defiB: "Dis quel joueur autour de la table te semble le plus cachottier.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 10 pompes les mains très rapprochées.",
    sipsA: 3,
    defiB: "Révèle le plus gros mensonge que tes proches croient encore sur toi.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Imite le cri d'un dindon stressé.",
    sipsA: 2,
    defiB: "Laisse ton voisin de gauche consulter la liste de tes contacts récents.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Mime une personne qui tente de déboucher un évier avec une ventouse.",
    sipsA: 2,
    defiB: "Avoue si tu as déjà flirté avec le/la partenaire d'un ami.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Cite 3 sports pratiqués avec une raquette.",
    sipsA: 1,
    defiB: "Raconte ton pire souvenir de vacances gâchées.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais la chaise contre le mur pendant 40 secondes.",
    sipsA: 3,
    defiB: "Laisse la personne à ta gauche te donner un nouveau prénom pour 3 tours.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un hélicoptère en vol stationnaire.",
    sipsA: 2,
    defiB: "Dis quel joueur est selon toi le plus susceptible de devenir célèbre.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Mime un cuisinier en panique qui fait brûler un plat.",
    sipsA: 2,
    defiB: "Laisse le groupe regarder les 3 derniers comptes cherchés sur ton téléphone.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 légumes d'été qu'on mange en salade.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà menti à un médecin ou un prof pour avoir un justificatif.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 12 squats sautés très hauts.",
    sipsA: 3,
    defiB: "Révèle la pire rumeur qu'on ait racontée sur toi dans ton passé.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le miaulement d'un chat exigeant.",
    sipsA: 1,
    defiB: "Laisse ton voisin de droite poster une story absurde sur tes réseaux.",
    sipsB: 5,
  ),
  DefiPair(
    defiA: "Mime un skieur qui descend une piste noire très pentue.",
    sipsA: 2,
    defiB: "Dis au groupe quel joueur te semble être le plus mystérieux.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 marques de téléphones portables connues.",
    sipsA: 1,
    defiB: "Avoue quel a été le pire achat impulsif de ta vie.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Fais 10 pompes régulières sans marquer de pause.",
    sipsA: 2,
    defiB: "Laisse la personne à ta droite te poser une question gênante.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Imite le bruit d'un pistolet laser en plein tir.",
    sipsA: 1,
    defiB: "Raconte la pire dispute que tu aies eue pour une futilité.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un jardinier qui tente de couper une haie trop haute.",
    sipsA: 2,
    defiB: "Laisse le groupe choisir une photo de ta galerie à montrer aux autres.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Cite 3 fruits d'automne disponibles sur le marché.",
    sipsA: 1,
    defiB: "Avoue si tu as déjà dit une grosse gaffe devant ta belle-famille.",
    sipsB: 4,
  ),
  DefiPair(
    defiA: "Fais 15 jumping jacks en comptant très fort.",
    sipsA: 2,
    defiB: "Révèle quelle est ta plus grande phobie en matière de relations amoureuses.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Imite le son d'un réveil matin très strident.",
    sipsA: 2,
    defiB: "Laisse la personne à ta gauche regarder la liste de tes contacts favoris.",
    sipsB: 3,
  ),
  DefiPair(
    defiA: "Mime un boxeur à l'entraînement intensif.",
    sipsA: 2,
    defiB: "Dis quel joueur autour de la table est selon toi le plus spontané.",
    sipsB: 2,
  ),
  DefiPair(
    defiA: "Cite 3 types de pains vendus en boulangerie.",
    sipsA: 1,
    defiB: "Laisse le groupe décider d'un gage ultime pour clore le jeu.",
    sipsB: 5,
  ),
];

// ==========================================
// 2. ÉCRAN DE CONFIGURATION DES JOUEURS
// ==========================================
class DefiOuLautreSetupScreen extends StatefulWidget {
  const DefiOuLautreSetupScreen({super.key});

  @override
  State<DefiOuLautreSetupScreen> createState() => _DefiOuLautreSetupScreenState();
}

class _DefiOuLautreSetupScreenState extends State<DefiOuLautreSetupScreen> {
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
          content: const Text('Il faut au moins 2 joueurs pour jouer à Ce Défi ou L\'Autre !'),
          backgroundColor: const Color(0xFFFF5722),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DefiOuLautreGameBoard(initialPlayers: _players),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text(
          '🎭 Configuration Défi ou L\'Autre',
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
                border: Border.all(color: const Color(0xFFFF5722).withValues(alpha: 0.5)),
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
                    icon: const Icon(Icons.add_circle, color: Color(0xFFFF5722), size: 32),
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
                              backgroundColor: const Color(0xFFFF5722),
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
                  backgroundColor: const Color(0xFFFF5722),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _startGame,
                child: const Text(
                  'COMMENCER LA SOIRÉE 🎭',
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
class DefiOuLautreGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  const DefiOuLautreGameBoard({super.key, required this.initialPlayers});

  @override
  State<DefiOuLautreGameBoard> createState() => _DefiOuLautreGameBoardState();
}

class _DefiOuLautreGameBoardState extends State<DefiOuLautreGameBoard> {
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};

  int _currentPlayerIndex = 0;
  late DefiPair _currentPair;

  bool _isMysteryRevealed = false; // Vrai si le joueur a cliqué "TENTER L'AUTRE"
  bool _hasChosenChoice = false; // Vrai dès qu'une décision d'attaque a été prise

  @override
  void initState() {
    super.initState();
    _players = List.from(widget.initialPlayers);
    for (var p in _players) {
      _sipsTracker[p] = 0;
    }
    _pickNewPair();
  }

  void _pickNewPair() {
    setState(() {
      _currentPair = defiPairsBank[Random().nextInt(defiPairsBank.length)];
      _isMysteryRevealed = false;
      _hasChosenChoice = false;
    });
  }

  void _nextPlayer() {
    setState(() {
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
      _pickNewPair();
    });
  }

  void _acceptDefiA() {
    setState(() {
      _hasChosenChoice = true;
      _isMysteryRevealed = false;
    });
  }

  void _chooseMysteryDefiB() {
    setState(() {
      _hasChosenChoice = true;
      _isMysteryRevealed = true;
    });
  }

  void _onChallengeSuccess() {
    String winner = _players[_currentPlayerIndex];
    int sipsToGive = _isMysteryRevealed ? _currentPair.sipsB : _currentPair.sipsA;
    Map<String, int> distribution = {for (var p in _players) p: 0};
    int remainingSips = sipsToGive;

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
                  "🎉 DÉFI RÉUSSI !",
                  style: TextStyle(color: Color(0xFF10B981), fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  "$winner distribue $sipsToGive gorgée(s) !",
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
                child: const Text('VALIDER & JOUEUR SUIVANT 🚀', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _onChallengeFail() {
    String currentPlayer = _players[_currentPlayerIndex];
    int penalty = _isMysteryRevealed ? _currentPair.sipsB : _currentPair.sipsA;
    _sipsTracker[currentPlayer] = (_sipsTracker[currentPlayer] ?? 0) + penalty;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF13102B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          "💥 DÉFI ÉCHOUÉ / REFUSÉ !",
          style: TextStyle(color: Color(0xFFFF2A75), fontSize: 20, fontWeight: FontWeight.bold),
        ),
        content: Text(
          "$currentPlayer n'a pas réalisé le défi !\n\nSentence : $currentPlayer boit $penalty gorgée(s) ! 🍺",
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
        title: const Text('📜 Règles : Ce Défi ou L\'Autre ?', style: TextStyle(color: Color(0xFFFF5722), fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "1. À chaque tour, un premier défi est proposé visiblement.",
                style: TextStyle(color: Colors.white70, height: 1.4),
              ),
              SizedBox(height: 8),
              Text(
                "2. Tu peux choisir d'ACCEPTER CE DÉFI 🔥 pour tenter de le réussir.",
                style: TextStyle(color: Colors.white70, height: 1.4),
              ),
              SizedBox(height: 8),
              Text(
                "3. Ou tu peux prendre un risque et tenter L'AUTRE DÉFI 🎭 : la carte se retourne pour révéler un défi mystère (souvent plus corsé) !",
                style: TextStyle(color: Color(0xFFFF5722), height: 1.4, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                "4. Si tu réussis le défi choisi ➔ Tu distribues les gorgées en jeu !",
                style: TextStyle(color: Color(0xFF10B981), height: 1.4, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                "5. Si tu échoues ou refuses ➔ Tu bois les gorgées indiquées !",
                style: TextStyle(color: Color(0xFFFF2A75), height: 1.4, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Compris !', style: TextStyle(color: Color(0xFFFF5722), fontWeight: FontWeight.bold)),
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
                    Text("${entry.value} 🍺", style: const TextStyle(color: Color(0xFFFF5722), fontWeight: FontWeight.bold)),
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
              backgroundColor: const Color(0xFFFF5722),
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
    String currentPlayerName = _players[_currentPlayerIndex];
    String initial = currentPlayerName.isNotEmpty ? currentPlayerName[0].toUpperCase() : "?";

    Color mainColor = _isMysteryRevealed ? const Color(0xFFA855F7) : const Color(0xFFFF5722);

    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text(
          '🎭 Ce Défi ou L\'Autre ?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded, color: Color(0xFFFF5722)),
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
                  color: mainColor.withValues(alpha: 0.6),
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
                        colors: [mainColor, const Color(0xFFFF7A00)],
                      ),
                    ),
                    child: Center(
                      child: Text(
                        initial,
                        style: const TextStyle(
                          color: Colors.white,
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
                            color: mainColor.withValues(alpha: 0.9),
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

            // CARTE PRINCIPALE ANIMÉE 3D
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  final rotate = Tween(begin: pi, end: 0.0).animate(animation);
                  return AnimatedBuilder(
                    animation: rotate,
                    child: child,
                    builder: (context, child) {
                      final isBack = ValueKey(_isMysteryRevealed) != child!.key;
                      var value = isBack ? min(rotate.value, pi / 2) : rotate.value;
                      return Transform(
                        transform: Matrix4.rotationY(value),
                        alignment: Alignment.center,
                        child: child,
                      );
                    },
                  );
                },
                child: Container(
                  key: ValueKey(_isMysteryRevealed),
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF13102B),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: mainColor, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: mainColor.withValues(alpha: 0.3),
                        blurRadius: 25,
                        spreadRadius: 1,
                      )
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: mainColor.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: mainColor, width: 1.2),
                        ),
                        child: Text(
                          _isMysteryRevealed ? "🎭 DÉFI MYSTÈRE (L'AUTRE)" : "🔥 CE DÉFI",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: mainColor,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        _isMysteryRevealed ? _currentPair.defiB : _currentPair.defiA,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          height: 1.4,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFB800).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFFB800), width: 1),
                        ),
                        child: Text(
                          "🍺 Enjeu : ${_isMysteryRevealed ? _currentPair.sipsB : _currentPair.sipsA} gorgée(s)",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFFFB800),
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // BOUTONS D'ACTION ET CHOIX D'ATTAQUE
            if (!_hasChosenChoice) ...[
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF5722),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 6,
                        ),
                        onPressed: _acceptDefiA,
                        child: const Text(
                          'ACCEPTER CE DÉFI 🔥',
                          style: TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w900),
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
                          backgroundColor: const Color(0xFFA855F7),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 6,
                        ),
                        onPressed: _chooseMysteryDefiB,
                        child: const Text(
                          'TENTER L\'AUTRE 🎭',
                          style: TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w900),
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
                        onPressed: _onChallengeFail,
                        child: const Text(
                          'ÉCHOUÉ / REFUSÉ 💥',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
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
                          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14),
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