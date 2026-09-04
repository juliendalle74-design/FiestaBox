import 'dart:math';
import 'package:flutter/material.dart';

// ==========================================
// 1. LES DÉFIS PAR PALIER DE DIFFICULTÉ
// ==========================================
// ==========================================
// 1. EASY DEFIS (100 Premiers)
// ==========================================
final List<String> easyDefis = [
  "Cite 3 marques de chocolat en moins de 5 secondes.",
  "Fais 5 sauts sur place en levant les bras très haut.",
  "Imite le son d'un canard pendant 10 secondes.",
  "Donne le premier mot qui te passe par la tête.",
  "Dis 'Bonjour' dans 3 langues différentes.",
  "Cligne d'un seul œil 5 fois de suite.",
  "Touche tes oreilles avec tes mains croisées.",
  "Cite 3 desserts au chocolat en 5 secondes.",
  "Fais le bruit d'une abeille qui vole près d'une oreille.",
  "Donne le nom d'un film que tu as détesté.",
  "Cite 3 couleurs secondaires ou originales.",
  "Fais un clin d'œil exagéré au joueur en face de toi.",
  "Dis le nom de ton premier animal de compagnie.",
  "Imite la démarche d'un robot pendant 10 secondes.",
  "Cite 3 jeux de cartes classiques.",
  "Fais tourner ton pouce autour de l'autre très vite pendant 10 secondes.",
  "Siffle une mélodie connue pendant 5 secondes.",
  "Cite 3 choses qu'on trouve dans un jardin.",
  "Tape dans tes mains 10 fois très rapidement.",
  "Cite 3 métiers qui commencent par la lettre 'P'.",
  "Donne le nom d'une chanson que tu connais par cœur.",
  "Imite le cri d'une chouette la nuit.",
  "Cite 3 fruits d'été en moins de 5 secondes.",
  "Fais un grand sourire forcé pendant 15 secondes.",
  "Dis quelle est ta saison préférée et pourquoi en une phrase.",
  "Mime le geste de te brosser les dents.",
  "Cite 3 marques de chaussures de sport.",
  "Fais semblant d'avoir très froid pendant 10 secondes.",
  "Donne la couleur de tes chaussettes sans regarder.",
  "Cite 3 choses qu'on met dans un sac d'école.",
  "Imite le son d'un téléphone qui vibre.",
  "Cite 3 sports d'hiver en 5 secondes.",
  "Touche ton menton avec ton pouce.",
  "Dis le nom du dernier livre que tu as lu (ou feuilleton).",
  "Cite 3 pays d'Europe du Sud.",
  "Fais semblant d'être un chat qui se étire.",
  "Donne le prénom de ton meilleur ami d'enfance.",
  "Cite 3 choses qui marchent avec de l'électricité.",
  "Imite le bruit du vent qui souffle fort.",
  "Fais 3 génuflexions en saluant le groupe.",
  "Cite 3 sauces qu'on trouve dans une friterie/fast-food.",
  "Dis 'Je suis un champion' avec une voix très grave.",
  "Cite 3 types de boissons chaudes.",
  "Mime le fait de jouer de la batterie pendant 10 secondes.",
  "Cite 3 animaux de la banquise.",
  "Fais semblant d'être sur un bateau avec de grosses vagues.",
  "Donne ta boisson préférée sans hésiter.",
  "Cite 3 objets en plastique autour de toi.",
  "Fais 5 petits sauts de grenouille.",
  "Imite le cri d'un singe excité.",
  "Cite 3 légumes qu'on mange en soupe.",
  "Mets ta main sur ton cœur et cite un poème d'un seul vers.",
  "Cite 3 prénoms masculins qui commencent par 'J'.",
  "Fais semblant de repasser un vêtement imaginaire.",
  "Cite 3 marques de téléphones portables.",
  "Dis la vérité : préfères-tu le sucré ou le salé ?",
  "Mime le geste d'enfiler un pantalon trop petit.",
  "Cite 3 moyens de transport à roues.",
  "Répète 3 fois : 'Un grand gras gros rat'.",
  "Fais le bruit d'une horloge : 'Tac-tic, tac-tic' à l'envers.",
  "Cite 3 animaux qui ont des plumes.",
  "Touche le bout de tes pieds 3 fois de suite.",
  "Cite 3 types de pains différents.",
  "Fais une grimace de monstre pendant 5 secondes.",
  "Cite 3 fleurs célèbres.",
  "Dis quel est ton plat préféré préparé par tes parents.",
  "Mime le fait de boire une tasse de thé très chaude.",
  "Cite 3 planètes du système solaire.",
  "Fais 5 tours sur toi-même rapidement.",
  "Cite 3 choses qu'on trouve sur une plage.",
  "Imite le son d'une flûte à bec.",
  "Cite 3 prénoms féminins qui commencent par 'A'.",
  "Fais semblant d'être pris en photo pour un passeport.",
  "Cite 3 insectes qu'on croise souvent.",
  "Dis quelle est la dernière chose que tu as mangée.",
  "Cite 3 vêtements qu'on porte en été.",
  "Imite le bruit d'un pneu qui se dégonfle.",
  "Cite 3 genres de films (ex: Comédie, Horreur...).",
  "Fais un salut militaire parfait au joueur à ta droite.",
  "Cite 3 animaux qui vivent dans l'eau douce.",
  "Fais un signe de la paix avec tes doigts et prends la pose.",
  "Cite 3 choses qu'on trouve dans un réfrigérateur.",
  "Mime l'action d'allumer un feu de camp.",
  "Cite 3 objets qu'on utilise pour nettoyer la maison.",
  "Dis 'Bonjour tout le monde' comme un présentateur radio.",
  "Cite 3 animaux sauvages d'Afrique.",
  "Fais 3 mouvements de boxe dans le vide.",
  "Cite 3 instruments de musique à vent.",
  "Imite le bruit d'une cloche d'église.",
  "Cite 3 choses qu'on peut acheter dans une boulangerie.",
  "Donne le nom d'un animal qui commence par 'C'.",
  "Fais semblant de te faire piquer par un moustique.",
  "Cite 3 sports de raquette.",
  "Donne l'heure exacte à la minute près sans regarder ta montre/téléphone.",
  "Cite 3 bruits qui t'énervent au quotidien.",
  "Fais un clin d'œil de chaque œil alternativement 3 fois.",
  "Cite 3 garnitures pour une crêpe sucrée.",
  "Mime le fait de porter des sacs de courses très lourds.",
  "Cite 3 héros de dessins animés connus.",
  "Fais la salutation du soleil (yoga) pendant 10 secondes.",
  "Cite 3 capitales européennes en moins de 5 secondes.",
  "Fais 5 pompes en comptant à haute voix.",
  "Reste sérieux pendant 15 secondes pendant que tout le monde te regarde.",
  "Cite 3 mots qui riment avec 'Apéro'.",
  "Donne le prénom de la mère du joueur à ta droite.",
  "Fais la grimace la plus moche possible pendant 10 secondes.",
  "Répète 5 fois très vite : 'Un chasseur sachant chasser...'.",
  "Fais 10 squats en comptant très fort.",
  "Cite 3 marques de voiture en 5 secondes.",
  "Fais un câlin au joueur de ton choix.",
  "Mets ta main sur la tête et saute sur un pied 5 fois.",
  "Cite 3 fruits rouges en 5 secondes.",
  "Donne un compliment sincère à la personne à ta gauche.",
  "Imite le miaulement d'un chat très affamé.",
  "Touche ton nez avec ton coude (ou essaie pendant 10 secondes).",
  "Raconte une blague courte (drôle ou nulle).",
  "Cligne des yeux le plus vite possible pendant 10 secondes.",
  "Cite 3 films d'animation Disney en 5 secondes.",
  "Fais le bruit d'une tronçonneuse pendant 5 secondes.",
  "Donne la date d'anniversaire du joueur à ta gauche.",
  "Dis la vérité : quelle est ta couleur préférée et pourquoi ?",
  "Mime la marche d'un pingouin sur 3 mètres.",
  "Fais un 'high five' (check) à tous les joueurs autour de la table.",
  "Cite 3 objets qui se trouvent dans une cuisine en 5 secondes.",
  "Chante le refrain de 'Joyeux Anniversaire' comme un opéra.",
  "Mets tes mains derrière le dos jusqu'à ton prochain tour.",
  "Cite 3 super-héros Marvel en 5 secondes.",
  "Donne ton âge exact en jours (ou donne une estimation très rapide !).",
  "Fais un clin d'œil à chaque personne autour de la table.",
  "Imite le cri du coq à plein poumon.",
  "Cite 3 sports qui se jouent avec un ballon.",
  "Tire la langue et essaie de parler normalement pendant 10 secondes.",
  "Fais 5 Jumping Jacks rapidement.",
  "Cite 3 chaînes YouTube que tu regardes souvent.",
  "Monte sur ta chaise et fais un petit salut royal.",
  "Dis un mot doux à la personne en face de toi.",
  "Cite 3 animaux marins en moins de 5 secondes.",
  "Imite la démarche d'un canard pendant 10 secondes.",
  "Répète 3 fois très vite : 'Panier piano, panier piano...'.",
  "Dis à voix haute le dernier mot que tu as tapé dans ton téléphone.",
  "Cite 3 ingrédients qu'on met sur une pizza.",
  "Fais semblant de jouer du piano sur la table pendant 15 secondes.",
  "Donne la marque de tes vêtements actuels.",
  "Cite 3 mots qui riment avec 'Soleil'.",
  "Garde les yeux fermés jusqu'à ce que le joueur suivant finisse son tour.",
  "Fais un salto imaginaire ultra dramatique depuis ta chaise.",
  "Cite 3 personnages de Star Wars en 5 secondes.",
  "Prends la pose d'un culturiste pendant 10 secondes.",
  "Imite le bruit d'un hélicoptère avec tes lèvres.",
  "Donne ton 2ème prénom (ou invente-en un ridicule si tu n'en as pas).",
  "Cite 3 choses que tu emportes toujours en voyage.",
  "Fais semblant d'être une statue de cire immobile pendant 15 secondes.",
  "Donne le titre du dernier film que tu as vu au cinéma.",
  "Fais la voix d'un bébé pendant tout ton prochain tour.",
  "Cite 3 pays qui commencent par la lettre 'M'.",
  "Fais semblant de te battre avec une abeille imaginaire pendant 10 secondes.",
  "Donne un surnom rigolo au joueur situé à ta droite.",
  "Cite 3 céréales pour le petit-déjeuner.",
  "Touche le sol avec tes doigts sans plier les genoux.",
  "Cite 3 séries disponibles sur Netflix en 5 secondes.",
  "Fais semblant de faire du hula-hoop pendant 15 secondes.",
  "Cite 3 jeux vidéo connus.",
  "Donne la marque de ton téléphone sans regarder le dos.",
  "Imite le son d'une trompette avec ta bouche.",
  "Cite 3 choses qu'on trouve dans une salle de bain.",
  "Fais 3 génuflexions élégantes devant le groupe.",
  "Cite 3 instruments de musique à cordes.",
  "Mets ta chemise/t-shirt à l'envers ou au niveau des épaules pendant 1 tour.",
  "Répète 3 fois : 'Les chaussettes de l'archiduchesse sont-elles sèches ?'.",
  "Cite 3 boissons gazeuses.",
  "Fais un bisou sur la joue du joueur à ta gauche.",
  "Cite 3 animaux de la ferme.",
  "Raconte rapidement quel était ton dessin animé préféré enfant.",
  "Fais semblant de conduire une Formule 1 très rapidement.",
  "Cite 3 fast-foods célèbres.",
  "Croise les bras et les jambes jusqu'à ton prochain tour.",
  "Imite le son d'un moteur de moto qui démarre.",
  "Cite 3 monuments connus dans le monde.",
  "Fais 5 fentes avant en alternant les jambes.",
  "Donne la première lettre du prénom de ton tout premier crush.",
  "Cite 3 légumes verts en 5 secondes.",
  "Fais un baise-main romantique au joueur de ton choix.",
  "Imite le cri du loup qui hurle à la lune.",
  "Cite 3 friandises ou bonbons populaires.",
  "Prends une pose de super-héros et tiens la 10 secondes.",
  "Cite 3 applications installées sur ton téléphone.",
  "Fais un signe de la main comme si tu étais la Reine d'Angleterre.",
  "Imite le bruit d'une voiture de police (pin-pon).",
  "Cite 3 métaux ou matières précieuses.",
  "Chante une note de musique le plus longtemps possible en un seul souffle.",
  "Cite 3 langues étrangères.",
  "Fais semblant d'éternuer de la manière la plus bruyante possible.",
  "Cite 3 objets qu'on trouve dans un sac à main ou sac à dos.",
  "Marche à reculons autour de la table une fois.",
  "Cite 3 pièces d'une maison.",
  "Fais une grimace de poisson pendant 10 secondes.",
  "Cite 3 verbes en français qui se terminent par 'ER'.",
  "Fais semblant de manger un plat délicieux en faisant 'Mmmh'.",
  "Cite 3 saisons de l'année (sans hésiter !).",
  "Dis le mot 'Banane' après chaque phrase que tu prononces pendant 1 tour.",
];

