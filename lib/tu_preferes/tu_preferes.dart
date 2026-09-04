import 'dart:math';
import 'package:flutter/material.dart';

// ==========================================
// 1. MODÈLE DE DILEMME ET BANQUE DE DONNÉES
// ==========================================
class Dilemma {
  final String optionA;
  final String optionB;
  final int sips;

  Dilemma({required this.optionA, required this.optionB, required this.sips});
}

final List<Dilemma> dilemmas = [
  // --- Secrets, Vérités & Psychologie ---
  Dilemma(optionA: "Découvrir un secret choquant sur ton meilleur ami", optionB: "Que ton meilleur ami découvre ton plus grand secret", sips: 4),
  Dilemma(optionA: "Savoir ce que tous tes amis pensent vraiment de toi", optionB: "Savoir ce que tous tes collègues/camarades pensent de toi", sips: 3),
  Dilemma(optionA: "Devoir avouer ton pire mensonge à toute ta famille", optionB: "Devoir publier ton historique bancaire complet sur Facebook", sips: 4),
  Dilemma(optionA: "Être trahi par ton meilleur ami", optionB: "Trahir ton meilleur ami sans qu'il ne sache que c'est toi", sips: 5),
  Dilemma(optionA: "Pouvoir poser une question et obtenir la vérité absolue", optionB: "Pouvoir effacer un mensonge que tu as dit par le passé", sips: 3),
  Dilemma(optionA: "Ne plus jamais pouvoir cacher tes émotions sur ton visage", optionB: "Avoir un visage totalement inexpressif quoi qu'il arrive", sips: 2),
  Dilemma(optionA: "Découvrir que tu as un demi-frère caché", optionB: "Découvrir que tes parents ne sont pas tes parents biologiques", sips: 4),
  Dilemma(optionA: "Savoir exactement quand tu vas mourir", optionB: "Savoir exactement comment tu vas mourir", sips: 4),
  Dilemma(optionA: "Avoir un ami fidèle mais très ennuyeux", optionB: "Avoir un ami hilarant mais auquel tu ne peux pas faire confiance", sips: 3),
  Dilemma(optionA: "Devoir donner 50% de tes revenus à une cause noble", optionB: "Ne jamais pouvoir donner un seul centime à qui que ce soit", sips: 3),
  Dilemma(optionA: "Être forcé de dire 'Oui' à toutes les questions pendant 24h", optionB: "Être forcé de dire 'Non' à tout pendant 24h", sips: 3),
  Dilemma(optionA: "Lire les journaux intimes de tous tes ex", optionB: "Que tous tes ex lisent tes conversations privées actuelles", sips: 4),
  Dilemma(optionA: "Savoir qui a parlé dans ton dos la semaine dernière", optionB: "Savoir qui est secrètement amoureux de toi en ce moment", sips: 3),
  Dilemma(optionA: "Vivre dans le regret de n'avoir pas osé faire quelque chose", optionB: "Vivre dans le regret d'avoir fait une grave erreur", sips: 3),
  Dilemma(optionA: "Avoir l'esprit d'un adulte dans le corps d'un enfant de 8 ans", optionB: "Avoir l'esprit d'un enfant de 8 ans dans le corps d'un adulte", sips: 4),
  Dilemma(optionA: "Être incapable d'éprouver de la colère", optionB: "Être incapable d'éprouver de la peur", sips: 2),
  Dilemma(optionA: "Devoir toujours donner ton avis même quand personne ne demande", optionB: "Ne plus jamais pouvoir exprimer ton opinion en public", sips: 3),
  Dilemma(optionA: "Que tout le monde pense que tu es riche alors que tu es pauvre", optionB: "Être immensément riche mais que tout le monde te croit clochard", sips: 2),
  Dilemma(optionA: "Pardonner à quelqu'un qui ne s'est jamais excusé", optionB: "S'excuser auprès de quelqu'un alors que tu n'as rien fait de mal", sips: 3),
  Dilemma(optionA: "Ne plus pouvoir mentir qu'à tes parents", optionB: "Ne plus pouvoir mentir qu'à ton partenaire amoureux", sips: 4),
  Dilemma(optionA: "Voir le fantôme d'un inconnu chaque soir chez toi", optionB: "Entendre des voix qui chuchotent ton prénom dans le noir", sips: 4),
  Dilemma(optionA: "Perdre ta capacité à ressentir de l'empathie", optionB: "Ressentir toutes les peines des gens qui t'entourent", sips: 4),
  Dilemma(optionA: "Savoir ce que réserve ton avenir professionnel", optionB: "Savoir ce que réserve ton avenir amoureux", sips: 2),
  Dilemma(optionA: "Devoir avouer toutes tes pensées sombres à un psychologue", optionB: "Devoir raconter ton rêve le plus bizarre à la télé", sips: 3),
  Dilemma(optionA: "Être aimé par tout le monde sauf par ta famille", optionB: "Être aimé uniquement par ta famille et détesté du monde entier", sips: 4),

  // --- Cinéma, Jeux Vidéo & Pop Culture ---
  Dilemma(optionA: "Être propulsé dans le monde de GTA avec 5 étoiles de recherche", optionB: "Être propulsé dans le monde de Dark Souls sans armes", sips: 4),
  Dilemma(optionA: "Passer une journée dans le corps de Spider-Man", optionB: "Passer une journée dans le corps de Iron Man", sips: 2),
  Dilemma(optionA: "Devoir regarder le même film 100 fois d'affilée", optionB: "Ne plus jamais pouvoir regarder de film de ta vie", sips: 3),
  Dilemma(optionA: "Remplacer le héros dans la série Squid Game", optionB: "Remplacer un hommage dans Hunger Games", sips: 5),
  Dilemma(optionA: "Vivre dans une maison hantée comme dans Conjuring", optionB: "Être traqué par un tueur comme dans Scream", sips: 4),
  Dilemma(optionA: "Avoir le pouvoir de la Force (Star Wars)", optionB: "Avoir la baguette magique d'un sorcier (Harry Potter)", sips: 2),
  Dilemma(optionA: "Manger un repas préparé par le chef Ratatouille", optionB: "Manger un festin servi au banquet de Poudlard", sips: 2),
  Dilemma(optionA: "Être coincé dans le jeu Jumanji", optionB: "Être coincé dans le jeu Minecraft en mode survie", sips: 3),
  Dilemma(optionA: "Devoir porter l'Anneau Unique jusqu'au Mordor", optionB: "Devoir affronter Thanos à mains nues", sips: 4),
  Dilemma(optionA: "Avoir Jarvis comme assistant personnel vocal", optionB: "Avoir un Pokémon compagnon dans la vraie vie", sips: 2),
  Dilemma(optionA: "Ne plus pouvoir écouter que des musiques des années 80", optionB: "Ne plus pouvoir écouter que des musiques des années 2000", sips: 2),
  Dilemma(optionA: "Posséder la DeLorean de Retour vers le Futur", optionB: "Posséder le Batmobile de Batman", sips: 2),
  Dilemma(optionA: "Devoir parler avec la voix de Mickey Mouse pendant 24h", optionB: "Devoir parler avec la voix de Donald Duck pendant 24h", sips: 3),
  Dilemma(optionA: "Participer à une course Mario Kart dans la vraie vie", optionB: "Participer à un tournoi de Beyblade dans la vraie vie", sips: 2),
  Dilemma(optionA: "Être pote avec Homer Simpson", optionB: "Être pote avec Rick Sanchez (Rick & Morty)", sips: 3),
  Dilemma(optionA: "Connaître tous les spoilers des films avant de les voir", optionB: "Oublier complètement le scénario des films 1 heure après les avoir vus", sips: 3),
  Dilemma(optionA: "Être attaqué par un T-Rex de Jurassic Park", optionB: "Être attaqué par King Kong", sips: 4),
  Dilemma(optionA: "Vivre dans le monde de Bob l'Éponge sous l'eau", optionB: "Vivre dans le monde des Simpson", sips: 2),
  Dilemma(optionA: "Invoquer un Génie qui fait 3 erreurs sur 3 voeux", optionB: "Invoquer un Démon qui réalise 1 vœu mais te vole ta voix", sips: 4),
  Dilemma(optionA: "Avoir la tenue de scène de Lady Gaga tous les jours", optionB: "Avoir la tenue de scène d'Elvis Presley tous les jours", sips: 3),
  Dilemma(optionA: "Être un figurant qui meurt dans les 5 premières minutes d'un film", optionB: "Être le méchant qui se fait battre à la toute fin", sips: 2),
  Dilemma(optionA: "Avoir une musique de suspense qui se déclenche dès qu'il y a un danger", optionB: "Avoir des rires enregistrés de sitcom dès que tu dis un truc absurde", sips: 2),
  Dilemma(optionA: "Vivre dans l'univers de Matrix", optionB: "Vivre dans l'univers d'Inception", sips: 3),
  Dilemma(optionA: "Être transformé en Lego pendant une semaine", optionB: "Être un personnage en 2D comme dans un dessin animé pendant un mois", sips: 3),
  Dilemma(optionA: "Posséder la cape d'invisibilité de Harry Potter", optionB: "Posséder la carte du Maraudeur", sips: 2),

  // --- Absurdes & Corps Humain ---
  Dilemma(optionA: "Avoir un nez de clown rouge permanently fixé", optionB: "Avoir des oreilles d'éléphant géantes", sips: 3),
  Dilemma(optionA: "Avoir des yeux de chat qui brillent dans le noir", optionB: "Avoir une langue de serpent fourchue", sips: 2),
  Dilemma(optionA: "Baver légèrement dès que tu vois de la nourriture", optionB: "Avoir les yeux qui larmoient dès que tu parles à quelqu'un", sips: 3),
  Dilemma(optionA: "Péter de la fumée colorée", optionB: "Roter avec un bruit d'instrument de musique", sips: 2),
  Dilemma(optionA: "Avoir des pieds qui chaussent du 52", optionB: "Avoir des mains géantes deux fois trop grandes", sips: 3),
  Dilemma(optionA: "Avoir des cheveux qui changent de couleur selon la météo", optionB: "Avoir une peau qui brille au soleil comme dans Twilight", sips: 2),
  Dilemma(optionA: "Devoir toujours cligner des yeux avec un décalage de 2 secondes", optionB: "Devoir toujours hocher la tête quand tu écoutes quelqu'un", sips: 2),
  Dilemma(optionA: "Avoir des bras flexibles comme du caoutchouc", optionB: "Avoir des jambes ressorts pour sauter ultra haut", sips: 2),
  Dilemma(optionA: "Sentir constamment l'odeur du popcorn", optionB: "Sentir constamment l'odeur de la peinture fraîche", sips: 2),
  Dilemma(optionA: "Avoir des dents parfaites mais violettes", optionB: "Avoir un œil bleu et un œil rouge vif", sips: 2),
  Dilemma(optionA: "Avoir des poils de nez de 10 cm de long", optionB: "Avoir des monobourrelets sous les yeux", sips: 3),
  Dilemma(optionA: "Avoir un bouton géant sur le front qui ne part jamais", optionB: "Avoir une tache de naissance en forme de banane sur la joue", sips: 3),
  Dilemma(optionA: "Parler en faisant des bulles de salive", optionB: "Devoir éternuer 3 fois de suite obligatoirement à chaque éternuement", sips: 3),
  Dilemma(optionA: "Avoir un corps super musclé sans jamais faire de sport", optionB: "Ne jamais tomber malade de toute ta vie mais rester très faible", sips: 2),
  Dilemma(optionA: "Transpirer du jus de tomate", optionB: "Pleurer avec du Coca-Cola", sips: 3),
  Dilemma(optionA: "Avoir une petite licorne miniature tatouée sur le front", optionB: "Avoir le mot 'PERDANT' tatoué en gros sur le torse", sips: 4),
  Dilemma(optionA: "Avoir les ongles des mains peints en noir à vie sans pouvoir l'enlever", optionB: "Devoir porter du vernis jaune poussin sur les pieds", sips: 2),
  Dilemma(optionA: "Avoir les jambes totalement imberbes à vie", optionB: "Avoir une barbe de 20cm magique qui repousse en 1h dès que tu la rases", sips: 2),
  Dilemma(optionA: "Devoir toujours marcher sur les talons", optionB: "Devoir toujours marcher sur la pointe des pieds", sips: 3),
  Dilemma(optionA: "Avoir la voix de Donald Trump quand tu es énervé", optionB: "Avoir la voix de Gollum quand tu es content", sips: 3),
  Dilemma(optionA: "Avoir un rire effrayant de sorcière", optionB: "Avoir un rire aigrelet qui ressemble à un couinement de cochon", sips: 2),
  Dilemma(optionA: "N'avoir que 4 doigts à chaque main", optionB: "Avoir 6 orteils à chaque pied", sips: 2),
  Dilemma(optionA: "Perdre tes empreintes digitales", optionB: "Perdre la sensation du chaud et du froid sur tes mains", sips: 3),
  Dilemma(optionA: "Avoir une peau qui devient bleue quand tu as froid", optionB: "Avoir une peau qui devient verte quand tu as chaud", sips: 2),
  Dilemma(optionA: "Ne pouvoir cligner des yeux qu'un œil à la fois", optionB: "Garder une paupière à demi-fermée en permanence", sips: 3),

  // --- Travail, École & Quotidien ---
  Dilemma(optionA: "Travailler pour un patron tyran mais très bien payé", optionB: "Travailler pour un patron adorable mais au SMIC", sips: 2),
  Dilemma(optionA: "Devoir faire 2 heures de trajet domicile-travail tous les jours", optionB: "Devoir dormir sur ton lieu de travail la semaine", sips: 3),
  Dilemma(optionA: "Travailler uniquement la nuit toute ta vie", optionB: "Travailler tous les samedis et dimanches sans exception", sips: 3),
  Dilemma(optionA: "Faire des présentations orales devant 500 personnes chaque semaine", optionB: "Rédiger des rapports de 100 pages tous les jours", sips: 3),
  Dilemma(optionA: "Travailler dans un bureau sans lumière naturelle", optionB: "Travailler dehors sous la pluie et la neige", sips: 3),
  Dilemma(optionA: "Avoir un collègue qui raconte toute sa vie sans s'arrêter", optionB: "Avoir un collègue qui ne te répond jamais quand tu lui parles", sips: 2),
  Dilemma(optionA: "Manger ton repas du midi en 5 minutes chrono tous les jours", optionB: "N'avoir le droit de manger ton repas qu'à 16 heures", sips: 3),
  Dilemma(optionA: "Avoir un bureau juste à côté des toilettes", optionB: "Avoir un bureau juste devant la porte du patron qui te surveille", sips: 3),
  Dilemma(optionA: "Oublier complètement ton discours lors d'une réunion importante", optionB: "Envoyer un mail perso confidentiel à toute la boite", sips: 4),
  Dilemma(optionA: "Devoir toujours porter un costume/tailleur ultra rigide", optionB: "Devoir porter un uniforme d'agent de sécurité fluo", sips: 2),
  Dilemma(optionA: "Travailler dans un élevage de cochons très odorant", optionB: "Travailler dans une usine extrêmement bruyante", sips: 3),
  Dilemma(optionA: "N'avoir que 15 jours de vacances par an", optionB: "Avoir 3 mois de vacances mais être totalement interdit de voyager", sips: 3),
  Dilemma(optionA: "Devoir répondre aux mails du boulot même le week-end", optionB: "N'avoir aucun accès à Internet pendant tes heures de travail", sips: 3),
  Dilemma(optionA: "Être testeur de nourriture pour animaux de compagnie", optionB: "Être nettoyeur de vitres sur les gratte-ciels géants", sips: 4),
  Dilemma(optionA: "Rater une promotion importante à cause d'une petite erreur", optionB: "Obtenir la promotion mais que tous tes collègues te détestent", sips: 3),
  Dilemma(optionA: "Devoir refaire toutes tes études scolaires depuis le CP", optionB: "Perdre tous tes diplômes et certificats actuels", sips: 4),
  Dilemma(optionA: "Devoir lever la main et demander l'autorisation pour aller aux toilettes au travail", optionB: "Devoir pointer avec ton empreinte digitale toutes les 30 minutes", sips: 3),
  Dilemma(optionA: "Avoir un ordinateur professionnel ultra lent qui bug sans arrêt", optionB: "Avoir une chaise de bureau hyper inconfortable qui te donne mal au dos", sips: 2),
  Dilemma(optionA: "Travailler seul sans aucune équipe", optionB: "Travailler dans un open-space bruyant de 50 personnes", sips: 2),
  Dilemma(optionA: "Faire le même travail mécanique tous les jours pendant 40 ans", optionB: "Changer d'entreprise et de métier tous les ans", sips: 3),
  Dilemma(optionA: "Arriver en retard à un examen final décisif", optionB: "Rendre une copie blanche à un examen préparé depuis des mois", sips: 4),
  Dilemma(optionA: "Travailler pour une entreprise que tu détestes éthiquement mais gagner 10k€/mois", optionB: "Travailler pour une association géniale mais être bénévole", sips: 3),
  Dilemma(optionA: "Se faire licencier par SMS", optionB: "Se faire licencier en public devant toute l'équipe lors d'une réunion", sips: 4),
  Dilemma(optionA: "Avoir un temps de pause déjeuner de seulement 10 minutes", optionB: "Commencer ton travail tous les jours à 5 heures du matin", sips: 3),
  Dilemma(optionA: "Travailler avec ton ex-partenaire dans le même bureau", optionB: "Travailler avec un membre de ta famille qui est ton chef", sips: 3),

  // --- Voyages, Lieux & Conditions Extrêmes ---
  Dilemma(optionA: "Passer 1 mois dans une station scientifique en Antarctique", optionB: "Passer 1 mois dans un bunker souterrain sans lumière du jour", sips: 3),
  Dilemma(optionA: "Faire un road-trip en voiture sans climatisation ni chauffage", optionB: "Voyager uniquement en train couchette très rustique", sips: 2),
  Dilemma(optionA: "Dormir dans une tente au milieu de la jungle", optionB: "Dormir à la belle étoile dans un désert glacial", sips: 3),
  Dilemma(optionA: "Visiter un pays dont tu ne parles absolument pas la langue et sans traducteur", optionB: "Rester dans ta ville pour toujours sans jamais pouvoir voyager", sips: 3),
  Dilemma(optionA: "Voyager toujours tout seul", optionB: "Voyager toujours en groupe de 20 personnes imposées", sips: 2),
  Dilemma(optionA: "Être coincé dans un aéroport pendant 48 heures sans hôtel", optionB: "Prendre un vol de 24 heures assis à côté d'un bébé qui pleure", sips: 3),
  Dilemma(optionA: "Perdre tous tes bagages le premier jour des vacances", optionB: "Avoir de la pluie battante pendant l'intégralité de tes vacances", sips: 3),
  Dilemma(optionA: "Vivre dans une cabane perchée dans les arbres", optionB: "Vivre dans une péniche sur un canal", sips: 2),
  Dilemma(optionA: "Nager au milieu de méduses non mortelles mais qui piquent", optionB: "Marcher pieds nus sur un sol rempli de petits crabes", sips: 4),
  Dilemma(optionA: "Montez au sommet de l'Everest", optionB: "Descendre au plus profond de la Fosse des Mariannes", sips: 4),
  Dilemma(optionA: "Devoir voyager uniquement à vélo pour le reste de ta vie", optionB: "Devoir voyager uniquement à cheval", sips: 3),
  Dilemma(optionA: "Être bloqué dans un téléphérique en panne pendant 12 heures", optionB: "Être coincé dans une grande roue au sommet pendant 12 heures", sips: 3),
  Dilemma(optionA: "Rester 1 semaine sans douche dans un endroit très chaud", optionB: "Rester 1 semaine sans vêtements chauds dans un endroit glacial", sips: 4),
  Dilemma(optionA: "Vivre dans un phare isolé sur un rocher en pleine mer", optionB: "Vivre dans un monastère au sommet d'une montagne escarpée", sips: 2),
  Dilemma(optionA: "Tester le manège le plus haut et effrayant du monde", optionB: "Faire un saut en parachute sans sauter en tandem", sips: 4),
  Dilemma(optionA: "Manger des spécialités locales très bizarres à chaque voyage", optionB: "Ne pouvoir manger que du riz nature à l'étranger", sips: 2),
  Dilemma(optionA: "Avoir un siège d'avion au milieu entre deux personnes imposantes", optionB: "Être assis près des toilettes de l'avion pendant tout le vol", sips: 3),
  Dilemma(optionA: "Faire du camping sous une tempête de vent effrayante", optionB: "Dormir dans un hôtel miteux plein de punaises de lit", sips: 4),
  Dilemma(optionA: "Traverser un pont suspendu très instable au-dessus du vide", optionB: "Entrer dans une grotte très étroite et sombre", sips: 4),
  Dilemma(optionA: "Partir en vacances sans aucune réservation (à l'impro totale)", optionB: "Avoir un planning de vacances chronométré minute par minute", sips: 2),
  Dilemma(optionA: "Vivre dans une micro-maison de 10m²", optionB: "Vivre dans un château immense mais hanté et impossible à chauffer", sips: 3),
  Dilemma(optionA: "Ne plus jamais voir la mer de ta vie", optionB: "Ne plus jamais voir la montagne de ta vie", sips: 2),
  Dilemma(optionA: "Te baigner dans un lac à 5°C", optionB: "Prendre un sauna à 90°C pendant 45 minutes", sips: 3),
  Dilemma(optionA: "Visiter un volcan en éruption active", optionB: "Observer une tornade géante de très près", sips: 4),
  Dilemma(optionA: "Faire une randonnée de 50km sous un soleil plombant", optionB: "Skier pendant 8 heures sous un blizzard intense", sips: 3),

  // --- Dilemmes Absurdes Ultimes ---
  Dilemma(optionA: "Avoir une mèche de cheveux qui reste toujours dressée vers le haut", optionB: "Avoir un sourcil rasé pour le reste de ton existence", sips: 3),
  Dilemma(optionA: "Avoir un bouton rouge sur le nez qui s'allume quand tu mens", optionB: "Avoir les oreilles qui deviennent rouges vif quand tu es stressé", sips: 2),
  Dilemma(optionA: "Devoir toujours faire des claquettes en marchant", optionB: "Devoir faire un bruit de pistolet laser à chaque fois que tu pointes quelque chose", sips: 2),
  Dilemma(optionA: "Manger ton assiette en la léchant sans aucun couvert", optionB: "Boire tous tes liquides à la paille géante de 2 mètres", sips: 3),
  Dilemma(optionA: "Avoir les cheveux de couleur vert fluo pour toujours", optionB: "Avoir les dents bleues pour toujours", sips: 3),
  Dilemma(optionA: "Devoir dire 'Abracadabra' avant de répondre au téléphone", optionB: "Devoir dire 'Terminé' à la fin de chaque phrase prononcée", sips: 2),
  Dilemma(optionA: "Avoir une voix qui résonne comme dans une cathédrale", optionB: "Avoir une voix qui fait un écho instantané quand tu parles", sips: 2),
  Dilemma(optionA: "Ne pouvoir porter que des chaussettes dépareillées et trouées", optionB: "Ne pouvoir porter que des t-shirts à l'envers", sips: 2),
  Dilemma(optionA: "Devoir sauter sur place à chaque fois que tu entends ton prénom", optionB: "Devoir faire une révérence à chaque fois que quelqu'un te dit bonjour", sips: 3),
  Dilemma(optionA: "Avoir un chat domestique qui parle mais qui t'insulte toute la journée", optionB: "Avoir un chien très gentil mais qui ne s'arrête jamais de faire du bruit", sips: 2),
  Dilemma(optionA: "Manger une glace à la vanille garnie de moutarde", optionB: "Manger un steak frites saupoudré de sucre glace", sips: 4),
  Dilemma(optionA: "Devoir toujours marcher comme un crabe quand tu es pressé", optionB: "Devoir ramper sur les genoux quand tu es chez toi", sips: 3),
  Dilemma(optionA: "Avoir un nez qui klaxonne quand tu appuies dessus",optionB: "Avoir un ventre qui fait un bruit de tambour quand tu as faim", sips: 2),
  Dilemma(optionA: "Porter une cape de super-héros rouge absolument tous les jours", optionB: "Porter un chapeau de pirate géant en permanence", sips: 2),
  Dilemma(optionA: "Devoir applaudir très fort à la fin de chaque film au cinéma", optionB: "Devoir crier 'Bravo !' à chaque fois qu'un avion atterrit", sips: 3),
  Dilemma(optionA: "Avoir une ombre qui ne fait pas les mêmes gestes que toi", optionB: "Avoir un reflet dans le miroir qui te fait des clins d'œil", sips: 4),
  Dilemma(optionA: "Devoir éternuer chaque fois que tu vois un gâteau", optionB: "Devoir bailler chaque fois que quelqu'un prononce le mot 'Travail'", sips: 2),
  Dilemma(optionA: "Manger une pizza dont la pâte est en carton comestible", optionB: "Boire un soda qui a le goût de l'eau de mer", sips: 3),
  Dilemma(optionA: "Avoir le pouvoir de faire pousser les ongles des autres", optionB: "Avoir le pouvoir de faire changer la couleur des yeux des gens pendant 5 sec", sips: 2),
  Dilemma(optionA: "Devoir chanter une note aiguë chaque fois que tu ouvres une porte", optionB: "Devoir fermer les yeux 5 secondes chaque fois que tu t'assieds", sips: 2),
  Dilemma(optionA: "Ne pouvoir manger que des aliments qui croustillent très fort", optionB: "Ne pouvoir boire que des boissons visqueuses", sips: 3),
  Dilemma(optionA: "Avoir des pantoufles géantes en forme de lapins scellées à tes pieds", optionB: "Avoir des gants de boxe attachés à tes mains pendant 1 semaine", sips: 3),
  Dilemma(optionA: "Devoir toujours parler comme un pirate de film ('Moussaillon !')", optionB: "Devoir toujours parler comme un chevalier du Moyen Âge ('Messire !')", sips: 2),
  Dilemma(optionA: "Raconter une blague carambar à chaque personne que tu croises", optionB: "Demander l'heure à des inconnus toutes les 30 minutes", sips: 3),
  Dilemma(optionA: "Finir cette partie en buvant 3 gorgées immédiatement", optionB: "Finir cette partie en donnant 2 gorgées au joueur de ton choix", sips: 3),
  // --- Absurdes & Physique ---
  Dilemma(optionA: "Avoir des dents en mousse", optionB: "Avoir des cheveux en spaghettis", sips: 2),
  Dilemma(optionA: "Savoir voler mais à seulement 10cm du sol", optionB: "Être invisible mais uniquement les yeux fermés", sips: 3),
  Dilemma(optionA: "Toujours devoir crier au lieu de parler", optionB: "Toujours devoir chuchoter au lieu de parler", sips: 2),
  Dilemma(optionA: "Avoir le nez qui coule sans arrêt", optionB: "Avoir un caillou coincé dans ta chaussure toute ta vie", sips: 3),
  Dilemma(optionA: "Mesurer 1m20 toute ta vie", optionB: "Mesurer 2m30 toute ta vie", sips: 2),
  Dilemma(optionA: "Avoir des mains à la place des pieds", optionB: "Avoir des pieds à la place des mains", sips: 3),
  Dilemma(optionA: "Éternuer toutes les 5 minutes", optionB: "Avoir un hoquet incontrôlable 1 heure par jour", sips: 2),
  Dilemma(optionA: "Sentir la vanille en permanence", optionB: "Ne plus avoir aucune odeur corporelle", sips: 2),
  Dilemma(optionA: "Changer de couleur de peau selon ton humeur", optionB: "Avoir une voix de robot", sips: 3),
  Dilemma(optionA: "Avoir un troisième œil derrière la tête", optionB: "Avoir deux bouches", sips: 3),
  Dilemma(optionA: "Perdre tous tes cheveux", optionB: "Avoir des poils qui poussent ultra vite partout", sips: 2),
  Dilemma(optionA: "Devoir marcher en arrière pour toujours", optionB: "Devoir sauter à cloche-pied pour te déplacer", sips: 4),
  Dilemma(optionA: "Avoir des oreilles de lapin géantes", optionB: "Avoir une queue de cochon", sips: 2),
  Dilemma(optionA: "Perdre le sens du goût", optionB: "Perdre l'odorat", sips: 3),
  Dilemma(optionA: "Transpirer du sirop de fraise", optionB: "Pleurer du jus de citron", sips: 3),
  Dilemma(optionA: "Ne pouvoir dormir que 2 heures par nuit", optionB: "Devoir dormir 14 heures par jour", sips: 3),
  Dilemma(optionA: "Avoir une voix d'enfant de 5 ans", optionB: "Avoir la voix de Dark Vador", sips: 2),
  Dilemma(optionA: "Avoir des ongles qui poussent de 10cm par jour", optionB: "Avoir des dents de la taille de frites", sips: 3),
  Dilemma(optionA: "Devoir porter des moufles toute ta vie", optionB: "Devoir porter des bottes de neige en été", sips: 2),
  Dilemma(optionA: "Avoir un rire de méchant de dessin animé", optionB: "Pleurer en faisant un bruit de klaxon", sips: 3),
  Dilemma(optionA: "Roter du confetti", optionB: "Péter des bulles de savon", sips: 2),
  Dilemma(optionA: "Avoir des bras de 2 mètres de long", optionB: "Avoir des jambes de 30 cm", sips: 4),
  Dilemma(optionA: "Être allergique à l'eau", optionB: "Être allergique au soleil", sips: 4),
  Dilemma(optionA: "Sourire en permanence même quand tu es triste", optionB: "Avoir toujours l'air énervé", sips: 2),
  Dilemma(optionA: "Ne pouvoir porter que des vêtements jaunes fluorescents", optionB: "Devoir être habillé en costume d'époque 18ème", sips: 3),

  // --- Technologie & Mode de vie ---
  Dilemma(optionA: "Ne plus jamais pouvoir utiliser de smartphone", optionB: "Ne plus jamais pouvoir manger de fast-food", sips: 4),
  Dilemma(optionA: "N'avoir accès qu'à Internet avec un débit des années 90", optionB: "Ne plus jamais pouvoir regarder de films ou séries", sips: 3),
  Dilemma(optionA: "Supprimer tous tes comptes de réseaux sociaux", optionB: "Lasser n'importe qui lire tes SMS", sips: 4),
  Dilemma(optionA: "Ne boire que de l'eau tiède toute ta vie", optionB: "Devoir manger un piment fort une fois par semaine", sips: 3),
  Dilemma(optionA: "Pouvoir voyager gratuitement n'importe où", optionB: "Ne plus jamais devoir payer de logement", sips: 2),
  Dilemma(optionA: "Toujours arriver 1 heure en avance", optionB: "Toujours arriver 15 minutes en retard", sips: 2),
  Dilemma(optionA: "Ne plus pouvoir écouter de musique", optionB: "Ne plus pouvoir lire ou regarder de fictions", sips: 3),
  Dilemma(optionA: "Vivre dans un monde sans voitures", optionB: "Vivre dans un monde sans avions", sips: 2),
  Dilemma(optionA: "Utiliser une brosse à dents usagée par un inconnu", optionB: "Utiliser la serviette de bain d'un inconnu", sips: 4),
  Dilemma(optionA: "Perdre la mémoire tous les ans", optionB: "Se souvenir absolument de TOUT sans pouvoir oublier", sips: 4),
  Dilemma(optionA: "N'utiliser que du papier toilette jetable à 1 pli", optionB: "Prendre des douches glacées toute ta vie", sips: 3),
  Dilemma(optionA: "Vivre sans chauffage en hiver", optionB: "Vivre sans climatisation ni ventilateur en été", sips: 2),
  Dilemma(optionA: "Ne pouvoir manger que de la nourriture crue", optionB: "Ne pouvoir manger que de la nourriture bouillie", sips: 3),
  Dilemma(optionA: "Avoir une batterie de téléphone toujours bloquée à 10%", optionB: "Avoir un écran de téléphone fissuré à vie", sips: 2),
  Dilemma(optionA: "Devoir toujours dire la vérité", optionB: "Devoir toujours mentir sans te faire prendre", sips: 3),
  Dilemma(optionA: "Vivre dans une grande ville très bruyante", optionB: "Vivre seul au milieu de la campagne sans voisin à 50km", sips: 2),
  Dilemma(optionA: "Rendre ton historique de recherche Google public", optionB: "Envoyer ton dernier selfie non filtré à tous tes contacts", sips: 4),
  Dilemma(optionA: "Ne pouvoir regarder que des dessins animés", optionB: "Ne pouvoir regarder que des documentaires", sips: 2),
  Dilemma(optionA: "Manger uniquement de la pizza pendant un an", optionB: "Manger uniquement des sushis pendant un an", sips: 2),
  Dilemma(optionA: "Perdre ton téléphone à l'étranger", optionB: "Perdre ton passeport à l'étranger", sips: 3),
  Dilemma(optionA: "N'avoir que 10 minutes de temps d'écran par jour", optionB: "Devoir porter un casque audio avec du hard rock 2h par jour", sips: 3),
  Dilemma(optionA: "Vivre dans une maison en verre visible par tous", optionB: "Vivre dans une maison sans aucune fenêtre", sips: 3),
  Dilemma(optionA: "Devoir payer toutes tes courses en pièces de 1 centime", optionB: "Devoir négocier le prix de TOUT ce que tu achètes", sips: 2),
  Dilemma(optionA: "Ne boire que du café froid", optionB: "Ne boire que de la bière sans bulles et chaude", sips: 3),
  Dilemma(optionA: "N'avoir que 3 morceaux de musique à écouter toute ta vie", optionB: "Écouter la même radio en boucle", sips: 3),

  // --- Super-pouvoirs & Pouvoirs Bizarres ---
  Dilemma(optionA: "Savoir lire dans les pensées mais sans pouvoir désactiver", optionB: "Connaître la date exacte de ta mort", sips: 4),
  Dilemma(optionA: "Tout savoir sur le passé", optionB: "Tout savoir sur le futur", sips: 4),
  Dilemma(optionA: "Avoir la téléportation mais atterrir toujours dans l'eau", optionB: "Voler mais à la vitesse d'une tortue", sips: 3),
  Dilemma(optionA: "Parler toutes les langues humaines parfaitement", optionB: "Parler et comprendre les animaux", sips: 2),
  Dilemma(optionA: "Pouvoir remonter le temps de 10 secondes", optionB: "Pouvoir stopper le temps pendant 10 secondes", sips: 3),
  Dilemma(optionA: "Être immortel", optionB: "Pouvoir ressusciter une personne de ton choix", sips: 4),
  Dilemma(optionA: "Mémoriser un livre juste en le touchant", optionB: "Mémoriser une langue en écoutant 1 heure de cours", sips: 2),
  Dilemma(optionA: "Pouvoir te transformer en n'importe quel animal", optionB: "Pouvoir te transformer en n'importe quel objet", sips: 2),
  Dilemma(optionA: "Avoir une force surhumaine mais être très lent", optionB: "Être ultra rapide mais n'avoir aucune force", sips: 2),
  Dilemma(optionA: "Pouvoir respirer sous l'eau", optionB: "Être totalement insensible au feu et à la chaleur", sips: 2),
  Dilemma(optionA: "Pouvoir contrôler la météo", optionB: "Pouvoir contrôler les rêves des gens", sips: 3),
  Dilemma(optionA: "Ne jamais ressentir la douleur physique", optionB: "Ne jamais ressentir la fatigue", sips: 3),
  Dilemma(optionA: "Avoir la possibilité de devenir géant (20m)", optionB: "Avoir la possibilité de rétrécir à la taille d'une fourmi", sips: 3),
  Dilemma(optionA: "Deviner à tous les coups si quelqu'un ment", optionB: "Convaincre n'importe qui de n'importe quoi une fois par jour", sips: 4),
  Dilemma(optionA: "Faire apparaître le plat de ton choix à volonté", optionB: "Faire apparaître un billet de 20€ une fois par jour", sips: 2),
  Dilemma(optionA: "Contrôler l'électricité", optionB: "Contrôler les plantes", sips: 2),
  Dilemma(optionA: "Pouvoir traverser les murs", optionB: "Pouvoir marcher sur l'eau", sips: 2),
  Dilemma(optionA: "Changer d'apparence à volonté", optionB: "Pouvoir dupliquer un objet de ton choix", sips: 3),
  Dilemma(optionA: "Avoir une vision X (voir à travers les choses)", optionB: "Avoir une ouïe surhumaine (entendre à des kilomètres)", sips: 3),
  Dilemma(optionA: "Savoir jouer de tous les instruments de musique", optionB: "Être le meilleur dans tous les sports", sips: 2),
  Dilemma(optionA: "Avoir le pouvoir de guérir n'importe quelle maladie", optionB: "Avoir le pouvoir d'effacer les pires souvenirs des gens", sips: 4),
  Dilemma(optionA: "Contrôler le feu", optionB: "Contrôler la glace", sips: 2),
  Dilemma(optionA: "Avoir un assistant robot intelligent parfait", optionB: "Avoir un animal fantastique fidèle (ex: dragon)", sips: 2),
  Dilemma(optionA: "Connaître tous les secrets du cosmos", optionB: "Connaître la réponse à n'importe quelle question posée", sips: 3),
  Dilemma(optionA: "Effacer un regret de ta vie", optionB: "Ajouter un événement de rêve dans ton futur", sips: 3),

  // --- Relations, Social & Soirée ---
  Dilemma(optionA: "Être bloqué sur une île déserte avec ton ex", optionB: "Être bloqué sur une île déserte tout seul", sips: 3),
  Dilemma(optionA: "Devoir chanter toutes tes phrases pendant 24h", optionB: "Devoir parler en rimes pendant 24h", sips: 3),
  Dilemma(optionA: "Perdre la parole pendant 1 an", optionB: "Devoir tout dire haut et fort pendant 1 mois", sips: 3),
  Dilemma(optionA: "Dire tout ce qui te passe par la tête à ta belle-famille", optionB: "Raconter ta vie amoureuse à ton patron", sips: 4),
  Dilemma(optionA: "Déclarer ta flamme au joueur à ta droite", optionB: "Raconter ton pire râteau à tout le monde", sips: 3),
  Dilemma(optionA: "Ne plus pouvoir parler qu'avec des emojis sur ton téléphone", optionB: "Devoir toujours faire des vocaux d'au moins 2 minutes", sips: 3),
  Dilemma(optionA: "Avoir un rire super embarrassant", optionB: "Ne jamais pouvoir rire aux éclats", sips: 2),
  Dilemma(optionA: "Avoir 100 amis superficiels", optionB: "N'avoir qu'un seul ami mais ultra fidèle", sips: 2),
  Dilemma(optionA: "Péter bruyamment au milieu d'un premier rendez-vous", optionB: "T'endormir et bavé sur l'épaule de ton crush", sips: 4),
  Dilemma(optionA: "Que tout le monde lise dans tes pensées pendant 1h", optionB: "Que tout le monde ait accès à ton historique vidéo", sips: 4),
  Dilemma(optionA: "Ne pouvoir parler qu'en chantant du métal", optionB: "Ne pouvoir parler qu'en imitant une voix de dessin animé", sips: 3),
  Dilemma(optionA: "Être oublié par tous tes amis", optionB: "Oublier le visage de tous tes amis", sips: 4),
  Dilemma(optionA: "Passer une semaine avec la personne que tu détestes le plus", optionB: "Passer un mois tout seul sans aucun contact humain", sips: 3),
  Dilemma(optionA: "Devoir danser la macarena chaque fois que tu entends de la musique", optionB: "Devoir faire un discours chaque fois que quelqu'un éternue", sips: 2),
  Dilemma(optionA: "Vivre dans une fête perpétuelle sans pouvoir te reposer", optionB: "Vivre dans une bibliothèque où personne ne parle jamais", sips: 3),
  Dilemma(optionA: "Brosser les dents de ton voisin de gauche", optionB: "Couper les ongles de pieds de ton voisin de droite", sips: 5),
  Dilemma(optionA: "Raconter ta pire honte d'enfance en direct sur les réseaux", optionB: "Envoyer 'Tu veux sortir avec moi ?' à ton 1er contact récent", sips: 4),
  Dilemma(optionA: "Être toujours habillé trop chic en toute occasion", optionB: "Être toujours habillé en pyjama en toute occasion", sips: 2),
  Dilemma(optionA: "Que ton ex devienne le meilleur ami de ton partenaire actuel", optionB: "Devoir habiter en colocation avec ton ex pendant 1 an", sips: 4),
  Dilemma(optionA: "Devoir faire la bise à absolument tout le monde dans la rue", optionB: "Devoir faire un calin de 10 secondes à tes collègues le matin", sips: 3),
  Dilemma(optionA: "Partir en vacances avec tes parents pour toujours", optionB: "Ne plus jamais pouvoir fêter ton anniversaire", sips: 3),
  Dilemma(optionA: "Être la personne la plus drôle mais la plus moche du monde", optionB: "Être la plus belle personne du monde mais sans aucun humour", sips: 2),
  Dilemma(optionA: "Être interrompu à chaque fois que tu parles", optionB: "Ne jamais être écouté quand tu donnes ton avis", sips: 3),
  Dilemma(optionA: "Devoir tutoyer ton patron et tes professeurs", optionB: "Devoir vouvoyer tes meilleurs amis et ta famille", sips: 2),
  Dilemma(optionA: "Toujours dire la première chose à laquelle tu penses", optionB: "Ne pouvoir parler que 100 mots par jour", sips: 3),

  // --- Argent, Carrière & Dilemmes Éthiques ---
  Dilemma(optionA: "Avoir 10 millions d'euros mais ne pouvoir les dépenser que pour les autres", optionB: "Avoir 100 000 euros uniquement pour toi", sips: 3),
  Dilemma(optionA: "Travailler 80h par semaine pour être milliardaire à 40 ans", optionB: "Travailler 20h par semaine en gagnant juste le SMIC toute ta vie", sips: 3),
  Dilemma(optionA: "Être extrêmement célèbre mais détesté de tous", optionB: "Être totalement inconnu mais aimé de tes proches", sips: 2),
  Dilemma(optionA: "Gagner le Loto aujourd'hui", optionB: "Trouver le travail de tes rêves garanti pour toujours", sips: 2),
  Dilemma(optionA: "Devoir travailler le week-end toute ta vie", optionB: "Devoir travailler tous les soirs jusqu'à minuit", sips: 3),
  Dilemma(optionA: "Être le patron d'une entreprise au bord de la faillite", optionB: "Être l'employé le moins bien payé d'une entreprise florissante", sips: 3),
  Dilemma(optionA: "Pouvoir acheter tout ce que tu veux sauf des vêtements", optionB: "Pouvoir avoir tous les vêtements du monde gratuitement mais vivre très simplement", sips: 2),
  Dilemma(optionA: "Avoir un salaire illimité mais devoir vivre dans un pays enneigé", optionB: "Gagner un salaire moyen mais vivre sur une plage tropicale", sips: 2),
  Dilemma(optionA: "Être un artiste génial mais méconnu de ton vivant", optionB: "Être un artiste médiocre mais extrêmement célèbre", sips: 3),
  Dilemma(optionA: "Avoir accès gratuitement à tous les restaurants 5 étoiles", optionB: "Pouvoir voyager en première classe d'avion gratuitement toute ta vie", sips: 2),
  Dilemma(optionA: "Perdre tout ton argent actuel", optionB: "Perdre tous tes souvenirs des 5 dernières années", sips: 4),
  Dilemma(optionA: "Travailler toute ta vie avec ton pire ennemi", optionB: "Changer de métier tous les 6 mois", sips: 3),
  Dilemma(optionA: "Avoir un smartphone gratuit à vie", optionB: "Avoir de la nourriture gratuite à vie", sips: 2),
  Dilemma(optionA: "Ne travailler que 1 jour par semaine mais gagner très peu", optionB: "Ne jamais avoir de vacances mais être très riche", sips: 3),
  Dilemma(optionA: "Être bloqué à l'âge de 18 ans pour toujours", optionB: "Être bloqué à l'âge de 30 ans pour toujours", sips: 2),
  Dilemma(optionA: "Pouvoir stopper les guerres dans le monde", optionB: "Pouvoir éradiquer la faim dans le monde", sips: 4),
  Dilemma(optionA: "Sauver la vie de 5 inconnus", optionB: "Sauver la vie de ton meilleur ami", sips: 5),
  Dilemma(optionA: "Pouvoir prédire les catastrophes naturelles", optionB: "Pouvoir guérir une maladie mortelle au choix", sips: 3),
  Dilemma(optionA: "Vivre dans une utopie futuriste mais très contrôlée", optionB: "Vivre à l'époque médiévale en tant que roi", sips: 3),
  Dilemma(optionA: "Sacrifier ton téléphone pour sauver un chien abandonné", optionB: "Garder ton téléphone et ignorer le chien", sips: 3),
  Dilemma(optionA: "Ne plus pouvoir voter aux élections", optionB: "Ne plus pouvoir manifester tes opinions", sips: 3),
  Dilemma(optionA: "Devoir vivre dans le passé (années 1800)", optionB: "Devoir vivre dans le futur (année 3000)", sips: 2),
  Dilemma(optionA: "Tout pardonner à tes ennemis", optionB: "Ne jamais oublier une seule offense", sips: 3),
  Dilemma(optionA: "Avoir la possibilité de vivre jusqu'à 150 ans", optionB: "Vivre jusqu'à 80 ans mais en parfaite forme de 20 ans", sips: 2),
  Dilemma(optionA: "Savoir que Dieu existe avec certitude", optionB: "Savoir qu'il y a des extraterrestres intelligents dans l'univers", sips: 3),

  // --- Nourriture & Goût ---
  Dilemma(optionA: "Ne pouvoir manger que des plats sucrés pour toujours", optionB: "Ne pouvoir manger que des plats salés pour toujours", sips: 2),
  Dilemma(optionA: "Devoir mettre du ketchup sur TOUT ce que tu manges", optionB: "Devoir mettre de la mayonnaise sur TOUT ce que tu manges", sips: 3),
  Dilemma(optionA: "Manger une cuillère de cannelle sèche", optionB: "Manger une gousse d'ail crue", sips: 4),
  Dilemma(optionA: "Ne boire que des boissons gazeuses toute ta vie", optionB: "Ne boire que de l'eau plate sans goût", sips: 2),
  Dilemma(optionA: "Ne plus jamais manger de fromage", optionB: "Ne plus jamais manger de chocolat", sips: 3),
  Dilemma(optionA: "Ne pouvoir manger de la nourriture que mixée (en soupe)", optionB: "Ne pouvoir manger que de la nourriture congelée", sips: 3),
  Dilemma(optionA: "Manger une pizza avec de l'ananas à chaque repas", optionB: "Manger une pizza avec des frites et de la mayo à chaque repas", sips: 2),
  Dilemma(optionA: "Boire du lait périmé depuis 2 jours", optionB: "Manger du pain moisi sur les bords", sips: 4),
  Dilemma(optionA: "Manger épicé à en pleurer à tous les repas", optionB: "Manger des plats totalement fades sans sel ni poivre", sips: 3),
  Dilemma(optionA: "Devoir manger avec des baguettes chinoises pour toujours", optionB: "Devoir manger uniquement avec une cuillère à soupe", sips: 2),
  Dilemma(optionA: "Ne plus jamais manger de viande/poisson", optionB: "Ne plus jamais manger de légumes", sips: 3),
  Dilemma(optionA: "Devoir saler ton café tous les matins", optionB: "Devoir sucrer ton plat de pâtes tous les soirs", sips: 3),
  Dilemma(optionA: "Boire un jus de cornichon pur", optionB: "Boire de l'huile d'olive pure", sips: 4),
  Dilemma(optionA: "Manger un insecte grillé", optionB: "Manger un morceau d'oignon cru très fort", sips: 3),
  Dilemma(optionA: "Ne plus jamais pouvoir manger chaud", optionB: "Ne plus jamais pouvoir boire froid", sips: 3),
  Dilemma(optionA: "Que toutes tes boissons aient un goût de menthe", optionB: "Que tous tes aliments aient un arrière-goût de citron", sips: 2),
  Dilemma(optionA: "Manger de la glace au goût de bacon", optionB: "Manger un burger au goût de fraise", sips: 3),
  Dilemma(optionA: "N'avoir le droit de manger qu'un seul repas par jour", optionB: "Devoir manger de petites portions toutes les heures", sips: 2),
  Dilemma(optionA: "Ne plus jamais manger de frites", optionB: "Ne plus jamais manger de pâtes", sips: 3),
  Dilemma(optionA: "Boire une bière tiède tous les soirs", optionB: "Boire un soda sans gaz tous les matins", sips: 2),
  Dilemma(optionA: "Cuisiner pendant 3 heures pour chaque repas", optionB: "Ne pouvoir manger que de la nourriture précongelée à réchauffer", sips: 2),
  Dilemma(optionA: "Devoir dire 'Miam miam' très fort après chaque bouchée", optionB: "Devoir mâcher chaque bouchée 50 fois exactement", sips: 3),
  Dilemma(optionA: "Ne plus jamais pouvoir boire d'alcool en soirée", optionB: "Ne plus jamais pouvoir danser ou écouter de musique en soirée", sips: 3),
  Dilemma(optionA: "Manger une cuillère de moutarde forte pure", optionB: "Manger une cuillère de Wasabi", sips: 4),
  Dilemma(optionA: "Ne manger que des aliments de couleur verte", optionB: "Ne manger que des aliments de couleur rouge", sips: 2),

  // --- Situations Gênantes & Humour ---
  Dilemma(optionA: "Avoir un morceau de salade coincé entre les dents lors d'un entretien", optionB: "Avoir une tache de sauce sur ton pantalon blanc tout le long d'un rdv", sips: 3),
  Dilemma(optionA: "T'endormir et ronfler très fort au cinéma", optionB: "Lâcher un gros prout au milieu d'un cours/d'une réunion", sips: 4),
  Dilemma(optionA: "Confondre une personne enceinte avec une personne juste en surpoids", optionB: "Oublier complètement le prénom de quelqu'un qui te connaît très bien", sips: 3),
  Dilemma(optionA: "Envoyer un message de dénigrement à la personne concernée par erreur", optionB: "Envoyer 'Je t'aime' à ton livreur Deliveroo", sips: 4),
  Dilemma(optionA: "Saluer quelqu'un dans la rue qui ne te parlait pas du tout", optionB: "Taper dans la main de quelqu'un qui faisait un 'check' à une autre personne", sips: 2),
  Dilemma(optionA: "Appeler ton professeur ou patron 'Maman' ou 'Papa'", optionB: "Trébucher et tomber royalement sur les escaliers devant 50 personnes", sips: 3),
  Dilemma(optionA: "Avoir la braguette ouverte toute la journée sans le savoir", optionB: "Avoir du papier toilette collé sous la chaussure toute la journée", sips: 2),
  Dilemma(optionA: "T'étouffer avec ton crachat en parlant à ton crush", optionB: "Avoir une voix qui mue d'un coup de manière stridente", sips: 3),
  Dilemma(optionA: "Répondre 'Toi aussi' quand le serveur te dit 'Bon appétit'", optionB: "Dire 'Je t'aime' au téléphone par réflexe à un inconnu", sips: 2),
  Dilemma(optionA: "Poster une photo très intime par erreur dans ta story Insta", optionB: "Liker une photo d'il y a 7 ans sur le profil de l'ex de ton partenaire", sips: 4),
  Dilemma(optionA: "Mettre ton t-shirt à l'envers au travail/école toute la journée", optionB: "Sortir avec deux chaussures complètement différentes", sips: 2),
  Dilemma(optionA: "Faire tomber ton téléphone dans les toilettes publiques", optionB: "Faire tomber tes clés dans une bouche d'égout", sips: 4),
  Dilemma(optionA: "Avouer un mensonge vieux de 5 ans à tes amis", optionB: "Devoir leur mentir à nouveau aujourd'hui", sips: 3),
  Dilemma(optionA: "Bloquer ta tête dans les barreaux d'une grille devant des gens", optionB: "Rester coincé dans un pull trop étroit dans un magasin", sips: 3),
  Dilemma(optionA: "Parler avec un gros cheveu sur la langue pendant 1 semaine", optionB: "Devoir cligner des yeux exagérément chaque fois qu'on te parle", sips: 2),
  Dilemma(optionA: "Avoir un tatouage totalement raté sur l'avant-bras", optionB: "Avoir un piercing au nez mal percé qui penche", sips: 3),
  Dilemma(optionA: "Manger un plat très ailé avant un premier rdv", optionB: "Manger du bonbon qui colle aux dents lors d'une présentation importante", sips: 2),
  Dilemma(optionA: "Rentrer dans la mauvaise voiture sur un parking en pensant que c'est la tienne", optionB: "Rentrer chez des inconnus en te trompant d'étage", sips: 3),
  Dilemma(optionA: "Raconter une blague et que personne ne rie du tout", optionB: "Rire tout seul très fort à une blague que personne d'autre n'a comprise", sips: 2),
  Dilemma(optionA: "Lâcher un gros rot devant tes beaux-parents", optionB: "Faire tomber ton verre d'eau sur les genoux de ton beau-père", sips: 3),
  Dilemma(optionA: "T'apercevoir que tu as du maquillage qui a bavait sur tout le visage", optionB: "Avoir une énorme trace de transpiration sous les bras lors d'une soirée", sips: 3),
  Dilemma(optionA: "Confondre deux jumeaux et leur dire des secrets croisés", optionB: "Oublier l'anniversaire de ton partenaire amoureux", sips: 4),
  Dilemma(optionA: "Te faire prendre en train de chanter comme un fou sous la douche", optionB: "Te faire prendre en train de danser de manière ridicule devant ton miroir", sips: 2),
  Dilemma(optionA: "Devoir marcher avec des talons aiguilles de 15cm pendant une journée", optionB: "Devoir faire toute une journée de marche pieds nus", sips: 3),
  Dilemma(optionA: "Perdre ta maillot de bain dans un toboggan aquatique", optionB: "Déchirer ton pantalon au niveau des fesses en te baissant", sips: 4),

  // --- Aventure, Espace & Fantastique ---
  Dilemma(optionA: "Être attaqué par 100 canards à la taille d'un cheval", optionB: "Être attaqué par 1 cheval à la taille d'un canard", sips: 3),
  Dilemma(optionA: "Explorer les profondeurs de l'océan", optionB: "Explorer l'espace lointain", sips: 2),
  Dilemma(optionA: "Vivre dans l'univers de Harry Potter", optionB: "Vivre dans l'univers du Seigneur des Anneaux", sips: 2),
  Dilemma(optionA: "Être capturé par des pirates au 17ème siècle", optionB: "Être capturé par des extraterrestres au 31ème siècle", sips: 3),
  Dilemma(optionA: "Combattre un zombie avec une poêle à frire", optionB: "Combattre un vampire avec une brosse à dents", sips: 3),
  Dilemma(optionA: "Avoir un dragon domestique mais qui brûle tes meubles", optionB: "Avoir un licorne mais qui mange toutes tes affaires", sips: 2),
  Dilemma(optionA: "Vivre une invasion d'extraterrestres", optionB: "Vivre une apocalypse zombie", sips: 4),
  Dilemma(optionA: "Être un sorcier médiocre", optionB: "Être un super-héros sans aucun super-pouvoir (type Batman)", sips: 2),
  Dilemma(optionA: "Découvrir une nouvelle planète habitable", optionB: "Découvrir le remède contre le vieillissement", sips: 3),
  Dilemma(optionA: "Être perdu dans une forêt équatoriale géante", optionB: "Être perdu dans le désert du Sahara", sips: 4),
  Dilemma(optionA: "Nager avec un grand requin blanc", optionB: "Marcher dans une cage avec un lion affamé", sips: 4),
  Dilemma(optionA: "Posséder la lampe d'un génie mais avec 1 seul vœu", optionB: "Posséder un tapis volant qui ne marche qu'à 10km/h", sips: 2),
  Dilemma(optionA: "Devoir vivre dans un monde où la magie existe mais tu es un simple moldu", optionB: "Vivre dans un monde technologique futuriste mais être analphabète", sips: 3),
  Dilemma(optionA: "Combattre un dinosaure à mains nues", optionB: "Combattre un robot géant avec une épée", sips: 4),
  Dilemma(optionA: "Passer une nuit dans un château hanté ultra effrayant", optionB: "Passer une nuit seul dans un cimetière la nuit d'Halloween", sips: 3),
  Dilemma(optionA: "Être transformé en loup-garou à chaque pleine lune", optionB: "Être un vampire qui ne peut jamais voir le soleil", sips: 3),
  Dilemma(optionA: "Découvrir la cité perdue de l'Atlantide", optionB: "Trouver le trésor d'Eldorado", sips: 2),
  Dilemma(optionA: "Avoir une machine à voyager dans le temps mais bloquée pour un seul voyage", optionB: "Avoir une porte magique qui t'emmène n'importe où sur Terre à volonté", sips: 3),
  Dilemma(optionA: "Être un astronaute abandonné sur Mars", optionB: "Être un sous-marinier coincé dans la fosse des Mariannes", sips: 4),
  Dilemma(optionA: "Posséder le pouvoir de communiquer avec les esprits", optionB: "Posséder le pouvoir de voir le futur des objets en les touchant", sips: 3),
  Dilemma(optionA: "Vivre dans un monde dystopique style 'Cyberpunk'", optionB: "Vivre dans un monde post-apocalyptique style 'Mad Max'", sips: 3),
  Dilemma(optionA: "Être un chevalier au Moyen Âge", optionB: "Être un samouraï dans le Japon féodal", sips: 2),
  Dilemma(optionA: "Avoir un sabre laser opérationnel", optionB: "Avoir un hoverboard comme dans Retour vers le Futur", sips: 2),
  Dilemma(optionA: "Traverser l'Antarctique à pied", optionB: "Traverser l'Océan Pacifique en voilier solo", sips: 4),
  Dilemma(optionA: "Découvrir que nous sommes dans une simulation informatique", optionB: "Découvrir que le monde va s'arrêter dans 100 ans", sips: 4),

  // --- Choix Quotidiens & Bizarres ---
  Dilemma(optionA: "Marcher sur un Lego chaque matin au réveil", optionB: "Se cogner le petit orteil contre un meuble chaque soir", sips: 3),
  Dilemma(optionA: "Avoir toujours une chanson hyper agaçante coincée dans la tête", optionB: "Avoir toujours une sensation de d'étiquette qui gratte dans le dos", sips: 2),
  Dilemma(optionA: "Perdre tes clés une fois par semaine", optionB: "Perdre ton portefeuille une fois par mois", sips: 3),
  Dilemma(optionA: "Avoir un trou dans tes chaussettes tous les jours", optionB: "Avoir toujours une fermeture éclair coincée", sips: 2),
  Dilemma(optionA: "Ne pouvoir mettre que des vêtements trop grands", optionB: "Ne pouvoir mettre que des vêtements un peu trop serrés", sips: 2),
  Dilemma(optionA: "Devoir laver la vaisselle à la main toute ta vie", optionB: "Devoir passer l'aspirateur 2 fois par jour toute ta vie", sips: 2),
  Dilemma(optionA: "Avoir des ongles toujours trop courts", optionB: "Avoir une frange/des cheveux qui te tombent constamment dans les yeux", sips: 2),
  Dilemma(optionA: "Mettre du jus d'orange après s'être brossé les dents", optionB: "Manger des chips ramollies et humides", sips: 3),
  Dilemma(optionA: "Toujours rater le bus/métro de 10 secondes", optionB: "Toujours te faire flasher par un radar à 1 km/h au-dessus", sips: 3),
  Dilemma(optionA: "Avoir de la poussière constamment dans les yeux", optionB: "Avoir un moustique qui bourdonne près de ton oreille toute la nuit", sips: 3),
  Dilemma(optionA: "Devoir dire 'Oups' à chaque fois que tu fais un pas", optionB: "Devoir clapper des mains à chaque fois que tu te lèves", sips: 2),
  Dilemma(optionA: "Dormir sur un matelas dur comme de la pierre", optionB: "Dormir sur un matelas mou comme de l'eau où tu t'enfonces", sips: 2),
  Dilemma(optionA: "Avoir une télécommande avec des piles faibles qu'il faut taper", optionB: "Avoir un Wi-Fi qui saute toutes les 15 minutes", sips: 3),
  Dilemma(optionA: "Ne plus jamais pouvoir porter de baskets", optionB: "Ne plus jamais pouvoir porter de pantalon (uniquement shorts/jupes)", sips: 2),
  Dilemma(optionA: "Devoir mettre de la crème solaire toutes les heures", optionB: "Devoir mettre du baume à lèvres toutes les 20 minutes", sips: 2),
  Dilemma(optionA: "Que ta boisson soit toujours un peu trop sucrée", optionB: "Que ta nourriture soit toujours un peu trop salée", sips: 2),
  Dilemma(optionA: "Avoir une étiquette de vêtement impossible à couper qui gratte", optionB: "Avoir un fil qui dépasse de ton pull et qui le détricote si tu tires", sips: 2),
  Dilemma(optionA: "Avoir toujours les mains froides comme de la glace", optionB: "Avoir toujours les mains moites", sips: 3),
  Dilemma(optionA: "Rater la marche d'un escalier une fois par jour", optionB: "Te faire pincer par une porte une fois par semaine", sips: 3),
  Dilemma(optionA: "Devoir porter une montre qui avance de 20 minutes", optionB: "Devoir porter une montre qui retarde de 10 minutes", sips: 2),
  Dilemma(optionA: "N'avoir que du savon liquide qui sent le poisson", optionB: "N'avoir que du shampoing qui te pique les yeux affreusement", sips: 3),
  Dilemma(optionA: "Avoir le hoquet pendant 24h d'affilée une fois par mois", optionB: "Avoir un éternuement bloqué toute la journée", sips: 3),
  Dilemma(optionA: "Devoir porter des lunettes de soleil à l'intérieur pour toujours", optionB: "Devoir porter un casque de chantier partout où tu vas", sips: 2),
  Dilemma(optionA: "Ne pouvoir boire ton eau que dans un biberon", optionB: "Ne pouvoir manger ton repas que dans une gamelle de chien", sips: 4),
  Dilemma(optionA: "Devoir dire au revoir 3 fois à chaque personne avant de partir", optionB: "Devoir faire un discours de 2 minutes à chaque fois que tu arrives à une soirée", sips: 3),
];

