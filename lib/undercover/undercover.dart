import 'dart:math';
import 'package:flutter/material.dart';

// ==========================================
// 1. MODÈLES & DONNÉES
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

final List<Map<String, String>> wordPairs = [
// --- Boissons & Alimentation (1 à 50) ---
  {'civil': 'Café', 'undercover': 'Thé'},
  {'civil': 'Bière', 'undercover': 'Vin'},
  {'civil': 'Burger', 'undercover': 'Pizza'},
  {'civil': 'Coca-Cola', 'undercover': 'Pepsi'},
  {'civil': 'Chocolat', 'undercover': 'Caramel'},
  {'civil': 'Frite', 'undercover': 'Chips'},
  {'civil': 'Pomme', 'undercover': 'Poire'},
  {'civil': 'Jus d\'orange', 'undercover': 'Limonade'},
  {'civil': 'Eau gazeuse', 'undercover': 'Eau plate'},
  {'civil': 'Rhum', 'undercover': 'Vodka'},
  {'civil': 'Whisky', 'undercover': 'Cognac'},
  {'civil': 'Cocktail', 'undercover': 'Mocktail'},
  {'civil': 'Kebab', 'undercover': 'Tacos'},
  {'civil': 'Sushi', 'undercover': 'Maki'},
  {'civil': 'Spaghetti', 'undercover': 'Tagliatelles'},
  {'civil': 'Pain', 'undercover': 'Baguette'},
  {'civil': 'Croissant', 'undercover': 'Pain au chocolat'},
  {'civil': 'Fromage', 'undercover': 'Beurre'},
  {'civil': 'Gâteau', 'undercover': 'Tarte'},
  {'civil': 'Glace', 'undercover': 'Sorbet'},
  {'civil': 'Moutarde', 'undercover': 'Ketchup'},
  {'civil': 'Mayonnaise', 'undercover': 'Sauce samouraï'},
  {'civil': 'Sel', 'undercover': 'Poivre'},
  {'civil': 'Fraise', 'undercover': 'Framboise'},
  {'civil': 'Citron', 'undercover': 'Pamplemousse'},
  {'civil': 'Pastèque', 'undercover': 'Melon'},
  {'civil': 'Banane', 'undercover': 'Ananas'},
  {'civil': 'Pêche', 'undercover': 'Aricot'},
  {'civil': 'Riz', 'undercover': 'Sémoule'},
  {'civil': 'Haricot', 'undercover': 'Petit pois'},
  {'civil': 'Carotte', 'undercover': 'Navet'},
  {'civil': 'Poivron', 'undercover': 'Piment'},
  {'civil': 'Champignon', 'undercover': 'Truffe'},
  {'civil': 'Salade', 'undercover': 'Épinard'},
  {'civil': 'Soupe', 'undercover': 'Bouillon'},
  {'civil': 'Oignon', 'undercover': 'Ail'},
  {'civil': 'Saucisson', 'undercover': 'Jambon'},
  {'civil': 'Poulet', 'undercover': 'Dinde'},
  {'civil': 'Bifteck', 'undercover': 'Entrecôte'},
  {'civil': 'Poisson', 'undercover': 'Crevette'},
  {'civil': 'Saumon', 'undercover': 'Thon'},
  {'civil': 'Crêpe', 'undercover': 'Gaufre'},
  {'civil': 'Beignet', 'undercover': 'Donut'},
  {'civil': 'Miel', 'undercover': 'Sirop d\'érable'},
  {'civil': 'Noisette', 'undercover': 'Amande'},
  {'civil': 'Cacahuète', 'undercover': 'Noix de cajou'},
  {'civil': 'Pop-corn', 'undercover': 'Chips'},
  {'civil': 'Sandwich', 'undercover': 'Panini'},
  {'civil': 'Lait', 'undercover': 'Crème fraîche'},
  {'civil': 'Tequila', 'undercover': 'Gin'},

  // --- Animaux & Nature (51 à 100) ---
  {'civil': 'Chien', 'undercover': 'Chat'},
  {'civil': 'Loup', 'undercover': 'Renard'},
  {'civil': 'Lion', 'undercover': 'Tigre'},
  {'civil': 'Panthère', 'undercover': 'Léopard'},
  {'civil': 'Ours', 'undercover': 'Panda'},
  {'civil': 'Cheval', 'undercover': 'Poney'},
  {'civil': 'Âne', 'undercover': 'Mulet'},
  {'civil': 'Vache', 'undercover': 'Taureau'},
  {'civil': 'Mouton', 'undercover': 'Chèvre'},
  {'civil': 'Cochon', 'undercover': 'Sanglier'},
  {'civil': 'Aigle', 'undercover': 'Vautour'},
  {'civil': 'Faucon', 'undercover': 'Buse'},
  {'civil': 'Chouette', 'undercover': 'Hibou'},
  {'civil': 'Pigeon', 'undercover': 'Moineau'},
  {'civil': 'Dauphin', 'undercover': 'Baleine'},
  {'civil': 'Requin', 'undercover': 'Espadon'},
  {'civil': 'Pieuvre', 'undercover': 'Calmar'},
  {'civil': 'Crocodile', 'undercover': 'Alligator'},
  {'civil': 'Serpent', 'undercover': 'Lézard'},
  {'civil': 'Grenouille', 'undercover': 'Crapaud'},
  {'civil': 'Tortue', 'undercover': 'Escargot'},
  {'civil': 'Abeille', 'undercover': 'Guêpe'},
  {'civil': 'Mouche', 'undercover': 'Moustique'},
  {'civil': 'Papillon', 'undercover': 'Libellule'},
  {'civil': 'Fourmi', 'undercover': 'Termite'},
  {'civil': 'Araignée', 'undercover': 'Scorpion'},
  {'civil': 'Singes', 'undercover': 'Gorille'},
  {'civil': 'Chimpanzé', 'undercover': 'Orang-outan'},
  {'civil': 'Kangourou', 'undercover': 'Koala'},
  {'civil': 'Éléphant', 'undercover': 'Rhinocéros'},
  {'civil': 'Hippopotame', 'undercover': 'Girafe'},
  {'civil': 'Caméléon', 'undercover': 'Iguane'},
  {'civil': 'Rat', 'undercover': 'Souris'},
  {'civil': 'Écureuil', 'undercover': 'Castor'},
  {'civil': 'Lapin', 'undercover': 'Lièvre'},
  {'civil': 'Hamster', 'undercover': 'Cochon d\'Inde'},
  {'civil': 'Flamant rose', 'undercover': 'Cygne'},
  {'civil': 'Canard', 'undercover': 'Oie'},
  {'civil': 'Poule', 'undercover': 'Dindon'},
  {'civil': 'Soleil', 'undercover': 'Lune'},
  {'civil': 'Étoile', 'undercover': 'Planète'},
  {'civil': 'Nuage', 'undercover': 'Brouillard'},
  {'civil': 'Pluie', 'undercover': 'Neige'},
  {'civil': 'Orage', 'undercover': 'Tempête'},
  {'civil': 'Rivière', 'undercover': 'Fleuve'},
  {'civil': 'Lac', 'undercover': 'Étang'},
  {'civil': 'Mer', 'undercover': 'Océan'},
  {'civil': 'Montagne', 'undercover': 'Colline'},
  {'civil': 'Forêt', 'undercover': 'Jungle'},
  {'civil': 'Désert', 'undercover': 'Savane'},

  // --- Transports & Objets du quotidien (101 à 150) ---
  {'civil': 'Avion', 'undercover': 'Train'},
  {'civil': 'Voiture', 'undercover': 'Camion'},
  {'civil': 'Moto', 'undercover': 'Scooter'},
  {'civil': 'Vélo', 'undercover': 'Trottinette'},
  {'civil': 'Bateau', 'undercover': 'Yacht'},
  {'civil': 'Sous-marin', 'undercover': 'Péniche'},
  {'civil': 'Hélicoptère', 'undercover': 'Drone'},
  {'civil': 'Bus', 'undercover': 'Tramway'},
  {'civil': 'Métro', 'undercover': 'RER'},
  {'civil': 'Taxi', 'undercover': 'Uber'},
  {'civil': 'Téléphone', 'undercover': 'Tablette'},
  {'civil': 'Ordinateur', 'undercover': 'Télévision'},
  {'civil': 'Souris', 'undercover': 'Clavier'},
  {'civil': 'Écran', 'undercover': 'Projecteur'},
  {'civil': 'Casque', 'undercover': 'Écouteurs'},
  {'civil': 'Enceinte', 'undercover': 'Radio'},
  {'civil': 'Montre', 'undercover': 'Horloge'},
  {'civil': 'Lunettes', 'undercover': 'Lentilles'},
  {'civil': 'Sac à dos', 'undercover': 'Valise'},
  {'civil': 'Portefeuille', 'undercover': 'Porte-monnaie'},
  {'civil': 'Clef', 'undercover': 'Badge'},
  {'civil': 'Stylo', 'undercover': 'Crayon'},
  {'civil': 'Cahier', 'undercover': 'Carnet'},
  {'civil': 'Livre', 'undercover': 'Bande dessinée'},
  {'civil': 'Ciseaux', 'undercover': 'Bistouri'},
  {'civil': 'Colle', 'undercover': 'Scotch'},
  {'civil': 'Gomme', 'undercover': 'Tipp-Ex'},
  {'civil': 'Règle', 'undercover': 'Mètre'},
  {'civil': 'Chaise', 'undercover': 'Tabouret'},
  {'civil': 'Fauteuil', 'undercover': 'Canapé'},
  {'civil': 'Lit', 'undercover': 'Hamac'},
  {'civil': 'Table', 'undercover': 'Bureau'},
  {'civil': 'Armoire', 'undercover': 'Commode'},
  {'civil': 'Miroir', 'undercover': 'Vitre'},
  {'civil': 'Lampe', 'undercover': 'Bougie'},
  {'civil': 'Tapis', 'undercover': 'Moquette'},
  {'civil': 'Coussin', 'undercover': 'Oreiller'},
  {'civil': 'Couverture', 'undercover': 'Couette'},
  {'civil': 'Assiette', 'undercover': 'Bol'},
  {'civil': 'Verre', 'undercover': 'Tasse'},
  {'civil': 'Fourchette', 'undercover': 'Cuillère'},
  {'civil': 'Couteau', 'undercover': 'Épée'},
  {'civil': 'Poêle', 'undercover': 'Casserole'},
  {'civil': 'Four', 'undercover': 'Micro-ondes'},
  {'civil': 'Frigo', 'undercover': 'Congélateur'},
  {'civil': 'Balai', 'undercover': 'Aspirateur'},
  {'civil': 'Éponge', 'undercover': 'Chiffon'},
  {'civil': 'Savon', 'undercover': 'Gel douche'},
  {'civil': 'Shampoing', 'undercover': 'Après-shampoing'},
  {'civil': 'Serviette', 'undercover': 'Peignoir'},

  // --- Musique, Loisirs & Culture (151 à 200) ---
  {'civil': 'Guitare', 'undercover': 'Piano'},
  {'civil': 'Violon', 'undercover': 'Violoncelle'},
  {'civil': 'Flûte', 'undercover': 'Saxophone'},
  {'civil': 'Trompette', 'undercover': 'Trombone'},
  {'civil': 'Batterie', 'undercover': 'Tambour'},
  {'civil': 'Micro', 'undercover': 'Mégaphone'},
  {'civil': 'Concert', 'undercover': 'Festival'},
  {'civil': 'Opéra', 'undercover': 'Théâtre'},
  {'civil': 'Cinéma', 'undercover': 'Série'},
  {'civil': 'Film', 'undercover': 'Documentaire'},
  {'civil': 'Roman', 'undercover': 'Poème'},
  {'civil': 'Manga', 'undercover': 'Comics'},
  {'civil': 'Peinture', 'undercover': 'Dessin'},
  {'civil': 'Sculpture', 'undercover': 'Statue'},
  {'civil': 'Musée', 'undercover': 'Galerie'},
  {'civil': 'Football', 'undercover': 'Rugby'},
  {'civil': 'Basketball', 'undercover': 'Volleyball'},
  {'civil': 'Tennis', 'undercover': 'Badminton'},
  {'civil': 'Ping-pong', 'undercover': 'Squash'},
  {'civil': 'Golf', 'undercover': 'Minigolf'},
  {'civil': 'Ski', 'undercover': 'Snowboard'},
  {'civil': 'Patin à glace', 'undercover': 'Roller'},
  {'civil': 'Natation', 'undercover': 'Plongée'},
  {'civil': 'Course', 'undercover': 'Marathon'},
  {'civil': 'Boxe', 'undercover': 'Karaté'},
  {'civil': 'Judo', 'undercover': 'Lutte'},
  {'civil': 'Danse', 'undercover': 'Gymnastique'},
  {'civil': 'Échecs', 'undercover': 'Dames'},
  {'civil': 'Poker', 'undercover': 'Blackjack'},
  {'civil': 'Belote', 'undercover': 'Tarot'},
  {'civil': 'Monopoly', 'undercover': 'Bonne Paye'},
  {'civil': 'Uno', 'undercover': '8 Américain'},
  {'civil': 'Puzzle', 'undercover': 'Lego'},
  {'civil': 'Poupée', 'undercover': 'Peluche'},
  {'civil': 'Console', 'undercover': 'PC Gamer'},
  {'civil': 'PlayStation', 'undercover': 'Xbox'},
  {'civil': 'Nintendo', 'undercover': 'Sega'},
  {'civil': 'Mario', 'undercover': 'Sonic'},
  {'civil': 'Zelda', 'undercover': 'Pokemon'},
  {'civil': 'GTA', 'undercover': 'Call of Duty'},
  {'civil': 'Minecraft', 'undercover': 'Roblox'},
  {'civil': 'Fortnite', 'undercover': 'Apex Legends'},
  {'civil': 'Plage', 'undercover': 'Piscine'},
  {'civil': 'Camping', 'undercover': 'Hôtel'},
  {'civil': 'Zoo', 'undercover': 'Aquarium'},
  {'civil': 'Parc d\'attractions', 'undercover': 'Fête foraine'},
  {'civil': 'Cirque', 'undercover': 'Cabaret'},
  {'civil': 'Magie', 'undercover': 'Illusion'},
  {'civil': 'Bar', 'undercover': 'Boîte de nuit'},
  {'civil': 'Restaurant', 'undercover': 'Bistrot'},

  // --- Métiers & Lieux (201 à 250) ---
  {'civil': 'Médecin', 'undercover': 'Infirmier'},
  {'civil': 'Chirurgien', 'undercover': 'Dentiste'},
  {'civil': 'Pompier', 'undercover': 'Policier'},
  {'civil': 'Gendarme', 'undercover': 'Militaire'},
  {'civil': 'Juge', 'undercover': 'Avocat'},
  {'civil': 'Professeur', 'undercover': 'Instituteur'},
  {'civil': 'Élève', 'undercover': 'Étudiant'},
  {'civil': 'Cuisinier', 'undercover': 'Pâtissier'},
  {'civil': 'Boucher', 'undercover': 'Charcutier'},
  {'civil': 'Boulanger', 'undercover': 'Épicier'},
  {'civil': 'Serveur', 'undercover': 'Barman'},
  {'civil': 'Pilote', 'undercover': 'Capitaine'},
  {'civil': 'Astronaute', 'undercover': 'Cosmonaute'},
  {'civil': 'Acteur', 'undercover': 'Réalisateur'},
  {'civil': 'Chanteur', 'undercover': 'Musique'},
  {'civil': 'Écrivain', 'undercover': 'Journaliste'},
  {'civil': 'Photographe', 'undercover': 'Cinéaste'},
  {'civil': 'Architecte', 'undercover': 'Ingénieur'},
  {'civil': 'Mécanicien', 'undercover': 'Garagiste'},
  {'civil': 'Plombier', 'undercover': 'Électricien'},
  {'civil': 'Jardinier', 'undercover': 'Paysagiste'},
  {'civil': 'Agriculteur', 'undercover': 'Éleveur'},
  {'civil': 'Président', 'undercover': 'Ministre'},
  {'civil': 'Maire', 'undercover': 'Député'},
  {'civil': 'Roi', 'undercover': 'Empereur'},
  {'civil': 'Prince', 'undercover': 'Duc'},
  {'civil': 'Château', 'undercover': 'Palais'},
  {'civil': 'Maison', 'undercover': 'Appartement'},
  {'civil': 'Chambre', 'undercover': 'Salon'},
  {'civil': 'Cuisine', 'undercover': 'Salle de bain'},
  {'civil': 'Jardin', 'undercover': 'Balcon'},
  {'civil': 'Garage', 'undercover': 'Cave'},
  {'civil': 'Grenier', 'undercover': 'Toit'},
  {'civil': 'École', 'undercover': 'Université'},
  {'civil': 'Hôpital', 'undercover': 'Clinique'},
  {'civil': 'Pharmacie', 'undercover': 'Laboratoire'},
  {'civil': 'Banque', 'undercover': 'Poste'},
  {'civil': 'Supermarché', 'undercover': 'Marché'},
  {'civil': 'Boutique', 'undercover': 'Magasin'},
  {'civil': 'Gare', 'undercover': 'Aéroport'},
  {'civil': 'Port', 'undercover': 'Quai'},
  {'civil': 'Pont', 'undercover': 'Tunnel'},
  {'civil': 'Rue', 'undercover': 'Avenue'},
  {'civil': 'Place', 'undercover': 'Boulevard'},
  {'civil': 'Parc', 'undercover': 'Square'},
  {'civil': 'Stade', 'undercover': 'Gymnase'},
  {'civil': 'Église', 'undercover': 'Cathédrale'},
  {'civil': 'Cimetière', 'undercover': 'Mausolée'},
  {'civil': 'Prison', 'undercover': 'Commissariat'},
  {'civil': 'Usine', 'undercover': 'Chantier'},
  // --- Vêtements & Mode (251 à 300) ---
  {'civil': 'Pantalon', 'undercover': 'Jean'},
  {'civil': 'T-shirt', 'undercover': 'Débardeur'},
  {'civil': 'Chemise', 'undercover': 'Chemisier'},
  {'civil': 'Pull', 'undercover': 'Sweat'},
  {'civil': 'Veste', 'undercover': 'Manteau'},
  {'civil': 'Anorak', 'undercover': 'Doudoune'},
  {'civil': 'Jupe', 'undercover': 'Robe'},
  {'civil': 'Short', 'undercover': 'Bermuda'},
  {'civil': 'Costume', 'undercover': 'Smoking'},
  {'civil': 'Chaussette', 'undercover': 'Collant'},
  {'civil': 'Chaussure', 'undercover': 'Baskets'},
  {'civil': 'Botte', 'undercover': 'Bottine'},
  {'civil': 'Sandale', 'undercover': 'Tongs'},
  {'civil': 'Pantoufle', 'undercover': 'Chausson'},
  {'civil': 'Chapeau', 'undercover': 'Casquette'},
  {'civil': 'Bonnet', 'undercover': 'Béret'},
  {'civil': 'Écharpe', 'undercover': 'Foulard'},
  {'civil': 'Gant', 'undercover': 'Moufle'},
  {'civil': 'Ceinture', 'undercover': 'Bretelles'},
  {'civil': 'Cravate', 'undercover': 'Nœud papillon'},
  {'civil': 'Pyjama', 'undercover': 'Nuisette'},
  {'civil': 'Maillot de bain', 'undercover': 'Bikini'},
  {'civil': 'Sous-vêtement', 'undercover': 'Lingerie'},
  {'civil': 'Bague', 'undercover': 'Alliance'},
  {'civil': 'Collier', 'undercover': 'Pendentif'},
  {'civil': 'Bracelet', 'undercover': 'Gourmette'},
  {'civil': 'Boucle d\'oreille', 'undercover': 'Piercing'},
  {'civil': 'Parapluie', 'undercover': 'Imperméable'},
  {'civil': 'Baguette', 'undercover': 'Éventail'},
  {'civil': 'Montre', 'undercover': 'Chronomètre'},
  {'civil': 'Lunettes de soleil', 'undercover': 'Masque de ski'},
  {'civil': 'Baskets', 'undercover': 'Crampons'},
  {'civil': 'Talons', 'undercover': 'Escarpins'},
  {'civil': 'Sac à main', 'undercover': 'Pochette'},
  {'civil': 'Valise', 'undercover': 'Malle'},
  {'civil': 'Gilet', 'undercover': 'Cardigan'},
  {'civil': 'Parka', 'undercover': 'K-Way'},
  {'civil': 'Peignoir', 'undercover': 'Robe de chambre'},
  {'civil': 'Caleçon', 'undercover': 'Boxer'},
  {'civil': 'Slip', 'undercover': 'Tangas'},
  {'civil': 'Tatouage', 'undercover': 'Piercing'},
  {'civil': 'Bouton de manchette', 'undercover': 'Épingle'},
  {'civil': 'Bandeau', 'undercover': 'Serre-tête'},
  {'civil': 'Peigne', 'undercover': 'Brosse'},
  {'civil': 'Rouge à lèvres', 'undercover': 'Gloss'},
  {'civil': 'Vernis', 'undercover': 'Dissolvant'},
  {'civil': 'Mascara', 'undercover': 'Eyeliner'},
  {'civil': 'Parfum', 'undercover': 'Déodorant'},
  {'civil': 'Rasoir', 'undercover': 'Tondeuse'},
  {'civil': 'Savon', 'undercover': 'Gel hydroalcoolique'},

  // --- Maison & Bricolage (301 à 350) ---
  {'civil': 'Marteau', 'undercover': 'Masse'},
  {'civil': 'Clou', 'undercover': 'Vis'},
  {'civil': 'Tournevis', 'undercover': 'Perceuse'},
  {'civil': 'Pince', 'undercover': 'Tenaille'},
  {'civil': 'Scie', 'undercover': 'Meuleuse'},
  {'civil': 'Échelle', 'undercover': 'Escabeau'},
  {'civil': 'Peinture', 'undercover': 'Vernis'},
  {'civil': 'Pinceau', 'undercover': 'Rouleau'},
  {'civil': 'Pelle', 'undercover': 'Râteau'},
  {'civil': 'Pioche', 'undercover': 'Bêche'},
  {'civil': 'Brouette', 'undercover': 'Chariot'},
  {'civil': 'Tondeuse', 'undercover': 'Taille-haie'},
  {'civil': 'Tuyau d\'arrosage', 'undercover': 'Arroseur'},
  {'civil': 'Brique', 'undercover': 'Parpaing'},
  {'civil': 'Ciment', 'undercover': 'Béton'},
  {'civil': 'Plâtre', 'undercover': 'Enduit'},
  {'civil': 'Carrelage', 'undercover': 'Parquet'},
  {'civil': 'Lino', 'undercover': 'Moquette'},
  {'civil': 'Porte', 'undercover': 'Portail'},
  {'civil': 'Fenêtre', 'undercover': 'Velux'},
  {'civil': 'Volet', 'undercover': 'Store'},
  {'civil': 'Serrure', 'undercover': 'Verrou'},
  {'civil': 'Cadenas', 'undercover': 'Coffre-fort'},
  {'civil': 'Interrupteur', 'undercover': 'Prise'},
  {'civil': 'Ampoule', 'undercover': 'Spot'},
  {'civil': 'Radiateur', 'undercover': 'Chauffage'},
  {'civil': 'Ventilateur', 'undercover': 'Climatiseur'},
  {'civil': 'Cheminée', 'undercover': 'Poêle'},
  {'civil': 'Toit', 'undercover': 'Trottoir'},
  {'civil': 'Façade', 'undercover': 'Mur'},
  {'civil': 'Plafond', 'undercover': 'Plancher'},
  {'civil': 'Escalier', 'undercover': 'Ascenseur'},
  {'civil': 'Monte-charge', 'undercover': 'Escalator'},
  {'civil': 'Siphon', 'undercover': 'Evier'},
  {'civil': 'Lavabo', 'undercover': 'Vasque'},
  {'civil': 'Douche', 'undercover': 'Baignoire'},
  {'civil': 'Toilettes', 'undercover': 'Bidet'},
  {'civil': 'Poubelle', 'undercover': 'Conteneur'},
  {'civil': 'Recyclage', 'undercover': 'Compost'},
  {'civil': 'Sachet', 'undercover': 'Sachet plastique'},
  {'civil': 'Carton', 'undercover': 'Emballage'},
  {'civil': 'Corde', 'undercover': 'Ficelle'},
  {'civil': 'Sangle', 'undercover': 'Câble'},
  {'civil': 'Scotche', 'undercover': 'Ruban adhésif'},
  {'civil': 'Mètre ruban', 'undercover': 'Règle'},
  {'civil': 'Niveau', 'undercover': 'Boussole'},
  {'civil': 'Boîte à outils', 'undercover': 'Établi'},
  {'civil': 'Graine', 'undercover': 'Bouture'},
  {'civil': 'Engrais', 'undercover': 'Terreau'},
  {'civil': 'Pot de fleurs', 'undercover': 'Jardinière'},

  // --- Géographie & Univers (351 à 400) ---
  {'civil': 'France', 'undercover': 'Belgique'},
  {'civil': 'Espagne', 'undercover': 'Italie'},
  {'civil': 'Allemagne', 'undercover': 'Autriche'},
  {'civil': 'Angleterre', 'undercover': 'Écosse'},
  {'civil': 'États-Unis', 'undercover': 'Canada'},
  {'civil': 'Japon', 'undercover': 'Chine'},
  {'civil': 'Corée du Sud', 'undercover': 'Corée du Nord'},
  {'civil': 'Brésil', 'undercover': 'Argentine'},
  {'civil': 'Australie', 'undercover': 'Nouvelle-Zélande'},
  {'civil': 'Égypte', 'undercover': 'Maroc'},
  {'civil': 'Paris', 'undercover': 'Londres'},
  {'civil': 'New York', 'undercover': 'Los Angeles'},
  {'civil': 'Tokyo', 'undercover': 'Pékin'},
  {'civil': 'Rome', 'undercover': 'Athènes'},
  {'civil': 'Berlin', 'undercover': 'Vienne'},
  {'civil': 'Madrid', 'undercover': 'Lisbonne'},
  {'civil': 'Moscou', 'undercover': 'Saint-Pétersbourg'},
  {'civil': 'Région', 'undercover': 'Département'},
  {'civil': 'Pays', 'undercover': 'Continent'},
  {'civil': 'Europe', 'undercover': 'Asie'},
  {'civil': 'Afrique', 'undercover': 'Amérique'},
  {'civil': 'Pôle Nord', 'undercover': 'Pôle Sud'},
  {'civil': 'Arctique', 'undercover': 'Antarctique'},
  {'civil': 'Volcan', 'undercover': 'Cratère'},
  {'civil': 'Grotte', 'undercover': 'Caverne'},
  {'civil': 'Cascade', 'undercover': 'Geyser'},
  {'civil': 'Île', 'undercover': 'Atoll'},
  {'civil': 'Presqu\'île', 'undercover': 'Péninsule'},
  {'civil': 'Plaine', 'undercover': 'Vallée'},
  {'civil': 'Canyon', 'undercover': 'Gorge'},
  {'civil': 'Glacier', 'undercover': 'Iceberg'},
  {'civil': 'Dune', 'undercover': 'Oasis'},
  {'civil': 'Marais', 'undercover': 'Marécage'},
  {'civil': 'Terre', 'undercover': 'Mars'},
  {'civil': 'Jupiter', 'undercover': 'Saturne'},
  {'civil': 'Lune', 'undercover': 'Satellite'},
  {'civil': 'Comète', 'undercover': 'Astéroïde'},
  {'civil': 'Galaxie', 'undercover': 'Voie Lactée'},
  {'civil': 'Trou noir', 'undercover': 'Supernova'},
  {'civil': 'Constellation', 'undercover': 'Étoile filante'},
  {'civil': 'Atmosphère', 'undercover': 'Ozone'},
  {'civil': 'Équateur', 'undercover': 'Tropique'},
  {'civil': 'Nord', 'undercover': 'Sud'},
  {'civil': 'Est', 'undercover': 'Ouest'},
  {'civil': 'Carte', 'undercover': 'Globe'},
  {'civil': 'GPS', 'undercover': 'Boussole'},
  {'civil': 'Frontière', 'undercover': 'Douane'},
  {'civil': 'Drapeau', 'undercover': 'Hymne'},
  {'civil': 'Capitale', 'undercover': 'Métropole'},
  {'civil': 'Village', 'undercover': 'Hameau'},

  // --- Concepts, Émotions & Mots Abstrait (401 à 450) ---
  {'civil': 'Amour', 'undercover': 'Amitié'},
  {'civil': 'Haine', 'undercover': 'Colère'},
  {'civil': 'Joie', 'undercover': 'Bonheur'},
  {'civil': 'Tristesse', 'undercover': 'Chagrin'},
  {'civil': 'Peur', 'undercover': 'Angoisse'},
  {'civil': 'Surprise', 'undercover': 'Stupeur'},
  {'civil': 'Jalousie', 'undercover': 'Envie'},
  {'civil': 'Honte', 'undercover': 'Gêne'},
  {'civil': 'Rire', 'undercover': 'Sourire'},
  {'civil': 'Pleurer', 'undercover': 'Sangloter'},
  {'civil': 'Rêve', 'undercover': 'Cauchemar'},
  {'civil': 'Espoir', 'undercover': 'Désir'},
  {'civil': 'Vérité', 'undercover': 'Mensonge'},
  {'civil': 'Secret', 'undercover': 'Mystère'},
  {'civil': 'Silence', 'undercover': 'Bruit'},
  {'civil': 'Calme', 'undercover': 'Paix'},
  {'civil': 'Guerre', 'undercover': 'Combat'},
  {'civil': 'Vie', 'undercover': 'Mort'},
  {'civil': 'Naissance', 'undercover': 'Renaissance'},
  {'civil': 'Jeunesse', 'undercover': 'Enfance'},
  {'civil': 'Vieillesse', 'undercover': 'Retraite'},
  {'civil': 'Passé', 'undercover': 'Futur'},
  {'civil': 'Présent', 'undercover': 'Instant'},
  {'civil': 'Début', 'undercover': 'Fin'},
  {'civil': 'Départ', 'undercover': 'Arrivée'},
  {'civil': 'Victoire', 'undercover': 'Défaite'},
  {'civil': 'Succès', 'undercover': 'Échec'},
  {'civil': 'Chance', 'undercover': 'Destin'},
  {'civil': 'Richesse', 'undercover': 'Fortune'},
  {'civil': 'Pauvreté', 'undercover': 'Misère'},
  {'civil': 'Force', 'undercover': 'Puissance'},
  {'civil': 'Faiblesse', 'undercover': 'Fragilité'},
  {'civil': 'Courage', 'undercover': 'Bravoure'},
  {'civil': 'Lâcheté', 'undercover': 'Peur'},
  {'civil': 'Pardon', 'undercover': 'Pitié'},
  {'civil': 'Vengeance', 'undercover': 'Justice'},
  {'civil': 'Loi', 'undercover': 'Règle'},
  {'civil': 'Crime', 'undercover': 'Délit'},
  {'civil': 'Liberté', 'undercover': 'Indépendance'},
  {'civil': 'Égalité', 'undercover': 'Fraternité'},
  {'civil': 'Sagesse', 'undercover': 'Intelligence'},
  {'civil': 'Folie', 'undercover': 'Démence'},
  {'civil': 'Beauté', 'undercover': 'Charmes'},
  {'civil': 'Odeur', 'undercover': 'Parfum'},
  {'civil': 'Goût', 'undercover': 'Saveur'},
  {'civil': 'Lumière', 'undercover': 'Ombre'},
  {'civil': 'Obscurité', 'undercover': 'Ténèbres'},
  {'civil': 'Chaleur', 'undercover': 'Canicule'},
  {'civil': 'Froid', 'undercover': 'Gel'},
  {'civil': 'Vitesse', 'undercover': 'Énergie'},

  // --- Fantastique & Histoires (451 à 500) ---
  {'civil': 'Vampire', 'undercover': 'Loup-garou'},
  {'civil': 'Fantôme', 'undercover': 'Esprit'},
  {'civil': 'Zombie', 'undercover': 'Squelette'},
  {'civil': 'Sorcier', 'undercover': 'Mage'},
  {'civil': 'Sorcière', 'undercover': 'Fée'},
  {'civil': 'Lutin', 'undercover': 'Gnome'},
  {'civil': 'Elfe', 'undercover': 'Nain'},
  {'civil': 'Géant', 'undercover': 'Ogre'},
  {'civil': 'Dragon', 'undercover': 'Phénix'},
  {'civil': 'Licorne', 'undercover': 'Pégase'},
  {'civil': 'Sirene', 'undercover': 'Triton'},
  {'civil': 'Monstre', 'undercover': 'Démon'},
  {'civil': 'Ange', 'undercover': 'Chérubin'},
  {'civil': 'Diable', 'undercover': 'Satan'},
  {'civil': 'Alien', 'undercover': 'Extraterrestre'},
  {'civil': 'Robot', 'undercover': 'Cyborg'},
  {'civil': 'Super-héros', 'undercover': 'Vigilante'},
  {'civil': 'Super-méchant', 'undercover': 'Rival'},
  {'civil': 'Ninja', 'undercover': 'Samouraï'},
  {'civil': 'Pirate', 'undercover': 'Corsaire'},
  {'civil': 'Chevalier', 'undercover': 'Paladin'},
  {'civil': 'Viking', 'undercover': 'Barbare'},
  {'civil': 'Gladiateur', 'undercover': 'Guerrier'},
  {'civil': 'Cowboy', 'undercover': 'Sheriff'},
  {'civil': 'Indien', 'undercover': 'Chaman'},
  {'civil': 'Pharaon', 'undercover': 'Mummie'},
  {'civil': 'Empereur', 'undercover': 'Roi'},
  {'civil': 'Trésor', 'undercover': 'Boutin'},
  {'civil': 'Magie', 'undercover': 'Sortilège'},
  {'civil': 'Potion', 'undercover': 'Elixir'},
  {'civil': 'Baguette magique', 'undercover': 'Bâton'},
  {'civil': 'Grimoire', 'undercover': 'Livre de sorts'},
  {'civil': 'Château hanté', 'undercover': 'Manoir'},
  {'civil': 'Labyrinthe', 'undercover': 'Donjon'},
  {'civil': 'Machine à voyager dans le temps', 'undercover': 'Téléporteur'},
  {'civil': 'Soucoupe volante', 'undercover': 'Vaisseau spatial'},
  {'civil': 'Sabre laser', 'undercover': 'Épée enchantée'},
  {'civil': 'Bouclier', 'undercover': 'Armure'},
  {'civil': 'Casque', 'undercover': 'Masque'},
  {'civil': 'Invisibilité', 'undercover': 'Télépathie'},
  {'civil': 'Voler', 'undercover': 'Téléportation'},
  {'civil': 'Super force', 'undercover': 'Invulnérabilité'},
  {'civil': 'Malédiction', 'undercover': 'Enchantement'},
  {'civil': 'Prophétie', 'undercover': 'Légende'},
  {'civil': 'Mythologie', 'undercover': 'Folklore'},
  {'civil': 'Génie', 'undercover': 'Djinn'},
  {'civil': 'Tapis volant', 'undercover': 'Balai magique'},
  {'civil': 'Pierre philosophale', 'undercover': 'Cristal magique'},
  {'civil': 'Portail', 'undercover': 'Vortex'},
  {'civil': 'Apocalypse', 'undercover': 'Cataclysme'},
  // --- Objets du Quotidien & High-Tech (501 à 550) ---
  {'civil': 'Clé USB', 'undercover': 'Disque dur'},
  {'civil': 'Chargeur', 'undercover': 'Batterie externe'},
  {'civil': 'Câble', 'undercover': 'Rallonge'},
  {'civil': 'Prise', 'undercover': 'Multiprise'},
  {'civil': 'Pile', 'undercover': 'Accumulateur'},
  {'civil': 'Imprimante', 'undercover': 'Scanner'},
  {'civil': 'Photocopieuse', 'undercover': 'Fax'},
  {'civil': 'Routeur', 'undercover': 'Modem'},
  {'civil': 'Clavier', 'undercover': 'Pavé numérique'},
  {'civil': 'Souris', 'undercover': 'Trackpad'},
  {'civil': 'Webcam', 'undercover': 'Caméra'},
  {'civil': 'Appareil photo', 'undercover': 'Céscope'},
  {'civil': 'Objectif', 'undercover': 'Zoom'},
  {'civil': 'Microphone', 'undercover': 'Dictaphone'},
  {'civil': 'Lecteur DVD', 'undercover': 'Lecteur Blu-ray'},
  {'civil': 'Cassette', 'undercover': 'Disque vinyl'},
  {'civil': 'Télécommande', 'undercover': 'Manette'},
  {'civil': 'Puce', 'undercover': 'Carte SIM'},
  {'civil': 'Carte mémoire', 'undercover': 'Carte SD'},
  {'civil': 'Clef', 'undercover': 'Serrure connectée'},
  {'civil': 'Stylo bille', 'undercover': 'Stylo plume'},
  {'civil': 'Feutre', 'undercover': 'Surligneur'},
  {'civil': 'Craie', 'undercover': 'Fusain'},
  {'civil': 'Ardoise', 'undercover': 'Tableau noir'},
  {'civil': 'Pinceau', 'undercover': 'Spatule'},
  {'civil': 'Ciseau', 'undercover': 'Cutter'},
  {'civil': 'Punaise', 'undercover': 'Trombone'},
  {'civil': 'Agrafeuse', 'undercover': 'Perforatrice'},
  {'civil': 'Pochette', 'undercover': 'Chemise cartonné'},
  {'civil': 'Classeur', 'undercover': 'Registre'},
  {'civil': 'Calculatrice', 'undercover': 'Abaque'},
  {'civil': 'Compas', 'undercover': 'Rapporteur'},
  {'civil': 'Loupe', 'undercover': 'Microscope'},
  {'civil': 'Télescope', 'undercover': 'Jumelles'},
  {'civil': 'Thermomètre', 'undercover': 'Baromètre'},
  {'civil': 'Balance', 'undercover': 'Pèse-personne'},
  {'civil': 'Chronomètre', 'undercover': 'Sablier'},
  {'civil': 'Minuteure', 'undercover': 'Réveil'},
  {'civil': 'Lampe de poche', 'undercover': 'Projecteur'},
  {'civil': 'Briquet', 'undercover': 'Allumette'},
  {'civil': 'Cendrier', 'undercover': 'Pipe'},
  {'civil': 'Gourde', 'undercover': 'Thermos'},
  {'civil': 'Biberon', 'undercover': 'Tétine'},
  {'civil': 'Poussette', 'undercover': 'Launderette'},
  {'civil': 'Berceau', 'undercover': 'Couffin'},
  {'civil': 'Parasol', 'undercover': 'Parapluie'},
  {'civil': 'Eventail', 'undercover': 'Ventilateur'},
  {'civil': 'Valise', 'undercover': 'Sac de voyage'},
  {'civil': 'Sacoche', 'undercover': 'Besace'},
  {'civil': 'Cartable', 'undercover': 'Sac à dos'},

  // --- Sports & Jeux (551 à 600) ---
  {'civil': 'Ballon', 'undercover': 'Balle'},
  {'civil': 'Filet', 'undercover': 'Ligne'},
  {'civil': 'Raquette', 'undercover': 'Crosse'},
  {'civil': 'Putter', 'undercover': 'Club de golf'},
  {'civil': 'Batte', 'undercover': 'Masse'},
  {'civil': 'Gant de boxe', 'undercover': 'Muffle'},
  {'civil': 'Sifflet', 'undercover': 'Chronomètre'},
  {'civil': 'Maillot', 'undercover': 'Chasuble'},
  {'civil': 'Crampons', 'undercover': 'Baskets'},
  {'civil': 'Protège-tibia', 'undercover': 'Genouillère'},
  {'civil': 'Casque', 'undercover': 'Masque'},
  {'civil': 'Tapis de sol', 'undercover': 'Matelas'},
  {'civil': 'Haltère', 'undercover': 'Poids'},
  {'civil': 'Corde à sauter', 'undercover': 'Élastique'},
  {'civil': 'Trampoline', 'undercover': 'Balançoire'},
  {'civil': 'Toboggan', 'undercover': 'Manège'},
  {'civil': 'Skate', 'undercover': 'Longboard'},
  {'civil': 'Trottinette', 'undercover': 'Draisienne'},
  {'civil': 'Kayak', 'undercover': 'Canoë'},
  {'civil': 'Pédalo', 'undercover': 'Paddle'},
  {'civil': 'Planche de surf', 'undercover': 'Bodyboard'},
  {'civil': 'Parachute', 'undercover': 'Parapente'},
  {'civil': 'Deltaplane', 'undercover': 'ULM'},
  {'civil': 'Montgolfière', 'undercover': 'Dirigeable'},
  {'civil': 'Pétanque', 'undercover': 'Bowling'},
  {'civil': 'Billard', 'undercover': 'Snooker'},
  {'civil': 'Baby-foot', 'undercover': 'Air hockey'},
  {'civil': 'Fléchette', 'undercover': 'Cible'},
  {'civil': 'Cerf-volant', 'undercover': 'Frisbee'},
  {'civil': 'Yoyo', 'undercover': 'Diabolo'},
  {'civil': 'Rubik\'s Cube', 'undercover': 'Casse-tête'},
  {'civil': 'Domino', 'undercover': 'Mahjong'},
  {'civil': 'Labyrinthe', 'undercover': 'Casse-tête'},
  {'civil': 'Toupies', 'undercover': 'Billes'},
  {'civil': 'Dés', 'undercover': 'Jetons'},
  {'civil': 'Cartes', 'undercover': 'Tarot'},
  {'civil': 'Croupier', 'undercover': 'Arbitre'},
  {'civil': 'Podium', 'undercover': 'Médaille'},
  {'civil': 'Trophée', 'undercover': 'Coupe'},
  {'civil': 'Championship', 'undercover': 'Tournoi'},
  {'civil': 'Match', 'undercover': 'Entraînement'},
  {'civil': 'Gagnant', 'undercover': 'Champion'},
  {'civil': 'Perdant', 'undercover': 'Finaliste'},
  {'civil': 'Supporter', 'undercover': 'Ultra'},
  {'civil': 'Stade', 'undercover': 'Arène'},
  {'civil': 'Gymnase', 'undercover': 'Salle de sport'},
  {'civil': 'Vestiaire', 'undercover': 'Douche'},
  {'civil': 'Ring', 'undercover': 'Tatami'},
  {'civil': 'Piste', 'undercover': 'Circuit'},
  {'civil': 'Piscine olympique', 'undercover': 'Bassin'},

  // --- Aliments, Cuisine & Boissons (601 à 650) ---
  {'civil': 'Limonade', 'undercover': 'Diabolo'},
  {'civil': 'Sirop', 'undercover': 'Nectar'},
  {'civil': 'Jus de pomme', 'undercover': 'Cidre'},
  {'civil': 'Champagne', 'undercover': 'Prosecco'},
  {'civil': 'Sangria', 'undercover': 'Spritz'},
  {'civil': 'Mojito', 'undercover': 'Caïpirinha'},
  {'civil': 'Margarita', 'undercover': 'Daiquiri'},
  {'civil': 'Espresso', 'undercover': 'Cappuccino'},
  {'civil': 'Chocolat chaud', 'undercover': 'Mochaccino'},
  {'civil': 'Thé vert', 'undercover': 'Thé noir'},
  {'civil': 'Infusion', 'undercover': 'Tisane'},
  {'civil': 'Brioche', 'undercover': 'Bouton de pain'},
  {'civil': 'Biscotte', 'undercover': 'Pain grillé'},
  {'civil': 'Muffin', 'undercover': 'Cupcake'},
  {'civil': 'Brownie', 'undercover': 'Cookie'},
  {'civil': 'Éclair', 'undercover': 'Religieuse'},
  {'civil': 'Mille-feuille', 'undercover': 'Paris-Brest'},
  {'civil': 'Macaron', 'undercover': 'Meringue'},
  {'civil': 'Waffle', 'undercover': 'Crêpe'},
  {'civil': 'Compote', 'undercover': 'Purée'},
  {'civil': 'Confiture', 'undercover': 'Marmelade'},
  {'civil': 'Pâte à tartiner', 'undercover': 'Praliné'},
  {'civil': 'Chocolat au lait', 'undercover': 'Chocolat noir'},
  {'civil': 'Chocolat blanc', 'undercover': 'Pâte d\'amande'},
  {'civil': 'Caramel au beurre salé', 'undercover': 'Nugat'},
  {'civil': 'Chewing-gum', 'undercover': 'Bonbon'},
  {'civil': 'Sucette', 'undercover': 'Esquimau'},
  {'civil': 'Couscous', 'undercover': 'Tajine'},
  {'civil': 'Paëlla', 'undercover': 'Risotto'},
  {'civil': 'Ravioli', 'undercover': 'Tortellini'},
  {'civil': 'Gnocchi', 'undercover': 'Polenta'},
  {'civil': 'Lasagne', 'undercover': 'Hachis parmentier'},
  {'civil': 'Gratin', 'undercover': 'Fondue'},
  {'civil': 'Raclette', 'undercover': 'Tartiflette'},
  {'civil': 'Omelette', 'undercover': 'Œufs brouillés'},
  {'civil': 'Œuf au plat', 'undercover': 'Œuf poché'},
  {'civil': 'Mayonnaise', 'undercover': 'Aioli'},
  {'civil': 'Sauce béarnaise', 'undercover': 'Sauce hollandaise'},
  {'civil': 'Sauce tomate', 'undercover': 'Pesto'},
  {'civil': 'Huile de tournesol', 'undercover': 'Huile de colza'},
  {'civil': 'Vinaigre balsamique', 'undercover': 'Vinaigre de cidre'},
  {'civil': 'Olives vertes', 'undercover': 'Olives noires'},
  {'civil': 'Câpres', 'undercover': 'Cornichons'},
  {'civil': 'Foie gras', 'undercover': 'Pâté'},
  {'civil': 'Terrine', 'undercover': 'Rillettes'},
  {'civil': 'Saucisse', 'undercover': 'Merguez'},
  {'civil': 'Boudin noir', 'undercover': 'Boudin blanc'},
  {'civil': 'Lardons', 'undercover': 'Bacon'},
  {'civil': 'Nuggets', 'undercover': 'Tenders'},
  {'civil': 'Fish and chips', 'undercover': 'Beignet de crevettes'},

  // --- Animaux & Nature (651 à 700) ---
  {'civil': 'Guepard', 'undercover': 'Jaguar'},
  {'civil': 'Puma', 'undercover': 'Lynx'},
  {'civil': 'Hyène', 'undercover': 'Chacal'},
  {'civil': 'Chien sauvage', 'undercover': 'Dingo'},
  {'civil': 'Bison', 'undercover': 'Buffule'},
  {'civil': 'Antilope', 'undercover': 'Gazelle'},
  {'civil': 'Renne', 'undercover': 'Élan'},
  {'civil': 'Cerf', 'undercover': 'Chevreuil'},
  {'civil': 'Lama', 'undercover': 'Alpaga'},
  {'civil': 'Chameau', 'undercover': 'Dromadaire'},
  {'civil': 'Oryctérope', 'undercover': 'Pangolin'},
  {'civil': 'Hérisson', 'undercover': 'Porc-épic'},
  {'civil': 'Taupe', 'undercover': 'Musaraigne'},
  {'civil': 'Loutre', 'undercover': 'Castor'},
  {'civil': 'Phoque', 'undercover': 'Otaries'},
  {'civil': 'Morse', 'undercover': 'Manatee'},
  {'civil': 'Manchot', 'undercover': 'Pingouin'},
  {'civil': 'Pélican', 'undercover': 'Cormoran'},
  {'civil': 'Mouette', 'undercover': 'Goéland'},
  {'civil': 'Héron', 'undercover': 'Cogne'},
  {'civil': 'Colibri', 'undercover': 'Martinet'},
  {'civil': 'Pic-vert', 'undercover': 'Toucan'},
  {'civil': 'Perroquet', 'undercover': 'Cacatoès'},
  {'civil': 'Rospignol', 'undercover': 'Rouge-gorge'},
  {'civil': 'Corbeau', 'undercover': 'Corneille'},
  {'civil': 'Pie', 'undercover': 'Geai'},
  {'civil': 'Autruche', 'undercover': 'Émeu'},
  {'civil': 'Cobra', 'undercover': 'Vipère'},
  {'civil': 'Python', 'undercover': 'Boa'},
  {'civil': 'Anakonda', 'undercover': 'Mamba'},
  {'civil': 'Caméléon', 'undercover': 'Gecko'},
  {'civil': 'Salamandre', 'undercover': 'Triton'},
  {'civil': 'Trilobite', 'undercover': 'Ammonite'},
  {'civil': 'Tyrannosaure', 'undercover': 'Vélociraptor'},
  {'civil': 'Tricératops', 'undercover': 'Stégosaure'},
  {'civil': 'Diplodocus', 'undercover': 'Brachiosaure'},
  {'civil': 'Ptérodate', 'undercover': 'Ptéranodon'},
  {'civil': 'Scorpion', 'undercover': 'Tarentule'},
  {'civil': 'Mante religieuse', 'undercover': 'Sauterelle'},
  {'civil': 'Cigale', 'undercover': 'Grillon'},
  {'civil': 'Coccinelle', 'undercover': 'Scarabée'},
  {'civil': 'Luciole', 'undercover': 'Vers luisant'},
  {'civil': 'Bousier', 'undercover': 'Hanneton'},
  {'civil': 'Moustique', 'undercover': 'Taon'},
  {'civil': 'Chenille', 'undercover': 'Larve'},
  {'civil': 'Escargot', 'undercover': 'Limace'},
  {'civil': 'Anémone', 'undercover': 'Coral'},
  {'civil': 'Méduse', 'undercover': 'Oursin'},
  {'civil': 'Étoile de mer', 'undercover': 'Concombre de mer'},
  {'civil': 'Homard', 'undercover': 'Langouste'},

  // --- Culture, Médias & Divertissement (701 à 750) ---
  {'civil': 'Netflix', 'undercover': 'Amazon Prime'},
  {'civil': 'Disney+', 'undercover': 'HBO Max'},
  {'civil': 'YouTube', 'undercover': 'Twitch'},
  {'civil': 'TikTok', 'undercover': 'Instagram Reels'},
  {'civil': 'Spotify', 'undercover': 'Deezer'},
  {'civil': 'Apple Music', 'undercover': 'Tidal'},
  {'civil': 'Facebook', 'undercover': 'Twitter (X)'},
  {'civil': 'Snapchat', 'undercover': 'BeReal'},
  {'civil': 'WhatsApp', 'undercover': 'Telegram'},
  {'civil': 'Messenger', 'undercover': 'Signal'},
  {'civil': 'LinkedIn', 'undercover': 'Viadeo'},
  {'civil': 'Reddit', 'undercover': 'Discord'},
  {'civil': 'Wikipedia', 'undercover': 'Encarta'},
  {'civil': 'Google', 'undercover': 'Bing'},
  {'civil': 'Yahoo', 'undercover': 'DuckDuckGo'},
  {'civil': 'Amazon', 'undercover': 'eBay'},
  {'civil': 'AliExpress', 'undercover': 'Temu'},
  {'civil': 'Vinted', 'undercover': 'Leboncoin'},
  {'civil': 'Uber Eats', 'undercover': 'Deliveroo'},
  {'civil': 'Waze', 'undercover': 'Google Maps'},
  {'civil': 'Shazam', 'undercover': 'SoundCloud'},
  {'civil': 'Duolingo', 'undercover': 'Babbel'},
  {'civil': 'Tinder', 'undercover': 'Bumble'},
  {'civil': 'Hinge', 'undercover': 'Happn'},
  {'civil': 'Canal+', 'undercover': 'TF1'},
  {'civil': 'BFMTV', 'undercover': 'CNews'},
  {'civil': 'France Télévisions', 'undercover': 'ARTE'},
  {'civil': 'Radio', 'undercover': 'Podcast'},
  {'civil': 'Journal', 'undercover': 'Magazine'},
  {'civil': 'Gazette', 'undercover': 'Revue'},
  {'civil': 'Roman policier', 'undercover': 'Thriller'},
  {'civil': 'Science-fiction', 'undercover': 'Heroic Fantasy'},
  {'civil': 'Comédie', 'undercover': 'Parodie'},
  {'civil': 'Drame', 'undercover': 'Tragédie'},
  {'civil': 'Choregraphie', 'undercover': 'Ballet'},
  {'civil': 'Opéra', 'undercover': 'Comédie musicale'},
  {'civil': 'Cirque', 'undercover': 'Cabaret'},
  {'civil': 'Stand-up', 'undercover': 'One-man-show'},
  {'civil': 'Théâtre de boulevard', 'undercover': 'Improvisation'},
  {'civil': 'Marionnette', 'undercover': 'Ventriloque'},
  {'civil': 'Festival', 'undercover': 'Salon'},
  {'civil': 'Exposition', 'undercover': 'Vente aux enchères'},
  {'civil': 'Galerie d\'art', 'undercover': 'Atelier'},
  {'civil': 'Fresco', 'undercover': 'Graffiti'},
  {'civil': 'Symphonie', 'undercover': 'Concerto'},
  {'civil': 'Partition', 'undercover': 'Solfège'},
  {'civil': 'Chef d\'orchestre', 'undercover': 'Compositeur'},
  {'civil': 'Soprano', 'undercover': 'Tenor'},
  {'civil': 'Chorale', 'undercover': 'Troupe'},
  {'civil': 'Coulisses', 'undercover': 'Scène'},
  // --- Lieux, Bâtiments & Environnement (751 à 800) ---
  {'civil': 'Gratte-ciel', 'undercover': 'Tour'},
  {'civil': 'Immeuble', 'undercover': 'Résidence'},
  {'civil': 'Villa', 'undercover': 'Manoir'},
  {'civil': 'Cabane', 'undercover': 'Chalet'},
  {'civil': 'Tente', 'undercover': 'Yourte'},
  {'civil': 'Igloo', 'undercover': 'Grotte'},
  {'civil': 'Ferme', 'undercover': 'Ranch'},
  {'civil': 'Moulins', 'undercover': 'Éolienne'},
  {'civil': 'Phare', 'undercover': 'Balise'},
  {'civil': 'Port', 'undercover': 'Marina'},
  {'civil': 'Aérodrome', 'undercover': 'Héliport'},
  {'civil': 'Péage', 'undercover': 'Borne'},
  {'civil': 'Parking', 'undercover': 'Garages'},
  {'civil': 'Carrefour', 'undercover': 'Rond-point'},
  {'civil': 'Autoroute', 'undercover': 'Nationale'},
  {'civil': 'Ruelle', 'undercover': 'Impasse'},
  {'civil': 'Trottoir', 'undercover': 'Chaussée'},
  {'civil': 'Passage piéton', 'undercover': 'Feu rouge'},
  {'civil': 'Banc', 'undercover': 'Transat'},
  {'civil': 'Fontaine', 'undercover': 'Bassin'},
  {'civil': 'Statue', 'undercover': 'Buste'},
  {'civil': 'Mémorial', 'undercover': 'Monument'},
  {'civil': 'Mairie', 'undercover': 'Préfecture'},
  {'civil': 'Ambassade', 'undercover': 'Consulat'},
  {'civil': 'Palais de justice', 'undercover': 'Tribunal'},
  {'civil': 'Caserne', 'undercover': 'Camp militaire'},
  {'civil': 'Chantier', 'undercover': 'Mine'},
  {'civil': 'Usine', 'undercover': 'Raffinerie'},
  {'civil': 'Centrale nucléaire', 'undercover': 'Barra ge'},
  {'civil': 'Boulangerie', 'undercover': 'Pâtisserie'},
  {'civil': 'Boucherie', 'undercover': 'Poissonnerie'},
  {'civil': 'Épicerie', 'undercover': 'Primeur'},
  {'civil': 'Librairie', 'undercover': 'Bibliothèque'},
  {'civil': 'Fleuriste', 'undercover': 'Pépinière'},
  {'civil': 'Pharmacie', 'undercover': 'Parapharmacie'},
  {'civil': 'Coiffeur', 'undercover': 'Barbier'},
  {'civil': 'Institut de beauté', 'undercover': 'Spa'},
  {'civil': 'Pressing', 'undercover': 'Laverie'},
  {'civil': 'Bijouterie', 'undercover': 'Horlogerie'},
  {'civil': 'Chocolaterie', 'undercover': 'Confiserie'},
  {'civil': 'Cave à vin', 'undercover': 'Brasserie'},
  {'civil': 'Fast-food', 'undercover': 'Food-truck'},
  {'civil': 'Self-service', 'undercover': 'Cantine'},
  {'civil': 'Auberge', 'undercover': 'Gîte'},
  {'civil': 'Camping', 'undercover': 'Bungalow'},
  {'civil': 'Refuge', 'undercover': 'Bivouac'},
  {'civil': 'Parc national', 'undercover': 'Réserve naturelle'},
  {'civil': 'Jardin botanique', 'undercover': 'Serre'},
  {'civil': 'Labyrinthe végétal', 'undercover': 'Potager'},
  {'civil': 'Verger', 'undercover': 'Vignoble'},

  // --- Métiers, Statuts & Personnages (801 à 850) ---
  {'civil': 'Boulanger', 'undercover': 'Pâtissier'},
  {'civil': 'Cuisinier', 'undercover': 'Chef'},
  {'civil': 'Plombier', 'undercover': 'Chauffagiste'},
  {'civil': 'Électricien', 'undercover': 'Électronicien'},
  {'civil': 'Maçon', 'undercover': 'Charpentier'},
  {'civil': 'Peintre', 'undercover': 'Décorateur'},
  {'civil': 'Menuisier', 'undercover': 'Ébéniste'},
  {'civil': 'Serrurier', 'undercover': 'Horloger'},
  {'civil': 'Cordonnier', 'undercover': 'Couturier'},
  {'civil': 'Tailleur', 'undercover': 'Styliste'},
  {'civil': 'Mannequin', 'undercover': 'Influenceur'},
  {'civil': 'Coiffeur', 'undercover': 'Visagiste'},
  {'civil': 'Esthéticienne', 'undercover': 'Masseuse'},
  {'civil': 'Boucher', 'undercover': 'Charcutier'},
  {'civil': 'Poissonneuse', 'undercover': 'Écailler'},
  {'civil': 'Fleuriste', 'undercover': 'Horticulteur'},
  {'civil': 'Vétérinaire', 'undercover': 'Zoologiste'},
  {'civil': 'Médecin', 'undercover': 'Généraliste'},
  {'civil': 'Dentiste', 'undercover': 'Orthodontiste'},
  {'civil': 'Chirurgien', 'undercover': 'Anesthésiste'},
  {'civil': 'Pédiatre', 'undercover': 'Pédopsychiatre'},
  {'civil': 'Psychologue', 'undercover': 'Psychiatre'},
  {'civil': 'Infirmier', 'undercover': 'Aide-soignant'},
  {'civil': 'Kinésithérapeute', 'undercover': 'Ostéopathe'},
  {'civil': 'Opticien', 'undercover': 'Ophtalmologue'},
  {'civil': 'Pharmacien', 'undercover': 'Biologiste'},
  {'civil': 'Professeur', 'undercover': 'Formateur'},
  {'civil': 'Chercheur', 'undercover': 'Scientifique'},
  {'civil': 'Avocat', 'undercover': 'Notaire'},
  {'civil': 'Juge', 'undercover': 'Procureur'},
  {'civil': 'Huissier', 'undercover': 'Expert'},
  {'civil': 'Policier', 'undercover': 'Détective'},
  {'civil': 'Agent secret', 'undercover': 'Espion'},
  {'civil': 'Garde du corps', 'undercover': 'Vigile'},
  {'civil': 'Pompier', 'undercover': 'Secouriste'},
  {'civil': 'Militaire', 'undercover': 'Soldat'},
  {'civil': 'Pilote', 'undercover': 'Co-pilote'},
  {'civil': 'Steward', 'undercover': 'Hôtesse de l\'air'},
  {'civil': 'Chauffeur', 'undercover': 'Conducteur'},
  {'civil': 'Marin', 'undercover': 'Matelot'},
  {'civil': 'Astronaute', 'undercover': 'Spationaute'},
  {'civil': 'Journaliste', 'undercover': 'Reporter'},
  {'civil': 'Présentateur', 'undercover': 'Animateur'},
  {'civil': 'Photographe', 'undercover': 'Cameraman'},
  {'civil': 'Comédien', 'undercover': 'Acteur'},
  {'civil': 'Metteur en scène', 'undercover': 'Producteur'},
  {'civil': 'Écrivain', 'undercover': 'Romancier'},
  {'civil': 'Poète', 'undercover': 'Parolier'},
  {'civil': 'Dessinateur', 'undercover': 'Illustrateur'},
  {'civil': 'Sculpteur', 'undercover': 'Graveur'},

  // --- Science, Espace & Matières (851 à 900) ---
  {'civil': 'Atome', 'undercover': 'Molécule'},
  {'civil': 'Électron', 'undercover': 'Proton'},
  {'civil': 'Bactérie', 'undercover': 'Virus'},
  {'civil': 'Microbe', 'undercover': 'Parasite'},
  {'civil': 'Cellule', 'undercover': 'Tissu'},
  {'civil': 'ADN', 'undercover': 'Gène'},
  {'civil': 'Fer', 'undercover': 'Acier'},
  {'civil': 'Cuivre', 'undercover': 'Bronze'},
  {'civil': 'Or', 'undercover': 'Argent'},
  {'civil': 'Platine', 'undercover': 'Titane'},
  {'civil': 'Diamant', 'undercover': 'Rubis'},
  {'civil': 'Émeraude', 'undercover': 'Saphir'},
  {'civil': 'Cristal', 'undercover': 'Verre'},
  {'civil': 'Marbre', 'undercover': 'Granite'},
  {'civil': 'Argile', 'undercover': 'Céramique'},
  {'civil': 'Plastique', 'undercover': 'Caoutchouc'},
  {'civil': 'Coton', 'undercover': 'Laine'},
  {'civil': 'Soie', 'undercover': 'Satin'},
  {'civil': 'Cuir', 'undercover': 'Daim'},
  {'civil': 'Papier', 'undercover': 'Carton'},
  {'civil': 'Gravité', 'undercover': 'Apesanteur'},
  {'civil': 'Magnétisme', 'undercover': 'Électricité'},
  {'civil': 'Lumière', 'undercover': 'Laser'},
  {'civil': 'Infrarouge', 'undercover': 'Ultraviolet'},
  {'civil': 'Rayon X', 'undercover': 'Radioactivité'},
  {'civil': 'Énergie solaire', 'undercover': 'Énergie éolienne'},
  {'civil': 'Télescope', 'undercover': 'Microscope'},
  {'civil': 'Laboratoire', 'undercover': 'Burette'},
  {'civil': 'Éprouvette', 'undercover': 'Pipette'},
  {'civil': 'Lentille', 'undercover': 'Prisme'},
  {'civil': 'Planète', 'undercover': 'Exoplanète'},
  {'civil': 'Astéroïde', 'undercover': 'Météorite'},
  {'civil': 'Comète', 'undercover': 'Étoile filante'},
  {'civil': 'Galaxie', 'undercover': 'Nébuleuse'},
  {'civil': 'Supernova', 'undercover': 'Trou noir'},
  {'civil': 'Fusee', 'undercover': 'Navette spetiale'},
  {'civil': 'Satellite', 'undercover': 'Sonde'},
  {'civil': 'Rover', 'undercover': 'Robot spatial'},
  {'civil': 'Station spatiale', 'undercover': 'Base lunaire'},
  {'civil': 'Éclipse solaire', 'undercover': 'Éclipse lunaire'},
  {'civil': 'Aurore boréale', 'undercover': 'Arc-en-ciel'},
  {'civil': 'Volcan', 'undercover': 'Magma'},
  {'civil': 'Séisme', 'undercover': 'Tsunami'},
  {'civil': 'Tornade', 'undercover': 'Ouragan'},
  {'civil': 'Cyclone', 'undercover': 'Typhon'},
  {'civil': 'Avalanche', 'undercover': 'Glissement de terrain'},
  {'civil': 'Canicule', 'undercover': 'Sécheresse'},
  {'civil': 'Inondation', 'undercover': 'Crue'},
  {'civil': 'Brouillard', 'undercover': 'Smog'},
  {'civil': 'Givre', 'undercover': 'Grêle'},

  // --- Objets Divers, Événements & Mixte (901 à 1000) ---
  {'civil': 'Anniversaire', 'undercover': 'Jubilé'},
  {'civil': 'Mariage', 'undercover': 'Fiançailles'},
  {'civil': 'Baptême', 'undercover': 'Communion'},
  {'civil': 'Carnaval', 'undercover': 'Mardi Gras'},
  {'civil': 'Halloween', 'undercover': 'Toussaint'},
  {'civil': 'Noël', 'undercover': 'Réveillon'},
  {'civil': 'Pâques', 'undercover': 'Pentecôte'},
  {'civil': 'Fête nationale', 'undercover': 'Défilé'},
  {'civil': 'Feu d\'artifice', 'undercover': 'Pétard'},
  {'civil': 'Cadeau', 'undercover': 'Offrande'},
  {'civil': 'Gâteau', 'undercover': 'Pièce montée'},
  {'civil': 'Bougie', 'undercover': 'Étincelle'},
  {'civil': 'Confetti', 'undercover': 'Serpentin'},
  {'civil': 'Ballon de baudruche', 'undercover': 'Lanterne'},
  {'civil': 'Masque', 'undercover': 'Loup'},
  {'civil': 'Déguisement', 'undercover': 'Costume'},
  {'civil': 'Bal costumé', 'undercover': 'Masquerade'},
  {'civil': 'Tombola', 'undercover': 'Loterie'},
  {'civil': 'Bingo', 'undercover': 'Loto'},
  {'civil': 'Billet', 'undercover': 'Ticket'},
  {'civil': 'Invitation', 'undercover': 'Faire-part'},
  {'civil': 'Enveloppe', 'undercover': 'Lettre'},
  {'civil': 'Timbre', 'undercover': 'Tampon'},
  {'civil': 'Colis', 'undercover': 'Paquet'},
  {'civil': 'Carton', 'undercover': 'Boîte'},
  {'civil': 'Sachet', 'undercover': 'Pochette'},
  {'civil': 'Bouteille', 'undercover': 'Flacon'},
  {'civil': 'Canette', 'undercover': 'Brique'},
  {'civil': 'Bocal', 'undercover': 'Conserve'},
  {'civil': 'Bouchon', 'undercover': 'Capsule'},
  {'civil': 'Décapsuleur', 'undercover': 'Tire-bouchon'},
  {'civil': 'Ouvre-boîte', 'undercover': 'Couteau suisse'},
  {'civil': 'Briquet', 'undercover': 'Allume-gaz'},
  {'civil': 'Cendrier', 'undercover': 'Pipe'},
  {'civil': 'Cigarette', 'undercover': 'Cigare'},
  {'civil': 'Vapoteuse', 'undercover': 'Chicha'},
  {'civil': 'Valise', 'undercover': 'Malle'},
  {'civil': 'Cadenas', 'undercover': 'Antivol'},
  {'civil': 'Clé', 'undercover': 'Pass'},
  {'civil': 'Sifflet', 'undercover': 'Sirène'},
  {'civil': 'Drapeau', 'undercover': 'Fanion'},
  {'civil': 'Pancarte', 'undercover': 'Panneau'},
  {'civil': 'Affiche', 'undercover': 'Poster'},
  {'civil': 'Cadre', 'undercover': 'Tableau'},
  {'civil': 'Statue', 'undercover': 'Figurine'},
  {'civil': 'Peluche', 'undercover': 'Doudou'},
  {'civil': 'Marionnette', 'undercover': 'Mannequin'},
  {'civil': 'Squelette', 'undercover': 'Moulage'},
  {'civil': 'Trophée', 'undercover': 'Médaille'},
  {'civil': 'Couronne', 'undercover': 'Diadème'},
  {'civil': 'Sceptre', 'undercover': 'Bâton'},
  {'civil': 'Trône', 'undercover': 'Fauteuil'},
  {'civil': 'Tapis rouge', 'undercover': 'Passerelle'},
  {'civil': 'Projecteur', 'undercover': 'Spot'},
  {'civil': 'Scène', 'undercover': 'Estrade'},
  {'civil': 'Rideau', 'undercover': 'Voilage'},
  {'civil': 'Coulisses', 'undercover': 'Loge'},
  {'civil': 'Caméra', 'undercover': 'Appareil photo'},
  {'civil': 'Objectif', 'undercover': 'Filtre'},
  {'civil': 'Pellicule', 'undercover': 'Carte SD'},
  {'civil': 'Album photo', 'undercover': 'Cadre numérique'},
  {'civil': 'Journée', 'undercover': 'Semaine'},
  {'civil': 'Mois', 'undercover': 'Année'},
  {'civil': 'Saison', 'undercover': 'Trimestre'},
  {'civil': 'Siècle', 'undercover': 'Millénaire'},
  {'civil': 'Hier', 'undercover': 'Aujourd\'hui'},
  {'civil': 'Demain', 'undercover': 'Futur'},
  {'civil': 'Matin', 'undercover': 'Aurore'},
  {'civil': 'Midi', 'undercover': 'Aprem'},
  {'civil': 'Soir', 'undercover': 'Crépuscule'},
  {'civil': 'Nuit', 'undercover': 'Minuit'},
  {'civil': 'Aube', 'undercover': 'Aurore'},
  {'civil': 'Chaleur', 'undercover': 'Canicule'},
  {'civil': 'Froid', 'undercover': 'Gelade'},
  {'civil': 'Vent', 'undercover': 'Bise'},
  {'civil': 'Brouillard', 'undercover': 'Brume'},
  {'civil': 'Rosée', 'undercover': 'Givre'},
  {'civil': 'Temps', 'undercover': 'Météo'},
  {'civil': 'Climat', 'undercover': 'Saison'},
  {'civil': 'Ombre', 'undercover': 'Pénombre'},
  {'civil': 'Soleil', 'undercover': 'Rayon'},
  {'civil': 'Lumière', 'undercover': 'Clarté'},
  {'civil': 'Éclair', 'undercover': 'Foudre'},
  {'civil': 'Tonnerre', 'undercover': 'Fracas'},
  {'civil': 'Goutte', 'undercover': 'Averse'},
  {'civil': 'Flocon', 'undercover': 'Bise'},
  {'civil': 'Glaçon', 'undercover': 'Sorbet'},
  {'civil': 'Vague', 'undercover': 'Houle'},
  {'civil': 'Marée haute', 'undercover': 'Marée basse'},
  {'civil': 'Écume', 'undercover': 'Mousse'},
  {'civil': 'Sable', 'undercover': 'Gravier'},
  {'civil': 'Galet', 'undercover': 'Rocher'},
  {'civil': 'Falaise', 'undercover': 'Récif'},
  {'civil': 'Île', 'undercover': 'Isolat'},
  {'civil': 'Fôret', 'undercover': 'Bois'},
  {'civil': 'Champs', 'undercover': 'Prairie'},
  {'civil': 'Jardin', 'undercover': 'Parc'},
  {'civil': 'Fleur', 'undercover': 'Pétale'},
  {'civil': 'Arbre', 'undercover': 'Arbuste'},
  {'civil': 'Feuille', 'undercover': 'Branche'},
];