// ==========================================
// 2. MEDIUM DEFIS (100 Premiers)
// ==========================================
final List<String> mediumDefis = [
  "Raconte le rêve le plus étrange dont tu te souviennes.",
  "Fais deviner un animal au groupe uniquement en mimant ses déplacements.",
  "Laisse la personne à ta droite te dessiner un petit tatouage au stylo sur la main.",
  "Raconte la pire excuse que tu as donnée pour ne pas aller en cours ou au travail.",
  "Fais 20 squats en chantant 'Une souris verte'.",
  "Laisse un joueur lire ton dernier message privé sur les réseaux sociaux.",
  "Imite la façon de parler d'un professeur sévère pendant 2 minutes.",
  "Mange une pincée de sel ou de poivre pure sans boire immédiatement.",
  "Fais semblant d'être un commentateur de match de football sur l'action d'un autre joueur.",
  "Aboie gentiment chaque fois que quelqu'un te pose une question jusqu'à ton prochain tour.",
  "Raconte quel a été ton pire achat impulsif sur Internet.",
  "Laisse le groupe regarder l'historique de tes appels récents.",
  "Fais une démonstration de salsa ou de rock tout seul pendant 30 secondes.",
  "Raconte une superstition ridicule à laquelle tu crois un peu.",
  "Parle avec un accent anglais exagéré pendant tout le tour suivant.",
  "Laisse le joueur à ta gauche choisir une chanson que tu dois danser au milieu de la pièce.",
  "Révèle quel joueur ici présent a le style vestimentaire que tu aimes le moins.",
  "Fais semblant d'être une marionnette dont un autre joueur contrôle les fils.",
  "Raconte la chose la plus embarrassante que tes parents ont faite devant tes amis.",
  "Essaie d'attraper une chips ou un bonbon lancé par un autre joueur avec la bouche.",
  "Fais l'éloge d'une chaussure de la pièce pendant 45 secondes.",
  "Révèle si tu as déjà triché à un jeu de société ou à un examen.",
  "Chante une chanson triste avec une voix exagérément tragique.",
  "Laisse la personne en face de toi reconfigurer ta coiffure sans miroir.",
  "Fais semblant d'être un vendeur de téleshopping qui essaie de vendre une fourchette.",
  "Raconte le pire plat qu'on t'ait servi chez des amis et ce que tu en as fait.",
  "Fais 15 pompes en touchant ton torse au sol à chaque fois.",
  "Laisse un joueur envoyer une émote '🤡' à un contact de son choix sur ton téléphone.",
  "Imite une personne âgée qui se plaint du temps qu'il fait.",
  "Révèle ta plus grande peur irrationnelle (ex: peur des boutons, des pigeons...).",
  "Parle uniquement en chuchotant de manière mystérieuse pendant 2 tours.",
  "Laisse le groupe te donner une position de yoga ridicule à tenir 30 secondes.",
  "Fais la course autour de la table en sautant à cloche-pied.",
  "Raconte la plus grosse bêtise de ton enfance dont tes parents ne sont pas au courant.",
  "Fais semblant d'être un chat qui essaie d'attraper un laser sur le sol.",
  "Avoue quelle est la personne dans ce groupe avec qui tu partagerais un secret d'État.",
  "Mange un aliment avec une pince à linge sur le nez.",
  "Imite le cri d'un dinosaure qui attaque sa proie pendant 15 secondes.",
  "Laisse le voisin de gauche choisir le vêtement que tu dois mettre à l'envers.",
  "Raconte la pire soirée où tu t'es ennuyé à mourir.",
  "Fais 30 secondes de simulateur de course automobile avec bruitages d'échappement.",
  "Propose un entraînement militaire de 30 secondes au groupe en hurlant les ordres.",
  "Révèle si tu as déjà prétendu être malade pour esquiver une soirée avec les gens ici.",
  "Fais une démonstration de mime : coincé dans une boîte invisible.",
  "Laisse la personne à ta droite lire la dernière note enregistrée sur ton téléphone.",
  "Chante le refrain d'une chanson d'animation pour enfants de toutes tes forces.",
  "Fais semblant d'être un arbitre de catch très dramatique pendant 1 minute.",
  "Raconte ton plus grand moment de solitude en public.",
  "Marche comme un mannequin de haute couture en faisant des poses étranges.",
  "Laisse un joueur te poser un glaçon sur la nuque pendant 15 secondes.",
  "Révèle quelle est ta plus mauvaise habitude quand tu es seul chez toi.",
  "Fais semblant de faire du surf sur une vague géante au milieu du salon.",
  "Imite la voix d'un méchant de film de science-fiction.",
  "Laisse le groupe décider d'un objet que tu dois porter sur la tête pendant 2 tours.",
  "Raconte la rencontre la plus bizarre que tu aies faite dans la rue.",
  "Fais 20 Jumping Jacks en criant le nom d'un fruit à chaque saut.",
  "Dis franchement quel joueur est le plus susceptible d'oublier ton anniversaire.",
  "Mime une scène d'action au ralenti pendant 30 secondes.",
  "Laisse la personne à ta gauche t'inventer un faux nom et une fausse vie pour 2 tours.",
  "Raconte quel est le mensonge le plus absurde auquel tu as cru longtemps.",
  "Fais une imitation de ton chef, professeur ou d'une personnalité politique connue.",
  "Avoue si tu as déjà stalké l'ex d'un ami sur les réseaux sociaux.",
  "Joue la comédie comme si tu venais de gagner la Coupe du Monde de football.",
  "Laisse un joueur choisir 3 mots que tu dois obligatoirement placer dans tes phrases.",
  "Mange une cuillère de condiment en faisant semblant que c'est un délicieux dessert.",
  "Raconte la pire coupe de cheveux que tu aies eue dans ta vie.",
  "Fais semblant d'être un serveur de restaurant étoilé très snob.",
  "Révèle combien de temps tu as passé sur ton téléphone aujourd'hui.",
  "Laisse le groupe choisir une photo de ta galerie et racontes-en l'histoire.",
  "Fais semblant de diriger un orchestre symphonique très agité.",
  "Imite le son et la gestuelle d'un singe qui cherche des puces.",
  "Raconte la chose la plus ridicule pour laquelle tu t'es disputé avec quelqu'un.",
  "Fais la planche sur les coudes pendant 1 minute entière.",
  "Laisse la personne à ta droite te poser 2 questions gênantes (tu dois répondre !).",
  "Fais semblant d'être une star poursuivie par des paparazzis.",
  "Révèle le surnom le plus honteux qu'on t'ait donné dans ton enfance.",
  "Chante une chanson en remplaçant la moitié des mots par 'Bip'.",
  "Laisse le groupe te maquiller un sourcil ou le menton avec du rouge à lèvres.",
  "Imite une personne qui marche dans des bottes pleines de boue.",
  "Raconte le plus gros bide ou râteau amoureux que tu aies pris.",
  "Fais 15 fentes avant en gardant les bras tendus vers le ciel.",
  "Laisse ton voisin de droite envoyer 'J'ai un secret à te dire' à un ami.",
  "Révèle la chose la plus chère que tu aies cassée par inadvertance.",
  "Fais une imitation d'un présentateur de météo lors d'un ouragan.",
  "Mime le fait d'être attaqué par un essaim d'abeilles sauvages.",
  "Avoue quel est le jeu vidéo ou le film pour enfants dont tu es secrètement fan.",
  "Laisse un joueur te poser un objet sur le dos pendant que tu fais des pompes.",
  "Raconte la fois où tu as été le plus en retard de ta vie.",
  "Fais semblant d'être un fantôme effrayant qui hante la pièce.",
  "Parle uniquement en chantant toutes tes phrases pendant 1 tour complet.",
  "Laisse la personne en face de toi choisir ta position pour le prochain tour.",
  "Révèle quel joueur ici est le plus susceptible de devenir millionnaire.",
  "Imite la démarche d'un zombie de film d'horreur sur 5 mètres.",
  "Fais semblant d'être bloqué dans un ascenseur en panne avec tout le groupe.",
  "Raconte la pire honte que tu aies vécue aux urgences ou chez le médecin.",
  "Laisse le groupe te donner un mot absurde à dire à la fin de chaque phrase.",
  "Fais une démonstration de karaté dans le vide avec bruitages.",
  "Révèle si tu as déjà volé quelque chose (même un bonbon ou un stylo).",
  "Assieds-toi par terre le dos contre le mur jusqu'à ton prochain tour.",
  "Raconte la pire honte de ta vie en détails.",
  "Laisse ton voisin de droite envoyer un emoji de son choix à ton dernier contact.",
  "Fais le poirier contre le mur (ou tiens sur une jambe les yeux fermés) pendant 15s.",
  "Bois une gorgée sans utiliser tes mains.",
  "Imite le cri de 3 animaux différents choisis par le groupe.",
  "Fais deviner une chanson à ton groupe uniquement en fredonnant.",
  "Raconte ton pire rendez-vous amoureux (ou le plus gênant).",
  "Laisse un joueur remaquiller ou gribouiller légèrement ton visage avec un stylo.",
  "Fais 15 pompes d'affilée sans t'arrêter.",
  "Envoie un message vocal flou à un ami pour lui dire 'Il faut qu'on parle...'.",
  "Danse sur une musique imaginaire pendant 30 secondes devant tout le monde.",
  "Imite l'un des joueurs autour de la table jusqu'à ce que quelqu'un devine qui c'est.",
  "Laisse la personne à ta gauche fouiller dans tes 5 dernières photos du téléphone.",
  "Chante la Marseillaise avec un accent étranger au choix.",
  "Fais la planche pendant 45 secondes sans vous plaindre.",
  "Révèle le plus gros mensonge que tu aies dit à tes parents.",
  "Propose un toast très poétique et théâtral en l'honneur du groupe.",
  "Parle avec une voix aiguë de canard jusqu'à ton prochain tour.",
  "Donne ton téléphone à ton voisin pour qu'il écrive une story absurde.",
  "Essaie de faire rire le groupe en 30 secondes sans parler, juste avec des gestes.",
  "Raconte une anecdote ridicule sur toi que personne ici ne connaît.",
  "Fais 20 squats complets en portant un objet lourd ou une chaise.",
  "Fais deviner un film uniquement en utilisant le mime (sans aucun son).",
  "Mets un glaçon sous ton t-shirt pendant 20 secondes.",
  "Laisse quelqu'un te coiffer de la façon la plus ridicule possible pour le reste du jeu.",
  "Avoue quel est le joueur ici présent que tu trouves le plus attirant.",
  "Fais une déclaration d'amour à une chaise ou un objet de la pièce.",
  "Parle uniquement en rimes pendant 3 tours complets.",
  "Laisse le groupe décider d'un nouveau surnom que tu porteras tout le reste de la soirée.",
  "Fais semblant d'être un commentateur sportif qui décrit tout ce que font les joueurs.",
  "Aboie à chaque fois que quelqu'un prononce ton prénom pendant 2 tours.",
  "Montre à tout le monde l'historique de tes 3 dernières recherches Internet.",
  "Envoie 'Tu me manques...' à ton 4ème contact récent sur WhatsApp/SMS.",
  "Raconte la fois où tu as eu le plus peur de ta vie.",
  "Fais la statue : tu n'as pas le droit de bouger ni de parler pendant 2 minutes entières.",
  "Laisse un joueur te nourrir à la cuillère avec les yeux bandés.",
  "Fais un monologue dramatique de 1 minute sur la perte d'une chaussette.",
  "Imite une star ou une célébrité connue jusqu'à ce que le groupe trouve.",
  "Laisse la personne à ta droite te chatouiller pendant 10 secondes sans rigoler.",
  "Mange une tranche d'oignon cru ou un morceau de citron sans faire de grimace.",
  "Parle sans jamais bouger les lèvres jusqu'à ton prochain tour.",
  "Révèle combien d'argent tu as sur ton compte bancaire actuel.",
  "Simule une scène de rupture amoureuse tragique avec le joueur en face de toi.",
  "Laisse le groupe composer un cocktail mystère léger et bois-en une gorgée.",
  "Imite la voix du GPS qui donne des directions à tout le monde pendant 2 minutes.",
  "Fais 10 burpees complètes.",
  "Cite 5 défauts que tu penses avoir, en toute honnêteté.",
  "Raconte la pire cuite/soirée de ta vie et ce qui s'est passé.",
  "Envoie un emoji '💩' à la dernière personne avec qui tu as discuté.",
  "Mets tes chaussures sur les mauvaises pieds jusqu'à la fin de la partie.",
  "Fais un défilé de mode haute couture en utilisant une couverture ou un drap.",
  "Dis à chacun autour de la table une chose que tu apprécies chez eux.",
  "Fais semblant d'être un robot en panne pendant 45 secondes.",
  "Laisse un joueur t'enlever tes chaussettes avec ses pieds.",
  "Chante une chanson célèbre en remplaçant tous les mots par 'Meow'.",
  "Dis quelle est la recherche la plus bizarre que tu aies faite sur Google.",
  "Fais 30 secondes de simulateur de vol en imitant le bruit de l'avion.",
  "Montre la photo la plus embarrassante de toi présente sur ton téléphone.",
  "Laisse ton voisin de gauche choisir ton fond d'écran pour les 24 prochaines heures.",
  "Prends une gorgée d'eau et essaie de chanter sans l'avaler ni la recracher.",
  "Propose un cours de yoga improvisé de 1 minute aux autres joueurs.",
  "Raconte la plus grosse bêtise que tu aies faite à l'école ou au travail.",
  "Marche comme un crabe d'un bout à l'autre de la pièce.",
  "Laisse le groupe lire ton tout dernier message envoyé (sans explication).",
  "Comporte-toi comme un majordome très poli et sers à boire à tout le monde.",
  "Essaie de toucher ton nez avec ta langue pendant 15 secondes.",
  "Fais une démonstration de beatbox de 20 secondes.",
  "Raconte un secret que tu n'as jamais dit à personne présent dans la pièce.",
  "Fais semblant d'être sous l'eau et de vous noyer de façon très théâtrale.",
  "Laisse le groupe choisir une chanson sur laquelle tu dois danser de manière sexy.",
  "Parle uniquement en posant des questions jusqu'à ton prochain tour.",
  "Mange une cuillère de moutarde ou de sauce piquante mélangée à du ketchup.",
  "Fais 5 roulades au sol (si l'espace le permet) ou 15 squats rapides.",
  "Appelle un ami et dis-lui que tu as gagné au loto avant de raccrocher abruptement.",
  "Laisse quelqu'un dessiner une moustache sur ton visage au feutre effaçable.",
  "Joue la comédie comme si tu venais de recevoir un Oscar prestigieux.",
  "Fais la chaise contre le mur pendant 45 secondes.",
  "Montre à tout le monde ton temps d'écran quotidien sur ton téléphone.",
  "Fais un massage des épaules de 1 minute au joueur qui a le plus de points.",
  "Mets une chaussette sur ta main et utilise-la comme marionnette pour parler.",
  "Révèle le nom de la personne la plus célèbre avec qui tu as déjà parlé.",
  "Imite un présentateur de journal télévisé qui annonce une invasion d'extraterrestres.",
  "Fais semblant d'être un guide touristique et fais visiter le salon au groupe.",
  "Chante le refrain de ta chanson honteuse préférée (pleasure guilty).",
  "Raconte quel est le pire cadeau qu'on t'ait offert et ce que tu en as fait.",
  "Essaie de faire tourner un objet sur ton doigt comme un joueur de basket.",
  "Parle avec un accent marseillais/ch'ti/québécois exagéré pendant 2 tours.",
  "Laisse le voisin de droite te coiffer avec du gel ou de l'eau.",
  "Fais semblant de te battre au sabre laser contre un ennemi invisible.",
  "Raconte quel est le plus gros mensonge que tu aies mis sur ton CV.",
  "Demande poliment en mariage le joueur de ton choix avec un anneau imaginaire.",
  "Mange un gâteau/snack sans utiliser tes mains.",
  "Fais un câlin collectif avec tous les joueurs.",
  "Imite un bébé qui pleure parce qu'on lui a volé son doudou.",
  "Laisse la personne à ta gauche tweeter ou poster un statut absurde pour toi.",
  "Raconte quel est ton plus grand regret amoureux.",
  "Fais semblant d'être pris dans une tempête de vent violent.",
  "Dis quel est le joueur ici que tu emmènerais sur une île déserte et pourquoi.",
  "Pousse un cri de guerre viking de toutes tes forces.",
  "Assieds-toi par terre sous la table pour tout ton prochain tour.",
];

