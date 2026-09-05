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
  // --- Embarras & Soirées ---
  Challenge(text: "Quelle est la pire bêtise que tu aies faite sous l'effet de l'alcool sans que personne ne le sache ?", penaltySips: 4),
  Challenge(text: "As-tu déjà fait semblant de reconnaître quelqu'un alors que tu n'avais aucune idée de qui c'était ?", penaltySips: 2),
  Challenge(text: "Quel est le pire t-shirt ou style vestimentaire que tu aies porté dans ta vie ?", penaltySips: 3),
  Challenge(text: "As-tu déjà menti sur ta situation financière pour impressionner des gens ?", penaltySips: 4),
  Challenge(text: "Quelle est la recherche la plus gênante que tu aies faite récemment sur YouTube ?", penaltySips: 3),
  Challenge(text: "As-tu déjà profité qu'un ami dorme pour lui faire une crasse ou une farce ?", penaltySips: 3),
  Challenge(text: "Quel est le pire film pour lequel tu as payé une place au cinéma ?", penaltySips: 2),
  Challenge(text: "As-tu déjà prétendu être occupé pour ne pas avoir à aider quelqu'un à déménager ?", penaltySips: 3),
  Challenge(text: "Quelle est la chose la plus ridicule qui te stress au quotidien ?", penaltySips: 2),
  Challenge(text: "As-tu déjà cassé un téléphone par pur énervement ?", penaltySips: 4),
  Challenge(text: "Quel est le pire plat qu'on t'ait servi et que tu as forcé à manger par politesse ?", penaltySips: 3),
  Challenge(text: "As-tu déjà fait semblant de pleurer pour obtenir quelque chose ?", penaltySips: 4),
  Challenge(text: "Quelle est la plus grande somme d'argent que tu aies perdue bêtement ?", penaltySips: 3),
  Challenge(text: "As-tu déjà utilisé les affaires de ton coloc ou partenaire sans lui demander ?", penaltySips: 2),
  Challenge(text: "Quel est le dernier truc pueril que tu aies fait alors que tu es adulte ?", penaltySips: 2),

  // --- Relations & Drague ---
  Challenge(text: "Quel est le pire râteau que tu aies donné ou reçu de toute ta vie ?", penaltySips: 4),
  Challenge(text: "As-tu déjà envoyé un message à la mauvaise personne avec des propos compromettants ?", penaltySips: 5),
  Challenge(text: "Quelle est la raison la plus absurde pour laquelle tu as arrêté de parler à quelqu'un ?", penaltySips: 3),
  Challenge(text: "As-tu déjà liké une vieille photo d'un crush par erreur en espionnant son compte ?", penaltySips: 4),
  Challenge(text: "Qui autour de cette table penses-tu être le plus mauvais en séduction ?", penaltySips: 4),
  Challenge(text: "As-tu déjà menti sur tes goûts musicaux ou cinématographiques pour séduire ?", penaltySips: 2),
  Challenge(text: "Quel est le pire cadeau romantique qu'on t'ait jamais offert ?", penaltySips: 3),
  Challenge(text: "As-tu déjà flirté avec le voisin ou la voisine juste pour passer le temps ?", penaltySips: 3),
  Challenge(text: "Quelle est la pire habitude qu'un de tes ex avait au quotidien ?", penaltySips: 3),
  Challenge(text: "As-tu déjà fait un faux compte pour espionner quelqu'un sur les réseaux ?", penaltySips: 4),
  Challenge(text: "Quel est le surnom le plus ridicule que tu donnes secrètement à quelqu'un d'ici ?", penaltySips: 4),
  Challenge(text: "As-tu déjà annulé un rdv amical au tout dernier moment sans vraie raison ?", penaltySips: 3),

  // --- Secrets & Petits Travers ---
  Challenge(text: "Quelle est la pire excuse que tu aies donnée pour être en retard au travail ou en cours ?", penaltySips: 3),
  Challenge(text: "As-tu déjà pris un objet en souvenir dans un hôtel ou un restaurant sans payer ?", penaltySips: 3),
  Challenge(text: "Quel est ton plus grand complexe que personne ne remarque jamais ?", penaltySips: 4),
  Challenge(text: "As-tu déjà fait semblant d'aimer un cadeau de Noël alors que tu le détestais ?", penaltySips: 2),
  Challenge(text: "Quelle est la chose la plus bizarre que tu fasses quand tu es seul chez toi ?", penaltySips: 3),
  Challenge(text: "As-tu déjà utilisé l'application de quelqu'un d'autre sans qu'il le sache ?", penaltySips: 4),
  Challenge(text: "Quel est le plus gros mensonge qu'on t'ait fait croire pendant des années ?", penaltySips: 3),
  Challenge(text: "As-tu déjà espionné les conversations d'inconnus dans le train ou le bus ?", penaltySips: 2),
  Challenge(text: "Quelle est la pire superstition à laquelle tu obéis encore aujourd'hui ?", penaltySips: 2),
  Challenge(text: "As-tu déjà fait semblant d'être au téléphone pour éviter de parler à quelqu'un ?", penaltySips: 3),
  Challenge(text: "Quel est le pire conseil de vie qu'on t'ait donné et que tu as suivi ?", penaltySips: 3),
  Challenge(text: "As-tu déjà caché de la nourriture pour ne pas avoir à la partager ?", penaltySips: 2),
  Challenge(text: "Quelle est la dernière fois où tu as menti à ton/ta meilleur(e) ami(e) ?", penaltySips: 4),
  // --- Secrets, Hontes & Bêtises (1 à 50) ---
  Challenge(text: "Quelle est la chose la plus ridicule pour laquelle tu as déjà pleuré ?", penaltySips: 2),
  Challenge(text: "As-tu déjà fait semblant d'aimer un cadeau de Noël avant de le revendre ou donner ?", penaltySips: 3),
  Challenge(text: "Quel est ton pire souvenir d'emboutissage ou d'accrochage en voiture/vélo ?", penaltySips: 3),
  Challenge(text: "As-tu déjà menti sur ta date de naissance sur Internet ?", penaltySips: 2),
  Challenge(text: "Quelle est la recherche Google la plus bizarre que tu aies faite cette semaine ?", penaltySips: 3),
  Challenge(text: "As-tu déjà fouillé dans l'historique d'ordinateur d'un ami ?", penaltySips: 4),
  Challenge(text: "Quel est le plat le plus bizarre que tu aies mangé par politesse chez quelqu'un ?", penaltySips: 3),
  Challenge(text: "As-tu déjà cassé un meuble IKEA ou un objet chez toi en te mettant en colère ?", penaltySips: 3),
  Challenge(text: "Quelle est la pire excuse que tu aies sortie pour ne pas aller en cours ou au boulot ?", penaltySips: 3),
  Challenge(text: "As-tu déjà prétendu être malade pour ne pas voir des amis autour de cette table ?", penaltySips: 4),
  Challenge(text: "Quelle est la chose la plus embarrassante que tu aies faite en dormant ?", penaltySips: 3),
  Challenge(text: "As-tu déjà mangé de la nourriture périmée depuis plusieurs semaines ?", penaltySips: 2),
  Challenge(text: "Quel est le plus gros mensonge que tu aies raconté à un professeur ?", penaltySips: 3),
  Challenge(text: "As-tu déjà été banni d'un groupe WhatsApp ou d'un réseau social ?", penaltySips: 3),
  Challenge(text: "Quelle est la pire coupe de cheveux que tu aies eue dans ta vie ?", penaltySips: 2),
  Challenge(text: "As-tu déjà fait semblant de parler une langue étrangère devant un inconnu ?", penaltySips: 2),
  Challenge(text: "Quel est le plus gros montant d'argent que tu aies perdu au jeu ou dans une arnaque ?", penaltySips: 4),
  Challenge(text: "As-tu déjà dit 'je suis en route' alors que tu étais encore chez toi en pyjama ?", penaltySips: 2),
  Challenge(text: "Quelle est la pire superstition à laquelle tu obéis secrètement ?", penaltySips: 2),
  Challenge(text: "As-tu déjà failli te faire arrêter par la police pour une futilité ?", penaltySips: 4),
  Challenge(text: "Quel est l'objet le plus inutile que tu aies acheté sur un coup de tête ?", penaltySips: 3),
  Challenge(text: "As-tu déjà prétendu connaître un film ou une série alors que tu ne l'avais jamais vu ?", penaltySips: 2),
  Challenge(text: "Quelle est la plus grande honte que tu aies vécue lors d'une présentation orale ?", penaltySips: 3),
  Challenge(text: "As-tu déjà mangé un aliment tombé par terre depuis plus de 10 secondes ?", penaltySips: 2),
  Challenge(text: "Quel est le pire t-shirt que tu aies porté en public sans te rendre compte qu'il était moche ?", penaltySips: 2),
  Challenge(text: "As-tu déjà fait semblant de téléphoner pour éviter de croiser quelqu'un dans la rue ?", penaltySips: 3),
  Challenge(text: "Quelle est la pire chose que tu aies dite sous le coup de l'énervement ?", penaltySips: 4),
  Challenge(text: "As-tu déjà caché une mauvaise note ou une bêtise à tes parents pendant des années ?", penaltySips: 3),
  Challenge(text: "Quel est le film pour enfants devant lequel tu pleures à tous les coups ?", penaltySips: 2),
  Challenge(text: "As-tu déjà failli mettre le feu à ta cuisine par inadvertance ?", penaltySips: 3),
  Challenge(text: "Quelle est la pire phrase d'accroche qu'on t'ait dite sur une appli de rencontre ?", penaltySips: 2),
  Challenge(text: "As-tu déjà fait semblant de comprendre une blague alors que tu n'avais rien pigé ?", penaltySips: 2),
  Challenge(text: "Quel est le pire surnom qu'on t'ait donné au collège ou lycée ?", penaltySips: 2),
  Challenge(text: "As-tu déjà fouillé dans les placards de la salle de bain chez des hôtes ?", penaltySips: 4),
  Challenge(text: "Quelle est ta phobie la plus absurde ou ridicule ?", penaltySips: 2),
  Challenge(text: "As-tu déjà pris le transport en commun sans payer de ticket ?", penaltySips: 3),
  Challenge(text: "Quel est le pire conseil de vie qu'on t'ait jamais donné ?", penaltySips: 2),
  Challenge(text: "As-tu déjà utilisé le compte Netflix/Spotify de quelqu'un sans son accord ?", penaltySips: 3),
  Challenge(text: "Quelle est la chose la plus bizarre que tu aies achetée sur Amazon ou AliExpress ?", penaltySips: 2),
  Challenge(text: "As-tu déjà effacé une photo de réseau social parce qu'elle n'avait pas assez de likes ?", penaltySips: 2),
  Challenge(text: "Quel est le jeu vidéo sur lequel tu as gâché le plus d'heures de ta vie ?", penaltySips: 2),
  Challenge(text: "As-tu déjà failli rater un avion ou un train à cause de ta panne de réveil ?", penaltySips: 3),
  Challenge(text: "Quelle est la pire odeur que tu aimes secrètement respirer ?", penaltySips: 2),
  Challenge(text: "As-tu déjà bloqué quelqu'un sans aucune explication (ghosting) ?", penaltySips: 3),
  Challenge(text: "Quel est le pire mensonge que tu aies sorti sur ton CV ?", penaltySips: 3),
  Challenge(text: "As-tu déjà fait tomber ton téléphone dans les toilettes ou dans l'eau ?", penaltySips: 3),
  Challenge(text: "Quelle est la chose la plus ridicule qui te met de mauvaise humeur le matin ?", penaltySips: 2),
  Challenge(text: "As-tu déjà prétendu être calé en vin ou en cuisine alors que tu n'y connaissais rien ?", penaltySips: 2),
  Challenge(text: "Quel est le pire cadeau d'anniversaire qu'un ami t'ait jamais offert ?", penaltySips: 3),
  Challenge(text: "As-tu déjà regretté d'avoir envoyé un message immédiatement après l'avoir rédigé ?", penaltySips: 3),

  // --- Relations, Amour & Soirée (51 à 100) ---
  Challenge(text: "As-tu déjà eu un crush sur le frère ou la sœur d'un de tes amis ?", penaltySips: 4),
  Challenge(text: "Quel est le pire râteau que tu aies pris lors d'une soirée ?", penaltySips: 4),
  Challenge(text: "As-tu déjà envoyé un message 'Tu me manques' sous l'effet de l'alcool ?", penaltySips: 4),
  Challenge(text: "Qui autour de cette table penses-tu être le plus mauvais en drague ?", penaltySips: 4),
  Challenge(text: "As-tu déjà stalké un ex pendant plus de 30 minutes sur les réseaux sociaux ?", penaltySips: 3),
  Challenge(text: "Quelle est la raison la plus stupide pour laquelle tu as rompu avec quelqu'un ?", penaltySips: 3),
  Challenge(text: "As-tu déjà embrassé deux personnes différentes lors de la même soirée ?", penaltySips: 4),
  Challenge(text: "Quel joueur ici présent te paraît être le plus mystérieux ?", penaltySips: 2),
  Challenge(text: "As-tu déjà fait semblant d'être en couple pour qu'on te laisse tranquille ?", penaltySips: 2),
  Challenge(text: "Quelle est la pire disquette de drague qu'on t'ait sortie en boîte ?", penaltySips: 2),
  Challenge(text: "As-tu déjà espionné le téléphone de ton partenaire sans qu'il le sache ?", penaltySips: 5),
  Challenge(text: "Quel est le plus grand red flag chez quelqu'un que tu as ignoré par attirance ?", penaltySips: 3),
  Challenge(text: "As-tu déjà réutilisé un cadeau d'un ex pour l'offrir à quelqu'un d'autre ?", penaltySips: 4),
  Challenge(text: "Qui dans ce groupe penses-tu être le plus susceptible de se marier en premier ?", penaltySips: 2),
  Challenge(text: "As-tu déjà menti sur ton statut amoureux pour plaire à quelqu'un ?", penaltySips: 4),
  Challenge(text: "Quelle a été ta pire expérience de date Tinder/Hinge/Bumble ?", penaltySips: 3),
  Challenge(text: "As-tu déjà fait un faux compte pour suivre la story de quelqu'un ?", penaltySips: 4),
  Challenge(text: "Quel est le surnom le plus niais qu'on t'ait donné dans une relation ?", penaltySips: 2),
  Challenge(text: "As-tu déjà prétendu aimer un genre de musique juste pour séduire un crush ?", penaltySips: 3),
  Challenge(text: "Qui autour de cette table serait le pire colocataire selon toi ?", penaltySips: 4),
  Challenge(text: "As-tu déjà regretté d'avoir embrassé quelqu'un dès le lendemain matin ?", penaltySips: 3),
  Challenge(text: "Quelle est la plus grande preuve de jalousie que tu aies faite ?", penaltySips: 4),
  Challenge(text: "As-tu déjà menti à tes amis pour passer de la musique que toi seul aimais ?", penaltySips: 2),
  Challenge(text: "Quel joueur ici présent te semble avoir la meilleure garde-robe ?", penaltySips: 2),
  Challenge(text: "As-tu déjà gardé les vêtements d'un ex après la rupture ?", penaltySips: 3),
  Challenge(text: "Quelle est la pire crise de colère que tu aies piquée en public ?", penaltySips: 4),
  Challenge(text: "As-tu déjà été amoureux du professeur ou du patron de tes rêves ?", penaltySips: 2),
  Challenge(text: "Qui dans cette pièce te paraît être le plus gourmand en soirée ?", penaltySips: 2),
  Challenge(text: "As-tu déjà prétendu connaître une célébrité pour frimer devant des gens ?", penaltySips: 3),
  Challenge(text: "Quelle est la pire habitude qu'un ex avait et que tu ne supportais plus ?", penaltySips: 3),
  Challenge(text: "As-tu déjà liké une photo d'il y a 3 ans par mégarde en stalkant ?", penaltySips: 4),
  Challenge(text: "Quel est le pire râteau que tu aies infligé à quelqu'un ?", penaltySips: 3),
  Challenge(text: "As-tu déjà menti sur tes compétences au lit pour faire le frimeur ?", penaltySips: 5),
  Challenge(text: "Qui autour de cette table serait le premier à être éliminé sur une île déserte ?", penaltySips: 3),
  Challenge(text: "As-tu déjà flirté avec le voisin ou la voisine de table au restaurant ?", penaltySips: 3),
  Challenge(text: "Quelle est la pire chanson que tu écoutes secrètement quand tu es seul ?", penaltySips: 2),
  Challenge(text: "As-tu déjà utilisé l'excuse du 'pas de batterie' pour ne pas répondre ?", penaltySips: 2),
  Challenge(text: "Quel joueur ici présent te semble être le plus rancunier ?", penaltySips: 3),
  Challenge(text: "As-tu déjà fait semblant de ne pas entendre quelqu'un qui t'appelait ?", penaltySips: 2),
  Challenge(text: "Quelle est la pire chose que tu aies dite sur un ami derrière son dos ?", penaltySips: 5),
  Challenge(text: "As-tu déjà menti sur ton âge pour paraître plus vieux ou plus jeune ?", penaltySips: 3),
  Challenge(text: "Quel est le endroit le plus étrange où tu aies embrassé quelqu'un ?", penaltySips: 3),
  Challenge(text: "As-tu déjà fait semblant d'être bourré pour justifier une bêtise ?", penaltySips: 3),
  Challenge(text: "Qui autour de la table a la personnalité la plus imprévisible selon toi ?", penaltySips: 3),
  Challenge(text: "As-tu déjà envoyé un message à la mauvaise personne par inattention ?", penaltySips: 4),
  Challenge(text: "Quelle est la plus grande marque d'affection déplacée qu'on t'ait faite ?", penaltySips: 3),
  Challenge(text: "As-tu déjà fait semblant de dormir pour éviter une conversation ?", penaltySips: 2),
  Challenge(text: "Quel est le joueur que tu choisirais pour t'aider à cacher un secret ?", penaltySips: 2),
  Challenge(text: "As-tu déjà annulé un rdv avec un ami juste parce que tu avais la flemme ?", penaltySips: 3),
  Challenge(text: "Quelle est la pire habitude que tu aies au lit quand tu dors ?", penaltySips: 2),

  // --- Vie de Tous les Jours & Pensées Secrètes (101 à 150) ---
  Challenge(text: "Quel est le pire travail ou job d'été que tu aies exercé ?", penaltySips: 2),
  Challenge(text: "As-tu déjà volé de la nourriture dans le frigo de tes colos ou amis ?", penaltySips: 3),
  Challenge(text: "Quelle est la chose la plus chère que tu aies cassée par accident ?", penaltySips: 3),
  Challenge(text: "As-tu déjà critiqué la tenue de quelqu'un présent autour de cette table ?", penaltySips: 4),
  Challenge(text: "Quel est le mensonge le plus absurde que tu aies fait croire à un enfant ?", penaltySips: 2),
  Challenge(text: "As-tu déjà fait semblant d'aimer un film culte pour ne pas passer pour un inculte ?", penaltySips: 2),
  Challenge(text: "Quelle est ta plus grande peur pour ton avenir professionnel ?", penaltySips: 3),
  Challenge(text: "As-tu déjà gardé de l'argent trouvé par terre sans chercher le propriétaire ?", penaltySips: 2),
  Challenge(text: "Quel joueur ici présent te semble être le plus ordonné chez lui ?", penaltySips: 2),
  Challenge(text: "As-tu déjà menti à un médecin sur ton hygiène de vie ?", penaltySips: 3),
  Challenge(text: "Quelle est la pire manie que tu ne peux pas t'empêer de faire ?", penaltySips: 2),
  Challenge(text: "As-tu déjà fait semblant de pleurer pour éviter une amende ou une dispute ?", penaltySips: 4),
  Challenge(text: "Quel est le pire conseil de drague que tu aies donné à un ami ?", penaltySips: 3),
  Challenge(text: "As-tu déjà failli rater un examen parce que tu avais révisé la mauvaise matière ?", penaltySips: 3),
  Challenge(text: "Quelle est la chose la plus enfantine que tu fasses encore en privé ?", penaltySips: 2),
  Challenge(text: "As-tu déjà été jaloux du succès ou du travail d'un ami proche ?", penaltySips: 4),
  Challenge(text: "Quel est le pire achat de vêtement que tu n'as jamais porté ?", penaltySips: 2),
  Challenge(text: "As-tu déjà failli te faire virer d'un groupe ou d'un club ?", penaltySips: 3),
  Challenge(text: "Quelle est la recherche la plus gênante présente dans ton téléphone ?", penaltySips: 4),
  Challenge(text: "As-tu déjà menti sur le fait d'avoir lu un livre classique ?", penaltySips: 2),
  Challenge(text: "Quel joueur ici présent est selon toi le plus susceptible de devenir millionnaire ?", penaltySips: 2),
  Challenge(text: "As-tu déjà jeté un objet de valeur par erreur dans la poubelle ?", penaltySips: 3),
  Challenge(text: "Quelle est la pire bêtise que tu aies faite sur le téléphone de tes parents ?", penaltySips: 3),
  Challenge(text: "As-tu déjà fait semblant de savoir jouer d'un instrument de musique ?", penaltySips: 2),
  Challenge(text: "Quel est le pire moment de solitude que tu aies vécu au supermarché ?", penaltySips: 2),
  Challenge(text: "As-tu déjà prétendu ne pas avoir reçu un mail important ?", penaltySips: 3),
  Challenge(text: "Quelle est ta plus grande insécurité physique que tu essaies de cacher ?", penaltySips: 4),
  Challenge(text: "As-tu déjà critiqué la nourriture cuisinée par ta propre famille ?", penaltySips: 3),
  Challenge(text: "Quel joueur autour de la table a selon toi le rire le plus contagieux ?", penaltySips: 2),
  Challenge(text: "As-tu déjà envoyé un message vocal embarrassant sans le vouloir ?", penaltySips: 3),
  Challenge(text: "Quelle est la pire superstition que tu respectes religieusement ?", penaltySips: 2),
  Challenge(text: "As-tu déjà fait tomber ton téléphone sur ton visage en étant allongé ?", penaltySips: 1),
  Challenge(text: "Quel est le pire voyage ou séjour que tu aies passé ?", penaltySips: 3),
  Challenge(text: "As-tu déjà menti sur tes origines ou ta ville de naissance pour faire stylé ?", penaltySips: 3),
  Challenge(text: "Quelle est la chose la plus absurde que tu aies faite par ennui ?", penaltySips: 2),
  Challenge(text: "As-tu déjà caché tes mauvaises habitudes à ton/ta partenaire ?", penaltySips: 3),
  Challenge(text: "Quel joueur ici présent a la personnalité la plus similaire à la tienne ?", penaltySips: 2),
  Challenge(text: "As-tu déjà eu une amende ridicule pour ne pas avoir respecté une consigne simple ?", penaltySips: 2),
  Challenge(text: "Quelle est la pire dispute de famille dont tu te souviennes ?", penaltySips: 4),
  Challenge(text: "As-tu déjà prétendu être allergique à un aliment juste parce que tu le détestais ?", penaltySips: 2),
  Challenge(text: "Quel est le plus grand regret de ta vie scolaire ou universitaire ?", penaltySips: 3),
  Challenge(text: "As-tu déjà fouillé dans le portefeuille de quelqu'un sans permission ?", penaltySips: 4),
  Challenge(text: "Quelle est la pire phrase que tu aies dite sous le coup de la colère ?", penaltySips: 4),
  Challenge(text: "As-tu déjà fait semblant d'être fan d'une équipe de sport pour intégrer un groupe ?", penaltySips: 2),
  Challenge(text: "Quel joueur autour de la table te paraît être le plus spontané ?", penaltySips: 2),
  Challenge(text: "As-tu déjà râté un rdv important parce que tu étais absorbé par un jeu vidéo ?", penaltySips: 3),
  Challenge(text: "Quelle est la chose la plus gênante que tu aies cherchée sur TikTok ?", penaltySips: 3),
  Challenge(text: "As-tu déjà fait semblant de ne pas connaître une personne célèbre devant tes amis ?", penaltySips: 2),
  Challenge(text: "Quel est le pire mensonge que tu aies proféré aujourd'hui ?", penaltySips: 4),
  Challenge(text: "Si tu devais donner un gage au joueur à ta gauche, ce serait quoi ?", penaltySips: 3),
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
  // --- Physiques & Mimes ---
  Challenge(text: "Fais 15 pompes en comptant à haute voix avec un accent étranger.", penaltySips: 3),
  Challenge(text: "Imite un présentateur météo au milieu d'un ouragan catégorie 5 pendant 30s.", penaltySips: 3),
  Challenge(text: "Marche comme un pingouin avec un livre en équilibre sur la tête.", penaltySips: 3),
  Challenge(text: "Mime un chirurgien qui fait une opération très délicate en panique.", penaltySips: 3),
  Challenge(text: "Reste en position de chaise contre le mur pendant 45 secondes sans parler.", penaltySips: 4),
  Challenge(text: "Fais semblant d'être un robot dont la batterie est en train de s'éteindre.", penaltySips: 2),
  Challenge(text: "Imite le bruit d'une tronçonneuse qui galère à démarrer pendant 15 secondes.", penaltySips: 3),
  Challenge(text: "Fais une démonstration de salsa tout seul au milieu de la pièce pendant 30 secondes.", penaltySips: 3),
  Challenge(text: "Mime la scène d'un saut en parachute extrême de la sortie du salon au canapé.", penaltySips: 3),
  Challenge(text: "Garde les yeux fermés pendant tout le tour du joueur suivant.", penaltySips: 2),

  // --- Interactions & Téléphone ---
  Challenge(text: "Envoie un message vocal à ton 3ème contact en poussant des cris d'animaux.", penaltySips: 5),
  Challenge(text: "Laisse la personne à ta gauche te faire la coiffure la plus absurde possible.", penaltySips: 4),
  Challenge(text: "Lis la dernière note de ton téléphone avec une voix tragique et théâtrale.", penaltySips: 3),
  Challenge(text: "Laisse le groupe choisir la photo de profil de ton compte pendant 1h.", penaltySips: 5),
  Challenge(text: "Fais une déclaration d'amour passionnée à un objet aléatoire de la pièce.", penaltySips: 3),
  Challenge(text: "Montre à tout le monde l'historique de tes 3 dernières recherches sur ton téléphone.", penaltySips: 4),
  Challenge(text: "Appelle un ami et demande-lui la recette d'une omelette avec une voix terrifiée.", penaltySips: 5),
  Challenge(text: "Laisse ton voisin de droite écrire un mot rigolo sur ta main au stylo.", penaltySips: 2),
  Challenge(text: "Fixe le joueur en face de toi pendant 30 secondes sans cligner des yeux ni rire.", penaltySips: 3),
  Challenge(text: "Envoie 'Il faut qu'on parle...' à ton dernier contact puis mets ton téléphone en mode avion.", penaltySips: 5),

  // --- Ridicule & Soirée ---
  Challenge(text: "Parle en chuchotant de façon très mystérieuse pendant tout ton prochain tour.", penaltySips: 2),
  Challenge(text: "Mets un coussin sur ta tête et porte-le jusqu'à ton prochain tour.", penaltySips: 2),
  Challenge(text: "Comporte-toi comme si tu étais un présentateur de journal télévisé très sérieux.", penaltySips: 3),
  Challenge(text: "Fais un discours d'adieu émouvant comme si tu partais vivre sur la Lune.", penaltySips: 3),
  Challenge(text: "Demande la permission de parler à ton voisin de droite pendant les 2 prochains tours.", penaltySips: 3),
  Challenge(text: "Fais semblant d'être un commentateur de match sur les faits et gestes des joueurs.", penaltySips: 3),
  Challenge(text: "Imite le bruit et la démarche d'un singe qui cherche des poux sur ses amis.", penaltySips: 3),
  Challenge(text: "Fais un compliment exagéré et très poétique à chacun des joueurs.", penaltySips: 2),
  Challenge(text: "Mets ton t-shirt à l'envers (devant-derrière) jusqu'au prochain tour.", penaltySips: 3),
  Challenge(text: "Chante la chanson 'Une souris verte' avec une voix d'opéra.", penaltySips: 3),
  // --- Mimes, Gestes & Physique (1 à 50) ---
  Challenge(text: "Fais 15 pompes en comptant très fort avec la voix d'un canard.", penaltySips: 3),
  Challenge(text: "Imite le rugissement d'un lion qui essaie de faire peur à une mouche pendant 20s.", penaltySips: 3),
  Challenge(text: "Marche comme un crabe d'un bout à l'autre de la pièce sans t'arrêter.", penaltySips: 2),
  Challenge(text: "Fais semblant d'être un commentateur de catch sur les gestes du joueur à ta droite.", penaltySips: 3),
  Challenge(text: "Reste en position de planche pendant 40 secondes les yeux fermés.", penaltySips: 4),
  Challenge(text: "Fais la meilleure imitation d'une poule qui pond un œuf en panique pendant 15s.", penaltySips: 3),
  Challenge(text: "Mime un chirurgien stressé qui opère avec des moufles.", penaltySips: 3),
  Challenge(text: "Imite le bruit d'une tronçonneuse qui démarre difficilement pendant 15 secondes.", penaltySips: 3),
  Challenge(text: "Fais 20 squats rapides en comptant dans une langue étrangère.", penaltySips: 3),
  Challenge(text: "Mime la traversée d'un champ de mines très attentivement.", penaltySips: 2),
  Challenge(text: "Imite la démarche d'un robot dont la batterie est à 1% pendant 20 secondes.", penaltySips: 3),
  Challenge(text: "Fais 10 fentes avant sautées en gardant les bras levés vers le ciel.", penaltySips: 3),
  Challenge(text: "Mime un skieur qui descend une piste noire très pentue et perd ses bâtons.", penaltySips: 2),
  Challenge(text: "Fais semblant d'être pris dans une tempête de vent géante dans la pièce.", penaltySips: 3),
  Challenge(text: "Imite la voix du GPS qui s'énerve parce qu'on s'est trompé de route.", penaltySips: 3),
  Challenge(text: "Fais le pont ou touche tes pieds sans plier les genoux pendant 20 secondes.", penaltySips: 2),
  Challenge(text: "Mime un joueur de tennis qui rate un service décisif à Roland-Garros.", penaltySips: 2),
  Challenge(text: "Fais 15 jumping jacks en criant le nom d'un légume à chaque saut.", penaltySips: 2),
  Challenge(text: "Imite le miaulement d'un chat qui veut absoluement à manger pendant 20 secondes.", penaltySips: 3),
  Challenge(text: "Mime une personne qui tente d'enfiler des jeans beaucoup trop serrés.", penaltySips: 2),
  Challenge(text: "Fais la chaise contre le mur pendant 45 secondes sans émettre un seul son.", penaltySips: 4),
  Challenge(text: "Imite le son d'une sirène de pompier avec ta bouche pendant 15 secondes.", penaltySips: 2),
  Challenge(text: "Mime un alpiniste accroché à une paroi rocheuse très haute.", penaltySips: 2),
  Challenge(text: "Fais 10 pompes les mains très rapprochées (pompes diamant).", penaltySips: 3),
  Challenge(text: "Imite le grognement d'un ours mécontent qu'on vient de réveiller.", penaltySips: 2),
  Challenge(text: "Mime un gardien de but qui arrête un penalty décisif de manière spectaculaire.", penaltySips: 2),
  Challenge(text: "Fais 20 petits sauts sur une seule leg sans perdre ton équilibre.", penaltySips: 2),
  Challenge(text: "Imite le chant du coq très tôt le matin de toutes tes forces.", penaltySips: 3),
  Challenge(text: "Mime un magicien dont le tour de magie échoue lamentablement.", penaltySips: 2),
  Challenge(text: "Fais 12 squats sautés très dynamiques.", penaltySips: 3),
  Challenge(text: "Imite le bruit d'un hélicoptère en faisant des tours sur toi-même.", penaltySips: 3),
  Challenge(text: "Mime un boxeur à l'entraînement intensif devant son miroir.", penaltySips: 2),
  Challenge(text: "Fais semblant d'être un mannequin de haute couture qui défile dans le salon.", penaltySips: 3),
  Challenge(text: "Imite le croassement d'une grenouille au bord d'un étang pendant 15 secondes.", penaltySips: 2),
  Challenge(text: "Mime une personne qui glisse sur une peau de banane de manière théâtrale.", penaltySips: 2),
  Challenge(text: "Fais 10 pompes sur les poings ou sur les genoux sans t'arrêter.", penaltySips: 3),
  Challenge(text: "Imite le bruit d'un pneu qui se dégonfle très lentement.", penaltySips: 1),
  Challenge(text: "Mime un surfeur emporté par une vague géante.", penaltySips: 2),
  Challenge(text: "Fais 15 squats les mains sur les tempes.", penaltySips: 2),
  Challenge(text: "Imite le cri d'une chouette effraie au milieu d'un bois sombre.", penaltySips: 2),
  Challenge(text: "Mime une personne qui tente de monter une côte très raide à vélo.", penaltySips: 2),
  Challenge(text: "Fais 8 fentes arrière alternées de façon fluide.", penaltySips: 2),
  Challenge(text: "Imite le bruit d'un pistolet laser de science-fiction.", penaltySips: 1),
  Challenge(text: "Mime un cuisinier en panique qui fait brûler un plat important.", penaltySips: 2),
  Challenge(text: "Fais 10 jumping jacks en disant 'Hop' à chaque saut.", penaltySips: 2),
  Challenge(text: "Imite le son d'un réveil mécanique qui sonne fort.", penaltySips: 2),
  Challenge(text: "Mime une personne qui tente d'attraper une mouche agaçante.", penaltySips: 2),
  Challenge(text: "Fais 5 burpees complètes en comptant à haute voix.", penaltySips: 3),
  Challenge(text: "Imite le miaulement d'un petit chaton timide pendant 15 secondes.", penaltySips: 1),
  Challenge(text: "Mime un jardinier qui tente de couper une haie beaucoup trop haute.", penaltySips: 2),

  // --- Interactions & Téléphone (51 à 100) ---
  Challenge(text: "Envoie 'Je sais ce que tu as fait l'été dernier' au 4ème contact récents.", penaltySips: 5),
  Challenge(text: "Laisse le joueur à ta droite regarder tes 3 dernières captures d'écran.", penaltySips: 4),
  Challenge(text: "Lis la dernière note de ton téléphone avec une voix tragique et solennelle.", penaltySips: 3),
  Challenge(text: "Laisse le groupe modifier ta photo de profil WhatsApp pendant 1 heure.", penaltySips: 5),
  Challenge(text: "Fais une déclaration d'amour théâtrale à une chaise du salon.", penaltySips: 3),
  Challenge(text: "Montre à tout le monde l'historique de tes 3 dernières recherches sur Google.", penaltySips: 4),
  Challenge(text: "Envoie 'Tu me manques...' au 2ème contact récents sans rien ajouter.", penaltySips: 5),
  Challenge(text: "Laisse la personne à ta gauche te coiffer avec de l'eau ou du gel.", penaltySips: 3),
  Challenge(text: "Fixe les yeux du joueur en face de toi pendant 30 secondes sans cligner ni rire.", penaltySips: 3),
  Challenge(text: "Laisse ton voisin de droite choisir ton fond d'écran pour les prochaines 24h.", penaltySips: 4),
  Challenge(text: "Envoie un vocal en poussant des cris d'animaux au groupe de ta famille.", penaltySips: 5),
  Challenge(text: "Laisse la personne à ta droite te dessiner un petit symbole au stylo sur la main.", penaltySips: 2),
  Challenge(text: "Lis le sujet de tes 3 derniers mails reçus à haute voix devant le groupe.", penaltySips: 3),
  Challenge(text: "Laisse le groupe composer un statut absurde à publier sur tes réseaux sociaux.", penaltySips: 5),
  Challenge(text: "Montre la photo la plus désavantageuse stockée dans ton téléphone aux autres.", penaltySips: 4),
  Challenge(text: "Appelle un contact au hasard et demande-lui la recette d'une omelette avant de raccrocher.", penaltySips: 5),
  Challenge(text: "Laisse ton voisin de gauche consulter ton temps d'écran quotidien au complet.", penaltySips: 3),
  Challenge(text: "Envoie un emoji '💩' à la dernière personne avec qui tu as discuté par message.", penaltySips: 4),
  Challenge(text: "Laisse la personne à ta droite te donner un nouveau prénom pour les 3 prochains tours.", penaltySips: 3),
  Challenge(text: "Montre les 3 derniers comptes que tu as cherchés sur Instagram ou TikTok.", penaltySips: 4),
  Challenge(text: "Laisse le groupe regarder la corbeille de tes photos supprimées.", penaltySips: 4),
  Challenge(text: "Envoie 'Il faut qu'on parle...' à ton 3ème contact récents sur WhatsApp.", penaltySips: 5),
  Challenge(text: "Laisse la personne en face de toi t'écrire un mot discret sur le bras.", penaltySips: 3),
  Challenge(text: "Montre l'application de messagerie de ton choix au joueur à ta gauche.", penaltySips: 4),
  Challenge(text: "Laisse ton voisin de droite envoyer un vocal amusant au contact de ton choix.", penaltySips: 4),
  Challenge(text: "Envoie une émote '🤡' sous la dernière story postée par un ami.", penaltySips: 4),
  Challenge(text: "Laisse le groupe lire l'intitulé des 3 dernières vidéos vues sur ton téléphone.", penaltySips: 3),
  Challenge(text: "Montre les 3 derniers SMS privés que tu as reçus aujourd'hui.", penaltySips: 4),
  Challenge(text: "Laisse la personne à ta gauche choisir le filtre avec lequel tu dois prendre un selfie.", penaltySips: 3),
  Challenge(text: "Envoie 'Coucou' au 5ème contact de ton répertoire téléphonique sans rien ajouter.", penaltySips: 4),
  Challenge(text: "Laisse ton voisin de droite regarder la liste de tes contacts favoris.", penaltySips: 3),
  Challenge(text: "Montre l'historique de tes 3 derniers appels manqués au groupe.", penaltySips: 3),
  Challenge(text: "Laisse la personne à ta droite poster un commentaire sous une vidéo au hasard.", penaltySips: 3),
  Challenge(text: "Envoie un vocal où tu imites une trompette au dernier groupe de discussion.", penaltySips: 5),
  Challenge(text: "Laisse le groupe choisir une photo embarrassante de ta galerie à montrer.", penaltySips: 4),
  Challenge(text: "Montre tes abonnements récents sur Instagram/TikTok au joueur à ta gauche.", penaltySips: 3),
  Challenge(text: "Laisse ton voisin de droite t'inventer une biographie ridicule à dire aux autres.", penaltySips: 3),
  Challenge(text: "Envoie 'J'ai fait une grosse bêtise...' à un ami proche et montre sa réponse.", penaltySips: 5),
  Challenge(text: "Laisse la personne à ta droite te choisir un accessoire à porter sur la tête.", penaltySips: 3),
  Challenge(text: "Montre la vidéo la plus bizarre stockée dans tes enregistrements.", penaltySips: 3),
  Challenge(text: "Laisse le groupe décider d'un mot que tu dois prononcer à chaque phrase.", penaltySips: 3),
  Challenge(text: "Envoie une émote '❤️' sous la photo de la personne de ton choix.", penaltySips: 4),
  Challenge(text: "Laisse ton voisin de gauche consulter ton application de messagerie.", penaltySips: 4),
  Challenge(text: "Montre le dernier commentaire que tu as posté sur les réseaux sociaux.", penaltySips: 3),
  Challenge(text: "Laisse la personne à ta gauche poser une question gênante à laquelle tu dois répondre.", penaltySips: 4),
  Challenge(text: "Envoie 'Je sais tout...' à un contact au hasard de ton répertoire.", penaltySips: 5),
  Challenge(text: "Laisse le groupe choisir une musique sur laquelle tu dois fredonner.", penaltySips: 3),
  Challenge(text: "Montre les 3 derniers morceaux de musique écoutés dans ton lecteur.", penaltySips: 2),
  Challenge(text: "Laisse ton voisin de droite t'inventer une punition amicale si tu perds.", penaltySips: 3),
  Challenge(text: "Envoie un selfie grimace au contact de ton choix et garde la photo.", penaltySips: 4),

  // --- Rôles, Ridicules & Ambiance de Soirée (101 à 150) ---
  Challenge(text: "Parle en rimes jusqu'à ton prochain tour sous peine de boire 1 gorgée par faute.", penaltySips: 3),
  Challenge(text: "Fais une critique culinaire dramatique de 30s sur un simple verre d'eau.", penaltySips: 2),
  Challenge(text: "Vends une chaussette usée au joueur de ton choix comme si c'était un produit de luxe.", penaltySips: 2),
  Challenge(text: "Comporte-toi comme un majordome anglais très classe pendant 2 tours.", penaltySips: 3),
  Challenge(text: "Fais un discours d'adieu émouvant comme si tu partais pour une mission sur Mars.", penaltySips: 3),
  Challenge(text: "Parle uniquement en chuchotant de façon très mystérieuse pendant 2 tours.", penaltySips: 2),
  Challenge(text: "Mets tes vêtements à l'envers (devant-derrière) jusqu'au prochain tour.", penaltySips: 3),
  Challenge(text: "Propose un toast poétique et théâtral en l'honneur du groupe.", penaltySips: 2),
  Challenge(text: "Chante la chanson 'Une souris verte' avec une voix d'opéra impressionnante.", penaltySips: 3),
  Challenge(text: "Comporte-toi comme si tu étais un présentateur de journal télévisé très sérieux.", penaltySips: 3),
  Challenge(text: "Fais un compliment très spécifique et exagéré à chaque joueur autour de la table.", penaltySips: 2),
  Challenge(text: "Assieds-toi par terre sous la table pour tout ton prochain tour.", penaltySips: 3),
  Challenge(text: "Fais la démonstration d'une marche de mannequin Haute Couture dans le salon.", penaltySips: 3),
  Challenge(text: "Imite le comportement d'une personne âgée qui se plaint du temps qu'il fait.", penaltySips: 2),
  Challenge(text: "Parle avec un accent québécois très exagéré pendant 2 tours complets.", penaltySips: 3),
  Challenge(text: "Fais semblant d'être un sommelier qui goûte un grand vin imaginaire.", penaltySips: 2),
  Challenge(text: "Mets un coussin sur ta tête et porte-le en équilibre jusqu'à ton prochain tour.", penaltySips: 2),
  Challenge(text: "Donne un cours de fitness improvisé de 20 secondes à tous les joueurs.", penaltySips: 2),
  Challenge(text: "Imite une personne qui essaie de cacher qu'elle vient de marcher sur une crotte.", penaltySips: 2),
  Challenge(text: "Parle sans jamais bouger les lèvres jusqu'à ton prochain tour.", penaltySips: 3),
  Challenge(text: "Fais semblant d'être un présentateur météo au milieu d'un ouragan violent.", penaltySips: 3),
  Challenge(text: "Propose un cours de yoga improvisé de 30 secondes au groupe.", penaltySips: 2),
  Challenge(text: "Comporte-toi comme si tu étais un robot en panne de batterie pendant 30s.", penaltySips: 2),
  Challenge(text: "Fais une démonstration de salsa tout seul au milieu de la pièce pendant 30s.", penaltySips: 3),
  Challenge(text: "Imite la voix du GPS qui donne des indications au groupe avec énervement.", penaltySips: 3),
  Challenge(text: "Fais un monologue dramatique de 1 minute sur la perte d'une chaussette.", penaltySips: 3),
  Challenge(text: "Parle en posant uniquement des questions jusqu'à ton prochain tour.", penaltySips: 3),
  Challenge(text: "Fais semblant d'être un guide touristique et fais visiter le salon au groupe.", penaltySips: 2),
  Challenge(text: "Imite un présentateur qui annonce une invasion d'extraterrestres au JT.", penaltySips: 3),
  Challenge(text: "Demande la permission de parler à la personne en face de toi pendant 2 tours.", penaltySips: 3),
  Challenge(text: "Fais semblant d'être pris dans une tempête de vent géante dans la pièce.", penaltySips: 2),
  Challenge(text: "Fais de l'air-guitar de toutes tes forces sur une chanson imaginaire pendant 20s.", penaltySips: 2),
  Challenge(text: "Comporte-toi comme si tu recevais un Oscar prestigieux au cinéma.", penaltySips: 3),
  Challenge(text: "Chante le refrain de ta chanson préférée en exagérant la voix au maximum.", penaltySips: 2),
  Challenge(text: "Fais une démonstration de beatbox de 20 secondes devant tout le monde.", penaltySips: 2),
  Challenge(text: "Imite le comportement d'un chaton très câlin qui réclame de l'attention.", penaltySips: 2),
  Challenge(text: "Fais semblant d'être un arbitre de catch très dramatique pendant 1 minute.", penaltySips: 3),
  Challenge(text: "Parle avec une voix aiguë de canard jusqu'à ton prochain tour.", penaltySips: 3),
  Challenge(text: "Fais un salut militaire parfait au joueur situé à ta droite.", penaltySips: 1),
  Challenge(text: "Imite un catcheur qui fait son entrée sur le ring avec une musique imaginaire.", penaltySips: 3),
  Challenge(text: "Fais semblant d'être un vendeur de téleshopping qui vend un stylo.", penaltySips: 2),
  Challenge(text: "Chante une chanson célèbre en remplaçant tous les mots par des 'Meow'.", penaltySips: 3),
  Challenge(text: "Comporte-toi comme un loup-garou qui se transforme sous la pleine lune.", penaltySips: 3),
  Challenge(text: "Fais la statue immobile pendant tout le tour du joueur suivant.", penaltySips: 2),
  Challenge(text: "Imite la voix d'un méchant de film de science-fiction impressionnant.", penaltySips: 2),
  Challenge(text: "Fais un signe de la paix avec tes doigts et prends une pose de star.", penaltySips: 1),
  Challenge(text: "Chante l'hymne national ou une chanson très connue avec un accent étranger.", penaltySips: 3),
  Challenge(text: "Fais semblant d'être une marionnette dont un autre joueur contrôle les fils.", penaltySips: 3),
  Challenge(text: "Imite la démarche d'un zombie de film d'horreur sur 5 mètres.", penaltySips: 3),
  Challenge(text: "Exécute le gage ultime : laisse le groupe te donner le dernier défi de la partie !", penaltySips: 5),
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