// Fonction utilitaire globale pour générer une partie
List<UndercoverPlayer> generateGamePlayers(List<String> playerNames, int undercoverCount) {
  List<UndercoverPlayer> gamePlayers = playerNames.map((name) => UndercoverPlayer(name: name)).toList();
  gamePlayers.shuffle();

  final randomPair = wordPairs[Random().nextInt(wordPairs.length)];

  for (int i = 0; i < gamePlayers.length; i++) {
    if (i < undercoverCount) {
      gamePlayers[i].role = 'Undercover';
      gamePlayers[i].secretWord = randomPair['undercover']!;
    } else {
      gamePlayers[i].role = 'Civil';
      gamePlayers[i].secretWord = randomPair['civil']!;
    }
  }

  gamePlayers.shuffle();
  return gamePlayers;
}

// ==========================================
// 2. ÉCRAN DE CONFIGURATION DES JOUEURS
// ==========================================
class UndercoverSetupScreen extends StatefulWidget {
  final List<String>? initialPlayers;
  const UndercoverSetupScreen({super.key, this.initialPlayers});

  @override
  State<UndercoverSetupScreen> createState() => _UndercoverSetupScreenState();
}

class _UndercoverSetupScreenState extends State<UndercoverSetupScreen> {
  late List<String> _players;
  final TextEditingController _controller = TextEditingController();
  int _undercoverCount = 1;