// ==========================================
// 3. HARD DEFIS (100 Premiers)
// ==========================================
final List<String> hardDefis = [
  "Laisse le groupe composer un shot ultime (mélange de 4 ingrédients) et bois-le d'un coup.",
  "Mange une gousse d'ail crue ou une cuillère de raifort/wasabi.",
  "Reste en position de chaise contre le mur pendant 2 minutes d'affilée.",
  "Laisse un joueur envoyer un message vocal de son choix à la personne de son choix dans tes contacts.",
  "Fais 40 pompes ou 60 squats en comptant à voix haute.",
  "Envoie 'Je crois que je suis tombé amoureux de toi...' à ton 3ème contact récent.",
  "Mets ta photo de profil sur tes réseaux sociaux avec un filtre atroce pendant 48 heures.",
  "Laisse le groupe lire l'intégralité de ton dernier fil de discussion privé.",
  "Bois un grand verre d'eau salée ou vinaigrée sans vous arrêter.",
  "Laisse un joueur te raser une toute petite zone de poil ou te dessiner sur le visage au marqueur.",
  "Appelle un proche et annonce-lui que tu pars vivre à l'autre bout du monde demain.",
  "Maintiens deux glaçons dans tes mains fermées jusqu'à ce qu'ils fondent complètement.",
  "Révèle la pire trahison que tu aies commise envers un ami ou un ex.",
  "Fais 2 minutes de gainage dynamique (en bougeant les jambes/bras).",
  "Laisse le groupe écrire une story embarrassante sur ton compte Instagram/Snapchat.",
  "Mange une tranche de citron entière avec la peau sans cligner des yeux.",
  "Appelle un restaurant et réserve une table pour 12 personnes sous le nom de 'Capitaine Crochet'.",
  "Simule une dispute conjugale explosive avec une chaise du salon.",
  "Révèle quel joueur autour de la table tu penses être le moins honnête.",
  "Laisse un joueur te verser quelques gouttes d'eau glacée dans le dos.",
  "Fais 25 burpees d'affilée à un rythme très soutenu.",
  "Envoie un SMS à ton patron ou ton prof pour lui demander s'il veut venir faire la fête.",
  "Avale une cuillère à soupe de moutarde extra-forte pure.",
  "Laisse le groupe choisir une tenue ridicule que tu dois porter pendant 3 tours.",
  "Fais une déclaration d'amour passionnée à la première personne qui passe ou au joueur à ta gauche.",
  "Raconte ton secret le plus sombres sur ton passé professionnel ou scolaire.",
  "Fais 1 minute et 30 secondes de planche sur une seule main ou une seule leg.",
  "Laisse le groupe fouiller dans la corbeille des photos supprimées de ton téléphone.",
  "Mange un morceau de piment fort ou une cuillère de sauce pimentée.",
  "Publie sur tes réseaux sociaux : 'J'ai décidé de devenir chanteur professionnel' sans explication.",
  "Appelle ton/ta meilleur(e) ami(e) et fais-lui croire que tu as été arrêté par la police.",
  "Laisse les autres joueurs te nouer les lacets ensemble pour le reste de la partie.",
  "Croque dans un oignon cru comme si c'était une pomme et mâche pendant 10 secondes.",
  "Révèle avec qui autour de la table tu refuserais catégoriquement d'habiter en colocation.",
  "Fais 50 jumping jacks en criant 'Je suis une licorne magique !'.",
  "Laisse la personne à ta droite t'épiler une petite bande de scotch sur la jambe ou le bras.",
  "Simule une audition pour une émission de chant en hurlant une chanson célèbre.",
  "Bois un mélange de soda, lait et jus de fruit préparé par le groupe.",
  "Laisse un joueur répondre à la place de n'importe quel message que tu reçois pendant 15 minutes.",
  "Révèle la somme la plus absurde ou la plus élevée que tu aies perdue au jeu ou dans une arnaque.",
  "Fais la chaise contre le mur avec le joueur le plus léger assis sur tes genoux pendant 30 secondes.",
  "Laisse le groupe te dessiner une barbe ou une moustache indelebile sur le visage.",
  "Envoie un message vocal de 30 secondes où tu pousses des cris d'animaux à un groupe d'amis.",
  "Mange une cuillère de sauce soja pure mélangée à du poivre.",
  "Sois le serviteur exclusif du groupe (remplir les verres, apporter des snacks) pendant 20 minutes.",
  "Appelle un numéro inconnu ou un service client et chante-leur le refrain de 'Liberée, Délivrée'.",
  "Raconte le plus grand mensonge que tu aies proféré pour obtenir un travail ou un rendez-vous.",
  "Fais 30 pompes avec les mains rapprochées (pompes diamant) ou sur les genoux.",
  "Laisse le groupe changer le nom de tes contacts principaux sur ton téléphone par des noms ridicules.",
  "Mange un aliment saupoudré de piment moulu ou de poivre de Cayenne.",
  "Simule un accouchement dramatique au milieu du salon en faisant participer deux joueurs.",
  "Révèle la pire chose que tu aies faite sous l'emprise de l'alcool.",
  "Reste torse nu (pour les hommes) ou en chaussettes/débardeur (pour les femmes) pendant 3 tours.",
  "Laisse la personne à ta gauche envoyer un emoji '❤️' à ton ex ou à ton crush.",
  "Fais 2 minutes entières de corde à sauter imaginaire ultra rapide sans t'arrêter.",
  "Avale une cuillère de vinaigre blanc ou de vinaigre de vin pur.",
  "Laisse le groupe te poser une question extrêmement intime à laquelle tu dois répondre sans mentir.",
  "Envoie un message vocal flou à ton père ou ta mère : 'J'ai fait une grosse bêtise...'.",
  "Fais le tour du pâté de maisons ou du jardin en courrant en pyjama/tenue d'intérieur.",
  "Révèle quel joueur ici présent tu penses être le plus frivole en amour.",
  "Laisse un joueur te maquiller entièrement le visage les yeux fermés.",
  "Mange une combinaison d'aliments bizarre (ex: fromage et confiture/chocolat) proposée par le groupe.",
  "Appelle un fast-food et essaie de leur commander un plat gastronomique ou un homard.",
  "Simule une scène de film d'horreur où tu es poursuivi par un tueur dans toute la maison.",
  "Fais 40 squats complets en portant deux bouteilles remplies d'eau.",
  "Laisse le groupe publier le statut de son choix sur ton profil Facebook/LinkedIn.",
  "Raconte l'expérience amoureuse la plus bizarre ou la plus malaisante de ta vie.",
  "Fais tenir un glaçon sur ton front pendant 1 minute sans le faire tomber.",
  "Avale une cuillère de concentré de tomate pur avec du sel et du poivre.",
  "Laisse la personne en face de toi te donner 3 ordres physiques simples que tu DOIS exécuter.",
  "Révèle si tu as déjà eu une attirance secrète pour le/la partenaire d'un de tes proches.",
  "Envoie un selfie grimace sans aucun contexte à la 5ème personne de tes contacts WhatsApp.",
  "Fais 1 minute de planche en ayant un objet lourd posé sur ton dos.",
  "Laisse le groupe écouter tes 2 derniers messages vocaux reçus ou envoyés.",
  "Croque dans un citron vert entier comme si c'était une orange.",
  "Simule une transe chamanique ou une invocation d'esprit pendant 45 secondes.",
  "Révèle le plus gros montant d'argent que tu aies emprunté sans jamais le rendre.",
  "Laisse un joueur te nouer les mains avec une ceinture pour le prochain tour.",
  "Appelle un ami et dis-lui que tu as décidé de tout plaquer pour ouvrir une ferme d'alpagas.",
  "Mange une cuillère de beurre fondu mélangé à du sel.",
  "Fais 20 pompes sautées ou 30 squats sautés.",
  "Laisse la personne à ta droite écrire 'J'aime les licornes' au feutre sur ton front.",
  "Envoie 'Je sais ce que tu as fait l'été dernier' à un contact choisi au hasard par le groupe.",
  "Simule une crise de somnambulisme en essayant d'ouvrir des portes dans le noir.",
  "Révèle la chose la plus ridicule que tu aies faite par jalousie.",
  "Laisse le groupe choisir une vidéo honteuse que tu dois regarder devant tout le monde.",
  "Fais la chaise contre le mur pendant 1 minute en tenant un verre plein d'eau sur ta tête.",
  "Mange une cuillère de moutarde mélangée à de la confiture.",
  "Appelle un livreur ou un service et demande-lui s'il est possible de payer en coquillages.",
  "Laisse la personne à ta gauche fouiller dans tes mails pendant 1 minute.",
  "Fais 30 burpees complètes en criant 'C'est trop facile !'.",
  "Simule un combat d'arts martiaux épique contre un joueur de ton choix.",
  "Révèle quel est ton plus grand regret dans ta vie personnelle ou professionnelle.",
  "Laisse le groupe composer une boisson mystère spicy et bois-la d'un trait.",
  "Envoie un vocal où tu chantes faux au groupe WhatsApp de ton travail/école.",
  "Fais 2 minutes de gainage tout en racontant une histoire drôle au groupe.",
  "Laisse un joueur te mettre du scotch sur le visage pour déformer tes traits pendant 1 tour.",
  "Raconte la pire chose que tu aies faite et dont personne n'a jamais découvert l'auteur.",
  "Exécute le gage ultime : laisse le groupe voter pour te donner le pire défi de toute la soirée !",
  "Imite une alarme de voiture de toutes tes forces pendant 15 secondes.",
  "Mange une cuillère de condiment fort (sauce/moutarde pure) proposé par le groupe.",
  "Laisse le groupe décider d'un gage immédiat pour toi.",
  "Fais une déclaration d'amour théâtrale à l'un des joueurs autour de la table.",
  "Maintiens un glaçon dans ta main jusqu'à ce qu'il fonde (ou au moins 1 minute).",
  "Appelle un commerce/fast-food au hasard et demande s'ils vendent des licornes.",
  "Laisse le groupe envoyer le message de son choix à la personne de son choix dans tes contacts.",
  "Reste en position de planche pendant 1 minute et 15 secondes.",
  "Bois un shot composé d'un mélange de 3 liquides bizarres choisis par le groupe.",
  "Mets ta photo de profil Insta/WhatsApp avec une grimace horrible pendant 24 heures.",
  "Laisse un joueur te couper une toute petite mèche de cheveux (ou te faire une coiffure loufoque).",
  "Fais 30 pompes ou 50 squats sans pause.",
  "Révèle le plus grand secret que tu n'as jamais osé dire à tes proches.",
  "Laisse le groupe lire tes 3 derniers échanges de messages SMS/WhatsApp au complet.",
  "Croque dans un oignon cru comme s'il s'agissait d'une pomme.",
  "Publie en story : 'Je me marie la semaine prochaine !' sans donner d'explications pendant 1h.",
  "Fais 2 minutes de gainage tout en chantant une chanson choisie par le groupe.",
  "Appelle ton ex (ou ton crush) et demande-lui juste 'Tu penses à moi ?' puis raccroche.",
  "Simule une crise de larmes ultra réaliste pendant 45 secondes.",
  "Mange une cuillère à soupe de farine (attention à ne pas t'étouffer !) ou de cannelle.",
  "Laisse la personne à ta droite te maquiller les yeux fermés pendant 1 minute.",
  "Donne ton téléphone déverrouillé au groupe pendant 3 minutes entières.",
  "Avoine un shot de jus de citron pur ou de vinaigre de cidre.",
  "Fais 20 burpees en criant 'J'adore le sport !' à chaque répétition.",
  "Laisse le groupe te donner une fessée théâtrale à tour de rôle (gentiment !).",
  "Révèle avec quelle personne présente dans la pièce tu aimerais le moins être bloqué dans un ascenseur.",
  "Envoie 'Je t'aime' à ton patron, ton prof ou un collègue de travail.",
  "Chante une chanson à tue-tête depuis ton balcon ou par la fenêtre ouverte.",
  "Fais le poirier sans appui mural pendant au moins 5 secondes (ou essaie 3 fois).",
  "Laisse le groupe fouiller dans la galerie photo de ton téléphone pendant 2 minutes.",
  "Révèle quel est le plus gros délit ou acte illégal que tu aies jamais commis.",
  "Mange un piment ou une pointe de sauce pimentée extrême.",
  "Fais la chaise contre le mur pendant 1 minute et 30 secondes sans bouger.",
  "Laisse le joueur à ta gauche écrire un mot au feutre indelebile sur ton bras.",
  "Appelle tes parents et dis-leur que tu as adopté un serpent venimeux.",
  "Mets 3 glaçons dans ton pantalon et garde-les pendant 1 minute.",
  "Fais une démonstration de breakdance ou de street dance extrême sur le sol.",
  "Dis franchement à chaque joueur le plus gros défaut que tu lui trouves.",
  "Accepte de boire un demi-verre du 'mélange de l'enfer' préparé par les autres.",
  "Reste silencieux sans dire un seul mot pendant 3 tours complets (sous peine de penalty).",
  "Laisse quelqu'un te verser un verre d'eau froide sur la tête.",
  "Fais 50 jumping jacks d'affilée en comptant à voix haute.",
  "Publie un sondage embarrassant sur ton compte Instagram.",
  "Révèle le montant exact de tes dettes ou de tes économies actuelles.",
  "Laisse un joueur te cirer/épiler une petite zone de poil avec du scotch.",
  "Imite une naissance de manière exagérée au milieu de la pièce pendant 45s.",
  "Mange une gousse d'ail crue.",
  "Laisse le groupe appeler n'importe quel contact de ton répertoire pendant 30 secondes.",
  "Fais la grenouille en sautant et en coassant autour de tout le logement.",
  "Déclare ta flamme au serveur / livreur / voisin le plus proche.",
  "Laisse les autres joueurs te dessiner une monobavette ou des lunettes sur le visage.",
  "Raconte le moment le plus humiliant de ta vie sexuelle ou amoureuse.",
  "Fais 40 squats avec le joueur le plus léger sur ton dos.",
  "Lèche le dessous de ton propre pied (ou de ta chaussure propre).",
  "Envoie un message vocal de 30 secondes où tu pleures à ton/ta meilleur(e) ami(e).",
  "Accepte de te faire attacher les mains dans le dos pendant les 3 prochains tours.",
  "Mange une cuillère de beurre pur ou de margarine.",
  "Donne ton mot de passe de téléphone au joueur à ta gauche pour 1 tour.",
  "Fais une déclaration poétique dramatique en genoux devant chaque joueur.",
  "Révèle quel joueur ici présent tu éliminerais en premier s'il n'y avait plus à manger.",
  "Laisse la personne à ta gauche te faire la coiffure la plus immonde possible.",
  "Fais 20 pompes sur les poings ou sur une seule main (ou sur les genoux).",
  "Bois un verre d'eau entière sans vous arrêter ni respirer.",
  "Publie une photo de toi très désavantageuse en story sans aucun texte.",
  "Appelle un ami et demande-lui de te prêter 1000€ de toute urgence sans expliquer pourquoi.",
  "Fais semblant d'être un chien et va chercher un objet lancé par les joueurs avec la bouche.",
  "Laisse le groupe contrôler tes réseaux sociaux pendant 5 minutes.",
  "Mange un morceau de nourriture tombé par terre depuis plus de 10 secondes.",
  "Rejoue une scène de film d'action en réalisant 3 cascades au sol.",
  "Révèle la pire chose que tu aies dite dans le dos d'un des joueurs présents.",
  "Fais 2 minutes de corde à sauter imaginaire à un rythme très intense.",
  "Laisse un joueur t'envoyer une cuillère d'eau en pleine figure.",
  "Envoie à ton crush : 'J'ai rêvé de toi cette nuit...' et montre la réponse.",
  "Mange une cuillère de condiment avec du sucre ou du sel par-dessus.",
  "Porte tes vêtements à l'envers (haut et bas) pendant tout le reste du jeu.",
  "Laisse le groupe te poser 3 questions ultra intimes auxquelles tu DOIS répondre.",
  "Joue le rôle d'un loup-garou qui se transforme sous la pleine lune pendant 1 min.",
  "Fais la course à quatre pattes contre un autre joueur autour de la table.",
  "Avoue si tu as déjà eu des sentiments pour le/la partenaire d'un ami.",
  "Fais tenir une cuillère sur ton nez pendant 1 minute sans la faire tomber.",
  "Laisse un joueur te pincer fort le bras pendant 10 secondes sans crier.",
  "Mange un aliment sans utiliser tes mains, la tête baissée dans l'assiette.",
  "Simule une crise de somnambulisme effrayante dans la pièce.",
  "Donne ton avis 100% honnête sur le style vestimentaire de chaque joueur.",
  "Fais 30 secondes de twerk ou de danse très suggestive devant tout le monde.",
  "Laisse le groupe modifier ta biographie sur tes réseaux sociaux.",
  "Appelle un numéro au hasard et essaie de garder la personne 1 minute au téléphone.",
  "Mange une rondelle de citron entière avec la peau.",
  "Fais 3 minutes de silence total, peu importe ce que les autres te font/disent.",
  "Laisse les joueurs choisir une chanson honteuse que tu dois chanter à tue-tête à la fenêtre.",
  "Fais 15 pompes avec quelqu'un qui te pousse légèrement vers le bas.",
  "Envoie un selfie grimace au dernier groupe de discussion de ta famille.",
  "Raconte le mensonge le plus grave que tu aies proféré dans ta vie.",
  "Propose au groupe de te donner un gage physique extrême.",
  "Laisse la personne en face de toi te donner une vraie petite claque sur la joue.",
  "Avale une cuillère à café de sauce soja pure ou de vinaigre.",
  "Rejoue la scène du Titanic 'Je vole' avec le joueur de ton choix.",
  "Simule un malaise théâtral digne d'une telenovela.",
  "Sois l'esclave d'un joueur (apporter à boire, masser...) pendant 15 minutes.",
  "Dis au groupe quelle est ta plus grande phobie honteuse.",
];