// ==========================================
// 2. ÉCRAN DE CONFIGURATION DES JOUEURS
// ==========================================
class TuPreferesScreen extends StatefulWidget {
  const TuPreferesScreen({super.key});

  @override
  State<TuPreferesScreen> createState() => _TuPreferesScreenState();
}

class _TuPreferesScreenState extends State<TuPreferesScreen> {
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
          content: const Text('Il faut au moins 2 joueurs pour jouer à Tu Préfères !'),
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
        builder: (context) => TuPreferesGameBoard(initialPlayers: _players),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text(
          '🤷‍♂️ Configuration Tu Préfères',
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
                border: Border.all(color: const Color(0xFFA855F7).withValues(alpha: 0.5)),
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
                    icon: const Icon(Icons.add_circle, color: Color(0xFFA855F7), size: 32),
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
                              backgroundColor: const Color(0xFFA855F7),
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
                  backgroundColor: const Color(0xFFA855F7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _startGame,
                child: const Text(
                  'LANCER LES DILEMMES 🚀',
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
class TuPreferesGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  const TuPreferesGameBoard({super.key, required this.initialPlayers});

  @override
  State<TuPreferesGameBoard> createState() => _TuPreferesGameBoardState();
}

class _TuPreferesGameBoardState extends State<TuPreferesGameBoard> {
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};

  int _currentPlayerIndex = 0;
  late Dilemma _currentDilemma;
  String? _selectedOption; // 'A' ou 'B'

  @override
  void initState() {
    super.initState();
    _players = List.from(widget.initialPlayers);
    for (var p in _players) {
      _sipsTracker[p] = 0;
    }
    _nextDilemma();
  }

  void _nextDilemma() {
    setState(() {
      _currentDilemma = dilemmas[Random().nextInt(dilemmas.length)];
      _selectedOption = null;
    });
  }

  void _nextPlayer() {
    setState(() {
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
      _nextDilemma();
    });
  }

  void _showDistributionDialog() {
    int sips = _currentDilemma.sips;
    Map<String, int> sipsAssigned = {for (var p in _players) p: 0};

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
                  "🍺 DISTRIBUTION DES GORGÉES",
                  style: TextStyle(color: Color(0xFFFFB800), fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  "Les perdants/minorité boivent $sips gorgée(s) !",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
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
                  int count = sipsAssigned[player]!;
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
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline, color: Colors.white38),
                              onPressed: count > 0
                                  ? () {
                                      setDialogState(() {
                                        sipsAssigned[player] = count - 1;
                                      });
                                    }
                                  : null,
                            ),
                            Text(
                              '$count',
                              style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline, color: Color(0xFFFFB800)),
                              onPressed: () {
                                setDialogState(() {
                                  sipsAssigned[player] = count + sips;
                                });
                              },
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
                  backgroundColor: const Color(0xFFA855F7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  setState(() {
                    sipsAssigned.forEach((player, count) {
                      _sipsTracker[player] = (_sipsTracker[player] ?? 0) + count;
                    });
                  });
                  Navigator.pop(context);
                  _nextPlayer();
                },
                child: const Text('VALIDER & SUIVANT 🚀', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF13102B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('📜 Règles : Tu Préfères ?', style: TextStyle(color: Color(0xFFA855F7), fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "1. À chaque tour, un joueur actif lit le dilemme.",
                style: TextStyle(color: Colors.white70, height: 1.4),
              ),
              SizedBox(height: 8),
              Text(
                "2. Tout le monde vote en même temps (Option A ou Option B).",
                style: TextStyle(color: Colors.white70, height: 1.4),
              ),
              SizedBox(height: 8),
              Text(
                "3. Les personnes dans la MINORITÉ doivent boire le nombre de gorgées indiquées !",
                style: TextStyle(color: Color(0xFFFF2A75), height: 1.4, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                "4. En cas d'égalité parfaite, tout le monde boit 1 gorgée de consolation !",
                style: TextStyle(color: Color(0xFFFFB800), height: 1.4, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Compris !', style: TextStyle(color: Color(0xFFA855F7), fontWeight: FontWeight.bold)),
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
                    Text("${entry.value} 🍺", style: const TextStyle(color: Color(0xFFA855F7), fontWeight: FontWeight.bold)),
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
              backgroundColor: const Color(0xFFA855F7),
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

    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text(
          '🤷‍♂️ Tu préfères ?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded, color: Color(0xFFA855F7)),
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
                  color: const Color(0xFFA855F7).withValues(alpha: 0.5),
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
                        colors: [Color(0xFFA855F7), Color(0xFF00F0FF)],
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
                          "À TON TOUR DE PRÉSENTER",
                          style: TextStyle(
                            color: const Color(0xFFA855F7).withValues(alpha: 0.9),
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
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFB800).withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFB800), width: 1),
                    ),
                    child: Text(
                      "🍺 ${_currentDilemma.sips} G.",
                      style: const TextStyle(
                        color: Color(0xFFFFB800),
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // OPTION A (CYAN)
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedOption = 'A'),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _selectedOption == 'A'
                        ? const Color(0xFF00F0FF).withValues(alpha: 0.25)
                        : const Color(0xFF13102B),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFF00F0FF),
                      width: _selectedOption == 'A' ? 2.5 : 1,
                    ),
                    boxShadow: _selectedOption == 'A'
                        ? [
                            BoxShadow(
                              color: const Color(0xFF00F0FF).withValues(alpha: 0.4),
                              blurRadius: 20,
                              spreadRadius: 1,
                            )
                          ]
                        : [],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Center(
                      child: Text(
                        _currentDilemma.optionA,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12.0),
              child: Text(
                "⚡ OU ⚡",
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
            ),

            // OPTION B (PINK)
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedOption = 'B'),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _selectedOption == 'B'
                        ? const Color(0xFFFF2A75).withValues(alpha: 0.25)
                        : const Color(0xFF13102B),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFFFF2A75),
                      width: _selectedOption == 'B' ? 2.5 : 1,
                    ),
                    boxShadow: _selectedOption == 'B'
                        ? [
                            BoxShadow(
                              color: const Color(0xFFFF2A75).withValues(alpha: 0.4),
                              blurRadius: 20,
                              spreadRadius: 1,
                            )
                          ]
                        : [],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Center(
                      child: Text(
                        _currentDilemma.optionB,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ZONE D'INSTRUCTION ET BOUTONS DE DISTRIBUTION
            if (_selectedOption != null) ...[
              Text(
                "Votez tous en même temps ! La minorité boit ${_currentDilemma.sips} gorgée(s).",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFFF2A75),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFA855F7),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 6,
                  ),
                  onPressed: _showDistributionDialog,
                  child: const Text(
                    'DISTRIBUER LES GORGÉES 🍺',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ] else ...[
              Text(
                "Sélectionne un choix sur la carte pour lancer le vote du groupe",
                style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}