  @override
  void initState() {
    super.initState();
    _players = widget.initialPlayers != null ? List.from(widget.initialPlayers!) : [];
  }

  void _addPlayer() {
    if (_controller.text.trim().isNotEmpty) {
      setState(() {
        _players.add(_controller.text.trim());
        _controller.clear();
      });
    }
  }

  void _startGame() {
    if (_players.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Il faut au moins 3 joueurs pour jouer à Undercover !'),
          backgroundColor: Color(0xFFFF2A75),
        ),
      );
      return;
    }

    if (_undercoverCount >= _players.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Il doit y avoir au moins autant de Civils que d\'Undercovers !'),
          backgroundColor: Color(0xFFFF2A75),
        ),
      );
      return;
    }

    List<UndercoverPlayer> gamePlayers = generateGamePlayers(_players, _undercoverCount);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UndercoverRevealScreen(
          players: gamePlayers,
          originalPlayerNames: _players,
          undercoverCount: _undercoverCount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text('🕵️ Setup Undercover', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // CHAMP DE SAISIE JOUEUR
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
            const SizedBox(height: 16),

            // CHOIX DU NOMBRE D'IMPOSTEURS (UNDERCOVERS)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Nombre d\'imposteurs :',
                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  Row(
                    children: [1, 2, 3].map((count) {
                      final isSelected = _undercoverCount == count;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _undercoverCount = count;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFFF2A75) : Colors.white.withValues(alpha: 0.08),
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
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Text(
              'JOUEURS INSCRITS (${_players.length})',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _players.isEmpty
                  ? Center(
                      child: Text(
                        'Ajoutez au moins 3 joueurs',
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
                            title: Text(
                              _players[index],
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, color: Color(0xFFFF2A75)),
                              onPressed: () {
                                setState(() {
                                  _players.removeAt(index);
                                });
                              },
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
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _startGame,
                child: const Text(
                  'DISTRIBUER LES RÔLES 🎲',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                    fontWeight: FontWeight.w900,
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

// ==========================================
// 3. ÉCRAN DE RÉVÉLATION SECRÈTE (SWIPE + BOUTON)
// ==========================================
class UndercoverRevealScreen extends StatefulWidget {
  final List<UndercoverPlayer> players;
  final List<String> originalPlayerNames;
  final int undercoverCount;

  const UndercoverRevealScreen({
    super.key,
    required this.players,
    required this.originalPlayerNames,
    required this.undercoverCount,
  });

  @override
  State<UndercoverRevealScreen> createState() => _UndercoverRevealScreenState();
}

class _UndercoverRevealScreenState extends State<UndercoverRevealScreen> {
  int _currentPlayerIndex = 0;
  bool _isWordRevealed = false;

  void _nextPlayer() {
    setState(() {
      _isWordRevealed = false;
      if (_currentPlayerIndex < widget.players.length - 1) {
        _currentPlayerIndex++;
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => UndercoverGameBoard(
              players: widget.players,
              originalPlayerNames: widget.originalPlayerNames,
              undercoverCount: widget.undercoverCount,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentPlayer = widget.players[_currentPlayerIndex];
    final bool isLastPlayer = _currentPlayerIndex == widget.players.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text('Distribution des Rôles', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Text(
              'JOUEUR ${_currentPlayerIndex + 1} SUR ${widget.players.length}',
              style: const TextStyle(
                color: Color(0xFF00F0FF),
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 20),

            // CARTE AMOVIBLE / SWIPEABLE
            Expanded(
              child: Dismissible(
                key: UniqueKey(),
                direction: DismissDirection.horizontal,
                onDismissed: (_) {
                  // Swipe réinitialise ou montre le mot
                  setState(() {
                    _isWordRevealed = !_isWordRevealed;
                  });
                },
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _isWordRevealed = !_isWordRevealed;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: _isWordRevealed ? const Color(0xFF13102B) : const Color(0xFF00F0FF).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: const Color(0xFF00F0FF),
                        width: 2.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00F0FF).withValues(alpha: 0.25),
                          blurRadius: 22,
                          spreadRadius: 2,
                        )
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          currentPlayer.name,
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 30),
                        if (!_isWordRevealed) ...[
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: const Color(0xFF00F0FF).withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.swipe_rounded, size: 44, color: Color(0xFF00F0FF)),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Glisse la carte ou touche-la\npour découvrir ton mot secret !',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white60,
                              fontSize: 15,
                              height: 1.4,
                            ),
                          ),
                        ] else ...[
                          Text(
                            'TON MOT SECRET EST :',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            currentPlayer.secretWord,
                            style: const TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFFF2A75),
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 30),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Garde-le secret et passe le téléphone !',
                              style: TextStyle(color: Colors.white54, fontSize: 13),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // BOUTON JOUEUR SUIVANT / LANCER LE JEU
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isWordRevealed ? const Color(0xFF00F0FF) : Colors.white10,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                onPressed: _isWordRevealed ? _nextPlayer : null,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isLastPlayer ? 'LANCER LE DEBAT 🚀' : 'JOUEUR SUIVANT',
                      style: TextStyle(
                        fontSize: 16,
                        color: _isWordRevealed ? Colors.black : Colors.white24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                    if (!isLastPlayer) ...[
                      const SizedBox(width: 8),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: _isWordRevealed ? Colors.black : Colors.white24,
                        size: 20,
                      ),
                    ]
                  ],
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
// 4. PLATEAU DE JEU (VOTE & ÉLIMINATION)
// ==========================================
class UndercoverGameBoard extends StatefulWidget {
  final List<UndercoverPlayer> players;
  final List<String> originalPlayerNames;
  final int undercoverCount;

  const UndercoverGameBoard({
    super.key,
    required this.players,
    required this.originalPlayerNames,
    required this.undercoverCount,
  });

  @override
  State<UndercoverGameBoard> createState() => _UndercoverGameBoardState();
}

class _UndercoverGameBoardState extends State<UndercoverGameBoard> {
  void _eliminatePlayer(UndercoverPlayer player) {
    if (player.isDead) return;
    setState(() {
      player.isDead = true;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF13102B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text('Élimination de ${player.name}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: Text(
            '${player.name} était un... ${player.role.toUpperCase()} !',
            style: const TextStyle(
              color: Color(0xFF00F0FF),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF2A75),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                _checkGameEnd();
              },
              child: const Text('OK', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _checkGameEnd() {
    int aliveCivils = widget.players.where((p) => !p.isDead && p.role == 'Civil').length;
    int aliveUndercovers = widget.players.where((p) => !p.isDead && p.role == 'Undercover').length;

    if (aliveUndercovers == 0) {
      _showEndGameDialog(
        "🎉 Victoire des Civils !",
        "Les imposteurs ont tous été démasqués !",
      );
    } else if (aliveCivils <= aliveUndercovers) {
      _showEndGameDialog(
        "🕵️ Victoire des Undercovers !",
        "Les imposteurs ont réussi à s'imposer !",
      );
    }
  }

  void _replayGame() {
    List<UndercoverPlayer> newGamePlayers = generateGamePlayers(
      widget.originalPlayerNames,
      widget.undercoverCount,
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => UndercoverRevealScreen(
          players: newGamePlayers,
          originalPlayerNames: widget.originalPlayerNames,
          undercoverCount: widget.undercoverCount,
        ),
      ),
    );
  }

  void _showEndGameDialog(String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF13102B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(title, style: const TextStyle(color: Color(0xFFFFB800), fontSize: 22, fontWeight: FontWeight.bold)),
          content: Text(message, style: const TextStyle(color: Colors.white, fontSize: 16)),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => UndercoverSetupScreen(
                      initialPlayers: widget.originalPlayerNames,
                    ),
                  ),
                );
              },
              child: const Text('Modifier la partie', style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00F0FF),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                _replayGame();
              },
              child: const Text('REJOUER 🔄', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text('Plateau de Vote', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Débattez, puis éliminez un suspect :',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.3,
                ),
                itemCount: widget.players.length,
                itemBuilder: (context, index) {
                  final player = widget.players[index];
                  return InkWell(
                    onTap: () => _eliminatePlayer(player),
                    borderRadius: BorderRadius.circular(20),
                    child: Opacity(
                      opacity: player.isDead ? 0.35 : 1.0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: player.isDead ? Colors.white.withValues(alpha: 0.02) : const Color(0xFF13102B),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: player.isDead ? Colors.grey.withValues(alpha: 0.3) : const Color(0xFF00F0FF).withValues(alpha: 0.6),
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                player.name,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: player.isDead ? Colors.grey : Colors.white,
                                  decoration: player.isDead ? TextDecoration.lineThrough : null,
                                ),
                              ),
                              if (player.isDead) ...[
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF2A75).withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    player.role,
                                    style: const TextStyle(
                                      color: Color(0xFFFF2A75),
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                )
                              ]
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}