// ==========================================
// 2. ÉCRAN DE CONFIGURATION DES JOUEURS
// ==========================================
class QuitteOuDoubleScreen extends StatefulWidget {
  const QuitteOuDoubleScreen({super.key});

  @override
  State<QuitteOuDoubleScreen> createState() => _QuitteOuDoubleScreenState();
}

class _QuitteOuDoubleScreenState extends State<QuitteOuDoubleScreen> {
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
          content: const Text('Il faut au moins 2 joueurs pour jouer à Quitte ou Double !'),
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
        builder: (context) => QuitteOuDoubleGameBoard(initialPlayers: _players),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text(
          '💰 Configuration Quitte ou Double',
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
                border: Border.all(color: const Color(0xFFFACE15).withValues(alpha: 0.5)),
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
                    icon: const Icon(Icons.add_circle, color: Color(0xFFFACE15), size: 32),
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
                        'Ajoutez au moins 2 joueurs pour débuter',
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
                              backgroundColor: const Color(0xFFFACE15),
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
                  backgroundColor: const Color(0xFFFACE15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _startGame,
                child: const Text(
                  'LANCER LES DÉFIS 🔥',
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
class QuitteOuDoubleGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  const QuitteOuDoubleGameBoard({super.key, required this.initialPlayers});

  @override
  State<QuitteOuDoubleGameBoard> createState() => _QuitteOuDoubleGameBoardState();
}

class _QuitteOuDoubleGameBoardState extends State<QuitteOuDoubleGameBoard> {
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};

  int _currentPlayerIndex = 0;
  int _currentSips = 2;
  int _currentLevel = 1;
  String _currentDefi = "";
  bool _defiLauched = false;
  bool _defiSuccess = false;

  @override
  void initState() {
    super.initState();
    _players = List.from(widget.initialPlayers);
    for (var p in _players) {
      _sipsTracker[p] = 0;
    }
  }

  void _flipAndGenerateDefi() {
    if (_defiLauched) return;
    List<String> pool;
    if (_currentLevel <= 1) {
      pool = easyDefis;
    } else if (_currentLevel == 2) {
      pool = mediumDefis;
    } else {
      pool = hardDefis;
    }
    setState(() {
      _currentDefi = pool[Random().nextInt(pool.length)];
      _defiLauched = true;
      _defiSuccess = false;
    });
  }

  void _onDefiSuccess() {
    setState(() {
      _defiSuccess = true;
    });
  }

  void _onDefiFail() {
    String player = _players[_currentPlayerIndex];
    _sipsTracker[player] = (_sipsTracker[player] ?? 0) + _currentSips;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF13102B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          "💥 PERDU !",
          style: TextStyle(color: Color(0xFFFF2A75), fontSize: 22, fontWeight: FontWeight.bold),
        ),
        content: Text(
          "$player a échoué...\n\nLa sentence est irrévocable : $player doit boire les $_currentSips gorgée(s) accumulée(s) ! 🍺",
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
              "JE BOIS MA SENTENCE",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          )
        ],
      ),
    );
  }

  void _quitter() {
    String winner = _players[_currentPlayerIndex];
    int remainingSips = _currentSips;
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
                  "🎉 TU QUITTES !",
                  style: TextStyle(color: Color(0xFF10B981), fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  "$winner distribue ses $_currentSips gorgées !",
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

  void _doubler() {
    setState(() {
      _currentSips *= 2;
      _currentLevel++;
      _defiLauched = false;
      _defiSuccess = false;
      _currentDefi = "";
    });
  }

  void _nextPlayer() {
    setState(() {
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
      _resetGame();
    });
  }

  void _resetGame() {
    setState(() {
      _currentSips = 2;
      _currentLevel = 1;
      _currentDefi = "";
      _defiLauched = false;
      _defiSuccess = false;
    });
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF13102B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('📜 Règles : Quitte ou Double', style: TextStyle(color: Color(0xFFFACE15), fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "1. Chaque joueur tente un défi avec une mise de départ de 2 gorgées.",
                style: TextStyle(color: Colors.white70, height: 1.4),
              ),
              SizedBox(height: 8),
              Text(
                "2. Clique sur la carte pour révéler ton défi.",
                style: TextStyle(color: Colors.white70, height: 1.4),
              ),
              SizedBox(height: 8),
              Text(
                "3. Si tu réussis le défi, la carte te propose de :",
                style: TextStyle(color: Colors.white70, height: 1.4),
              ),
              Text(
                "   • Quitter : Tu distribues toutes les gorgées accumulées !",
                style: TextStyle(color: Color(0xFF10B981), height: 1.4, fontWeight: FontWeight.bold),
              ),
              Text(
                "   • Doubler : La cagnotte double (2 ➔ 4 ➔ 8 ➔ 16...) et le niveau monte !",
                style: TextStyle(color: Color(0xFFA855F7), height: 1.4, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                "4. Si tu échoues un défi, tu dois BOIRE toute la cagnotte accumulée !",
                style: TextStyle(color: Color(0xFFFF2A75), height: 1.4, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Compris !', style: TextStyle(color: Color(0xFFFACE15), fontWeight: FontWeight.bold)),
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
                    Text("${entry.value} 🍺", style: const TextStyle(color: Color(0xFFFACE15), fontWeight: FontWeight.bold)),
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
              backgroundColor: const Color(0xFFFACE15),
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
    Color activeColor = _defiSuccess ? const Color(0xFF10B981) : const Color(0xFFFACE15);
    String currentPlayerName = _players[_currentPlayerIndex];
    String initial = currentPlayerName.isNotEmpty ? currentPlayerName[0].toUpperCase() : "?";

    Color levelColor;
    String levelBadgeText;
    IconData levelIcon;

    if (_currentLevel <= 1) {
      levelColor = const Color(0xFF10B981);
      levelBadgeText = "DÉFI FACILE";
      levelIcon = Icons.sentiment_satisfied_alt_rounded;
    } else if (_currentLevel == 2) {
      levelColor = const Color(0xFFFFB800);
      levelBadgeText = "DÉFI MOYEN";
      levelIcon = Icons.flash_on_rounded;
    } else {
      levelColor = const Color(0xFFFF2A75);
      levelBadgeText = "DÉFI EXTRÊME";
      levelIcon = Icons.local_fire_department_rounded;
    }

    if (_defiSuccess) {
      levelColor = const Color(0xFF10B981);
      levelBadgeText = "DÉFI RÉUSSI 🎉";
      levelIcon = Icons.emoji_events_rounded;
    }

    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text(
          '💰 Quitte ou Double',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded, color: Color(0xFFFACE15)),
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
                  color: const Color(0xFFFACE15).withValues(alpha: 0.5),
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
                        colors: [Color(0xFFFACE15), Color(0xFFFF7A00)],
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
                          "JOUEUR EN DÉFI",
                          style: TextStyle(
                            color: const Color(0xFFFACE15).withValues(alpha: 0.9),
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

            // AFFICHAGE DE LA CAGNOTTE
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: activeColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: activeColor, width: 1.5),
                boxShadow: [
                  BoxShadow(color: activeColor.withValues(alpha: 0.25), blurRadius: 18)
                ],
              ),
              child: Column(
                children: [
                  Text(
                    "CAGNOTTE ACTUELLE",
                    style: TextStyle(
                      color: activeColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "$_currentSips GORGÉE(S)",
                    style: TextStyle(
                      color: activeColor,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "NIVEAU DE CHAÎNE : $_currentLevel",
                      style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // CARTE INTERACTIVE DE DÉFI ET DÉCISION
            Expanded(
              child: GestureDetector(
                onTap: !_defiLauched ? _flipAndGenerateDefi : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _defiSuccess
                          ? [const Color(0xFF0F291E), const Color(0xFF091712)]
                          : (_defiLauched
                              ? [const Color(0xFF1E193B), const Color(0xFF110D27)]
                              : [const Color(0xFF2A2050), const Color(0xFF151030)]),
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: levelColor,
                      width: 2.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: levelColor.withValues(alpha: 0.3),
                        blurRadius: 24,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -10,
                        bottom: -10,
                        child: Icon(
                          _defiLauched ? levelIcon : Icons.touch_app_rounded,
                          size: 140,
                          color: Colors.white.withValues(alpha: 0.03),
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: levelColor.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: levelColor,
                                width: 1.2,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _defiLauched ? levelIcon : Icons.auto_awesome_rounded,
                                  color: levelColor,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _defiLauched ? levelBadgeText : "TOUCHE LA CARTE",
                                  style: TextStyle(
                                    color: levelColor,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 12,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: SingleChildScrollView(
                                physics: const BouncingScrollPhysics(),
                                child: !_defiLauched
                                    ? Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.touch_app_rounded,
                                            size: 56,
                                            color: const Color(0xFFFACE15).withValues(alpha: 0.9),
                                          ),
                                          const SizedBox(height: 12),
                                          const Text(
                                            "Touche la carte pour révéler le défi !",
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      )
                                    : (!_defiSuccess
                                        ? Text(
                                            _currentDefi,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 21,
                                              fontWeight: FontWeight.w700,
                                              height: 1.45,
                                              letterSpacing: 0.2,
                                            ),
                                          )
                                        : Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              const Text(
                                                "Que veux-tu faire ?",
                                                style: TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 16),
                                              SizedBox(
                                                width: double.infinity,
                                                height: 50,
                                                child: ElevatedButton.icon(
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: const Color(0xFF10B981),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(16),
                                                    ),
                                                  ),
                                                  onPressed: _quitter,
                                                  icon: const Icon(Icons.exit_to_app_rounded, color: Colors.black),
                                                  label: Text(
                                                    'QUITTER 🚪 (${_currentSips}g à donner)',
                                                    style: const TextStyle(
                                                      color: Colors.black,
                                                      fontWeight: FontWeight.w900,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 12),
                                              SizedBox(
                                                width: double.infinity,
                                                height: 50,
                                                child: ElevatedButton.icon(
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: const Color(0xFFA855F7),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(16),
                                                    ),
                                                  ),
                                                  onPressed: _doubler,
                                                  icon: const Icon(Icons.rocket_launch_rounded, color: Colors.white),
                                                  label: Text(
                                                    'DOUBLER 🚀 (Prochain enjeu: ${_currentSips * 2}g)',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight: FontWeight.w900,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )),
                              ),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.local_bar_rounded,
                                size: 14,
                                color: Colors.white.withValues(alpha: 0.4),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "Enjeu : $_currentSips Gorgée(s)",
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.5),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // CONTRÔLES DU BAS (UNIQUEMENT POUR VALIDER LE DÉFI)
            if (!_defiLauched) ...[
              Text(
                "👇 Touche la carte ci-dessus pour commencer",
                style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ] else if (_defiLauched && !_defiSuccess) ...[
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
                        onPressed: _onDefiFail,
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
                        onPressed: _onDefiSuccess,
                        child: const Text(
                          'RÉUSSI 🎉',
                          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ] else if (_defiSuccess) ...[
              Text(
                "Fais ton choix directement sur la carte ci-dessus 👆",
                style: TextStyle(color: const Color(0xFF10B981).withValues(alpha: 0.8), fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ],
          ],
        ),
      ),
    );
  }
}