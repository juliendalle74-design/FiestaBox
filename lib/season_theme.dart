import 'package:material_ui/material_ui.dart';

enum AppSeason {
  auto,
  noel,
  nouvelAn,
  auroreHivernale,
  sportsHiver,
  nouvelAnChinois,
  saintValentin,
  carnavalMardiGras,
  saintPatrick,
  printempsCerisier,
  paques,
  feteTravail,
  feteMeres,
  fetePeres,
  feteMusique,
  etePlage,
  automneCitrouilles,
  halloweenNuit,
  thanksgiving,
  aventurePirate,
  football,
}

class SeasonConfig {
  final AppSeason season;
  final String name;
  final String badgeText;
  final String icon;
  final String subtitle;
  final String backgroundAsset;
  final String bannerAsset;
  final Color background;
  final Color backgroundBottom;
  final Color surface;
  final Color primary;
  final Color secondary;
  final Color accentText;
  final bool showSnow;
  final bool isPermanentPack;
  final List<String> featuredGameKeys;

  const SeasonConfig({
    required this.season,
    required this.name,
    required this.badgeText,
    required this.icon,
    required this.subtitle,
    required this.backgroundAsset,
    required this.bannerAsset,
    required this.background,
    required this.backgroundBottom,
    required this.surface,
    required this.primary,
    required this.secondary,
    required this.accentText,
    this.showSnow = false,
    this.isPermanentPack = false,
    required this.featuredGameKeys,
  });

  bool get isVipPack => isPermanentPack || badgeText == 'PACK VIP';
}

class SeasonCountdownPill extends StatelessWidget {
  final SeasonConfig season;

  const SeasonCountdownPill({super.key, required this.season});

  @override
  Widget build(BuildContext context) {
    if (season.isVipPack) return const SizedBox.shrink();

    final daysLeft = SeasonManager.daysRemaining(season.season);
    final label = daysLeft == 0 ? 'JOUR J' : 'J-$daysLeft';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: season.primary.withValues(alpha: 0.9),
          width: 1.2,
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: season.primary,
          fontSize: 10.5,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class SeasonManager {
  /// Saisons & fêtes liées au calendrier (gratuit en mode Auto)
  static const List<AppSeason> calendarSeasons = [
    AppSeason.auto,
    AppSeason.noel,
    AppSeason.nouvelAn,
    AppSeason.auroreHivernale,
    AppSeason.sportsHiver,
    AppSeason.nouvelAnChinois,
    AppSeason.saintValentin,
    AppSeason.carnavalMardiGras,
    AppSeason.saintPatrick,
    AppSeason.printempsCerisier,
    AppSeason.paques,
    AppSeason.feteTravail,
    AppSeason.feteMeres,
    AppSeason.fetePeres,
    AppSeason.feteMusique,
    AppSeason.etePlage,
    AppSeason.automneCitrouilles,
    AppSeason.halloweenNuit,
    AppSeason.thanksgiving,
  ];

  /// Packs d'ambiance hors calendrier (réservés aux membres VIP)
  static const List<AppSeason> vipBonusPacks = [
    AppSeason.aventurePirate,
    AppSeason.football,
  ];

  static bool isPermanentSeason(AppSeason season) {
    return season == AppSeason.aventurePirate || season == AppSeason.football;
  }

  static SeasonConfig getSeason(AppSeason selected) {
    if (selected == AppSeason.auto) {
      return getCurrentSeason();
    }
    return _configFor(selected);
  }

  static String jsonKeyForSeason(AppSeason season) {
    switch (season) {
      case AppSeason.auto:
        return jsonKeyForSeason(getCurrentSeason().season);
      case AppSeason.noel:
        return 'noel';
      case AppSeason.nouvelAn:
        return 'nouvel_an';
      case AppSeason.auroreHivernale:
        return 'aurore_hivernale';
      case AppSeason.sportsHiver:
        return 'sports_hiver';
      case AppSeason.nouvelAnChinois:
        return 'nouvel_an_chinois';
      case AppSeason.saintValentin:
        return 'saint_valentin';
      case AppSeason.carnavalMardiGras:
        return 'carnaval_mardi_gras';
      case AppSeason.saintPatrick:
        return 'saint_patrick';
      case AppSeason.printempsCerisier:
        return 'printemps_cerisier';
      case AppSeason.paques:
        return 'paques';
      case AppSeason.feteTravail:
        return 'fete_travail';
      case AppSeason.feteMeres:
        return 'fete_meres';
      case AppSeason.fetePeres:
        return 'fete_peres';
      case AppSeason.feteMusique:
        return 'fete_musique';
      case AppSeason.etePlage:
        return 'ete_plage';
      case AppSeason.automneCitrouilles:
        return 'automne_citrouilles';
      case AppSeason.halloweenNuit:
        return 'halloween_nuit';
      case AppSeason.thanksgiving:
        return 'thanksgiving';
      case AppSeason.aventurePirate:
        return 'pirate';
      case AppSeason.football:
        return 'football';
    }
  }

  /// Nombre de jours restants jusqu'à la fin de la fenêtre de la saison.
  /// Retourne 0 pour les packs permanents (pas de compte à rebours).
  static int daysRemaining(AppSeason season, {DateTime? date}) {
    final now = date ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final resolved = season == AppSeason.auto
        ? getCurrentSeason(overrideDate: now).season
        : season;

    if (isPermanentSeason(resolved)) return 0;

    DateTime end;
    switch (resolved) {
      case AppSeason.noel:
        end = DateTime(now.year, 12, 28);
        break;
      case AppSeason.nouvelAn:
        end = now.month == 12
            ? DateTime(now.year + 1, 1, 5)
            : DateTime(now.year, 1, 5);
        break;
      case AppSeason.nouvelAnChinois:
        end = now.month > 2
            ? DateTime(now.year + 1, 2, 5)
            : DateTime(now.year, 2, 5);
        break;
      case AppSeason.saintValentin:
        end = DateTime(now.year, 2, 16);
        break;
      case AppSeason.carnavalMardiGras:
        end = DateTime(now.year, 2, 28);
        break;
      case AppSeason.sportsHiver:
        end = DateTime(now.year, 1, 31);
        break;
      case AppSeason.saintPatrick:
        end = DateTime(now.year, 3, 20);
        break;
      case AppSeason.paques:
        end = DateTime(now.year, 4, 20);
        break;
      case AppSeason.printempsCerisier:
        end = DateTime(now.year, 4, 30);
        break;
      case AppSeason.feteTravail:
        end = DateTime(now.year, 5, 5);
        break;
      case AppSeason.feteMeres:
        end = DateTime(now.year, 5, 31);
        break;
      case AppSeason.fetePeres:
        end = DateTime(now.year, 6, 18);
        break;
      case AppSeason.feteMusique:
        end = DateTime(now.year, 6, 23);
        break;
      case AppSeason.etePlage:
        end = DateTime(now.year, 8, 31);
        break;
      case AppSeason.halloweenNuit:
        end = DateTime(now.year, 11, 2);
        break;
      case AppSeason.thanksgiving:
        end = DateTime(now.year, 11, 28);
        break;
      case AppSeason.automneCitrouilles:
        end = DateTime(now.year, 11, 30);
        break;
      case AppSeason.auroreHivernale:
      case AppSeason.aventurePirate:
      case AppSeason.football:
      case AppSeason.auto:
        end = DateTime(now.year, now.month + 1, 0);
        break;
    }

    if (end.isBefore(today)) return 0;
    return end.difference(today).inDays;
  }

  static SeasonConfig getCurrentSeason({DateTime? overrideDate}) {
    final now = overrideDate ?? DateTime.now();
    final m = now.month;
    final d = now.day;

    if (m == 12 && d >= 1 && d <= 28) return _configFor(AppSeason.noel);
    if ((m == 12 && d >= 29) || (m == 1 && d <= 5)) {
      return _configFor(AppSeason.nouvelAn);
    }
    if ((m == 1 && d >= 20) || (m == 2 && d <= 5)) {
      return _configFor(AppSeason.nouvelAnChinois);
    }
    if (m == 2 && d >= 6 && d <= 16) {
      return _configFor(AppSeason.saintValentin);
    }
    if (m == 2 && d >= 17) return _configFor(AppSeason.carnavalMardiGras);
    if (m == 1) return _configFor(AppSeason.sportsHiver);
    if (m == 3 && d >= 14 && d <= 20) {
      return _configFor(AppSeason.saintPatrick);
    }
    if (m == 4 && d <= 20) return _configFor(AppSeason.paques);
    if (m == 3 || m == 4) return _configFor(AppSeason.printempsCerisier);
    if (m == 5 && d <= 5) return _configFor(AppSeason.feteTravail);
    if (m == 5 && d >= 20) return _configFor(AppSeason.feteMeres);
    if (m == 6 && d >= 14 && d <= 18) return _configFor(AppSeason.fetePeres);
    if (m == 6 && d >= 19 && d <= 23) return _configFor(AppSeason.feteMusique);
    if (m == 6 || m == 7 || m == 8) return _configFor(AppSeason.etePlage);
    if ((m == 10 && d >= 20) || (m == 11 && d <= 2)) {
      return _configFor(AppSeason.halloweenNuit);
    }
    if (m == 11 && d >= 20 && d <= 28) {
      return _configFor(AppSeason.thanksgiving);
    }
    if (m == 9 || m == 10 || m == 11) {
      return _configFor(AppSeason.automneCitrouilles);
    }
    return _configFor(AppSeason.auroreHivernale);
  }

  static SeasonConfig _configFor(AppSeason season) {
    switch (season) {
      case AppSeason.noel:
        return const SeasonConfig(
          season: AppSeason.noel,
          name: 'Noël',
          badgeText: 'ÉDITION HIVER',
          icon: '🎄',
          subtitle: 'Ambiance chaleureuse & défis de fin d’année',
          backgroundAsset: 'assets/images/seasons/noel.png',
          bannerAsset: 'assets/images/seasons/noel.png',
          background: Color(0xFF0B1E2E),
          backgroundBottom: Color(0xFF140D24),
          surface: Color(0xFF102536),
          primary: Color(0xFF38BDF8),
          secondary: Color(0xFFE5C158),
          accentText: Color(0xFFE0F2FE),
          showSnow: true,
          featuredGameKeys: ['undercover', 'action_verite', 'chrono'],
        );
      case AppSeason.nouvelAn:
        return const SeasonConfig(
          season: AppSeason.nouvelAn,
          name: 'Nouvel An',
          badgeText: 'ÉDITION RÉVEILLON',
          icon: '🎆',
          subtitle: 'Compte à rebours & soirées mémorables',
          backgroundAsset: 'assets/images/seasons/nouvel_an.png',
          bannerAsset: 'assets/images/seasons/nouvel_an.png',
          background: Color(0xFF0D0D1A),
          backgroundBottom: Color(0xFF1A1426),
          surface: Color(0xFF17172B),
          primary: Color(0xFFFACC15),
          secondary: Color(0xFFA855F7),
          accentText: Color(0xFFFEF08A),
          featuredGameKeys: ['chrono', 'bizkit', 'quitte_ou_double'],
        );
      case AppSeason.auroreHivernale:
        return const SeasonConfig(
          season: AppSeason.auroreHivernale,
          name: 'Aurore Hivernale',
          badgeText: 'ÉDITION GRAND NORD',
          icon: '🌌',
          subtitle: 'Nuits boréales et ambiance mystique',
          backgroundAsset: 'assets/images/seasons/aurore_hivernale.png',
          bannerAsset: 'assets/images/seasons/aurore_hivernale.png',
          background: Color(0xFF071A24),
          backgroundBottom: Color(0xFF0F1026),
          surface: Color(0xFF0D2836),
          primary: Color(0xFF2DD4BF),
          secondary: Color(0xFF818CF8),
          accentText: Color(0xFFCCFBF1),
          showSnow: true,
          featuredGameKeys: ['undercover', 'cercle_maudit', 'pyramide'],
        );
      case AppSeason.sportsHiver:
        return const SeasonConfig(
          season: AppSeason.sportsHiver,
          name: 'Sports d’Hiver',
          badgeText: 'ÉDITION APRÈS-SKI',
          icon: '🎿',
          subtitle: 'Ambiance chalet & piste noire',
          backgroundAsset: 'assets/images/seasons/sports_hiver.png',
          bannerAsset: 'assets/images/seasons/sports_hiver.png',
          background: Color(0xFF0A1D30),
          backgroundBottom: Color(0xFF102A43),
          surface: Color(0xFF122C47),
          primary: Color(0xFF60A5FA),
          secondary: Color(0xFFF97316),
          accentText: Color(0xFFDBEAFE),
          showSnow: true,
          featuredGameKeys: ['tremie', 'bizkit', 'action_verite'],
        );
      case AppSeason.nouvelAnChinois:
        return const SeasonConfig(
          season: AppSeason.nouvelAnChinois,
          name: 'Nouvel An Chinois',
          badgeText: 'ÉDITION DRAGON',
          icon: '🏮',
          subtitle: 'Rouge, or et bonne fortune',
          backgroundAsset: 'assets/images/seasons/nouvel_an_chinois.png',
          bannerAsset: 'assets/images/seasons/nouvel_an_chinois.png',
          background: Color(0xFF240808),
          backgroundBottom: Color(0xFF1A0D08),
          surface: Color(0xFF330C0C),
          primary: Color(0xFFF59E0B),
          secondary: Color(0xFFEF4444),
          accentText: Color(0xFFFDE68A),
          featuredGameKeys: ['pyramide', 'quitte_ou_double', 'cercle_maudit'],
        );
      case AppSeason.saintValentin:
        return const SeasonConfig(
          season: AppSeason.saintValentin,
          name: 'Saint-Valentin',
          badgeText: 'ÉDITION DUO & CRUSH',
          icon: '❤️',
          subtitle: 'Vérités piquantes et confessions',
          backgroundAsset: 'assets/images/seasons/saint_valentin.png',
          bannerAsset: 'assets/images/seasons/saint_valentin.png',
          background: Color(0xFF1A0A12),
          backgroundBottom: Color(0xFF2A0D18),
          surface: Color(0xFF24111B),
          primary: Color(0xFFF43F5E),
          secondary: Color(0xFFF59E0B),
          accentText: Color(0xFFFECDD3),
          featuredGameKeys: ['action_verite', 'tu_preferes', 'defi_ou_lautre'],
        );
      case AppSeason.carnavalMardiGras:
        return const SeasonConfig(
          season: AppSeason.carnavalMardiGras,
          name: 'Carnaval',
          badgeText: 'ÉDITION MARDI GRAS',
          icon: '🎭',
          subtitle: 'Masques, bluff et confettis',
          backgroundAsset: 'assets/images/seasons/carnaval_mardi_gras.png',
          bannerAsset: 'assets/images/seasons/carnaval_mardi_gras.png',
          background: Color(0xFF1A0C2E),
          backgroundBottom: Color(0xFF0F1F18),
          surface: Color(0xFF251240),
          primary: Color(0xFFEAB308),
          secondary: Color(0xFFA855F7),
          accentText: Color(0xFFFEF08A),
          featuredGameKeys: ['defi_ou_lautre', 'undercover', 'bizkit'],
        );
      case AppSeason.saintPatrick:
        return const SeasonConfig(
          season: AppSeason.saintPatrick,
          name: 'Saint-Patrick',
          badgeText: 'ÉDITION IRLANDE',
          icon: '☘️',
          subtitle: 'Trèfles, pub et jeux de dés',
          backgroundAsset: 'assets/images/seasons/saint_patrick.png',
          bannerAsset: 'assets/images/seasons/saint_patrick.png',
          background: Color(0xFF071F14),
          backgroundBottom: Color(0xFF0C2B1A),
          surface: Color(0xFF0D2E1E),
          primary: Color(0xFF22C55E),
          secondary: Color(0xFFEAB308),
          accentText: Color(0xFFBBF7D0),
          featuredGameKeys: ['bizkit', 'tremie', 'cercle_maudit'],
        );
      case AppSeason.printempsCerisier:
        return const SeasonConfig(
          season: AppSeason.printempsCerisier,
          name: 'Printemps',
          badgeText: 'ÉDITION CERISIERS',
          icon: '🌸',
          subtitle: 'Douceur florale et soirées légères',
          backgroundAsset: 'assets/images/seasons/printemps_cerisier.png',
          bannerAsset: 'assets/images/seasons/printemps_cerisier.png',
          background: Color(0xFF1E0F1A),
          backgroundBottom: Color(0xFF101928),
          surface: Color(0xFF2B1626),
          primary: Color(0xFFF472B6),
          secondary: Color(0xFF38BDF8),
          accentText: Color(0xFFFCE7F3),
          featuredGameKeys: ['tu_preferes', 'chrono', 'action_verite'],
        );
      case AppSeason.paques:
        return const SeasonConfig(
          season: AppSeason.paques,
          name: 'Pâques',
          badgeText: 'ÉDITION CHASSE AUX ŒUFS',
          icon: '🥚',
          subtitle: 'Couleurs pastel & défis sucrés',
          backgroundAsset: 'assets/images/seasons/paques.png',
          bannerAsset: 'assets/images/seasons/paques.png',
          background: Color(0xFF161326),
          backgroundBottom: Color(0xFF10211B),
          surface: Color(0xFF211C38),
          primary: Color(0xFFC084FC),
          secondary: Color(0xFF34D399),
          accentText: Color(0xFFF3E8FF),
          featuredGameKeys: ['defi_ou_lautre', 'tu_preferes', 'tremie'],
        );
      case AppSeason.feteTravail:
        return const SeasonConfig(
          season: AppSeason.feteTravail,
          name: '1er Mai',
          badgeText: 'ÉDITION MUGUET',
          icon: '🌿',
          subtitle: 'Porte-bonheur & soirées détente',
          backgroundAsset: 'assets/images/seasons/fete_travail.png',
          bannerAsset: 'assets/images/seasons/fete_travail.png',
          background: Color(0xFF0A1F18),
          backgroundBottom: Color(0xFF121C16),
          surface: Color(0xFF122E24),
          primary: Color(0xFF34D399),
          secondary: Color(0xFFF8FAFC),
          accentText: Color(0xFFD1FAE5),
          featuredGameKeys: ['chrono', 'tu_preferes', 'bizkit'],
        );
      case AppSeason.feteMeres:
        return const SeasonConfig(
          season: AppSeason.feteMeres,
          name: 'Fête des Mères',
          badgeText: 'ÉDITION FAMILLE',
          icon: '💐',
          subtitle: 'Moments complices & fous rires',
          backgroundAsset: 'assets/images/seasons/fete_meres.png',
          bannerAsset: 'assets/images/seasons/fete_meres.png',
          background: Color(0xFF210E18),
          backgroundBottom: Color(0xFF181124),
          surface: Color(0xFF2E1422),
          primary: Color(0xFFFB7185),
          secondary: Color(0xFFFBBF24),
          accentText: Color(0xFFFFE4E6),
          featuredGameKeys: ['tu_preferes', 'chrono', 'undercover'],
        );
      case AppSeason.fetePeres:
        return const SeasonConfig(
          season: AppSeason.fetePeres,
          name: 'Fête des Pères',
          badgeText: 'ÉDITION CONVIVIALE',
          icon: '🏆',
          subtitle: 'Classiques & compétition bon enfant',
          backgroundAsset: 'assets/images/seasons/fete_peres.png',
          bannerAsset: 'assets/images/seasons/fete_peres.png',
          background: Color(0xFF0F172A),
          backgroundBottom: Color(0xFF1E293B),
          surface: Color(0xFF182238),
          primary: Color(0xFF38BDF8),
          secondary: Color(0xFFF59E0B),
          accentText: Color(0xFFE0F2FE),
          featuredGameKeys: ['autoroute', 'tremie', 'bizkit'],
        );
      case AppSeason.feteMusique:
        return const SeasonConfig(
          season: AppSeason.feteMusique,
          name: 'Fête de la Musique',
          badgeText: 'ÉDITION LIVE & SON',
          icon: '🎵',
          subtitle: 'Rythme, ambiance et nuits blanches',
          backgroundAsset: 'assets/images/seasons/fete_musique.png',
          bannerAsset: 'assets/images/seasons/fete_musique.png',
          background: Color(0xFF130926),
          backgroundBottom: Color(0xFF210B22),
          surface: Color(0xFF1E103B),
          primary: Color(0xFFE879F9),
          secondary: Color(0xFF22D3EE),
          accentText: Color(0xFFFAE8FF),
          featuredGameKeys: ['bizkit', 'chrono', 'action_verite'],
        );
      case AppSeason.etePlage:
        return const SeasonConfig(
          season: AppSeason.etePlage,
          name: 'Été',
          badgeText: 'ÉDITION PLAGE & SOLEIL',
          icon: '☀️',
          subtitle: 'Soirées terrasse, jeux rapides & bluff',
          backgroundAsset: 'assets/images/seasons/ete_plage.png',
          bannerAsset: 'assets/images/seasons/ete_plage.png',
          background: Color(0xFF0A1F26),
          backgroundBottom: Color(0xFF1E1A0D),
          surface: Color(0xFF122C34),
          primary: Color(0xFF2DD4BF),
          secondary: Color(0xFFFBBF24),
          accentText: Color(0xFFCCFBF1),
          featuredGameKeys: ['bizkit', 'tremie', 'autoroute'],
        );
      case AppSeason.automneCitrouilles:
        return const SeasonConfig(
          season: AppSeason.automneCitrouilles,
          name: 'Automne',
          badgeText: 'ÉDITION CITROUILLES',
          icon: '🍂',
          subtitle: 'Feuilles dorées & soirées cocooning',
          backgroundAsset: 'assets/images/seasons/automne_citrouilles.png',
          bannerAsset: 'assets/images/seasons/automne_citrouilles.png',
          background: Color(0xFF21110A),
          backgroundBottom: Color(0xFF140D0B),
          surface: Color(0xFF2E180F),
          primary: Color(0xFFF97316),
          secondary: Color(0xFFEAB308),
          accentText: Color(0xFFFFEDD5),
          featuredGameKeys: ['pyramide', 'undercover', 'cercle_maudit'],
        );
      case AppSeason.halloweenNuit:
        return const SeasonConfig(
          season: AppSeason.halloweenNuit,
          name: 'Halloween',
          badgeText: 'ÉDITION FRISSONS',
          icon: '🎃',
          subtitle: 'Bluff, mystère et nuits sans fin',
          backgroundAsset: 'assets/images/seasons/halloween_nuit.png',
          bannerAsset: 'assets/images/seasons/halloween_nuit.png',
          background: Color(0xFF160B24),
          backgroundBottom: Color(0xFF241008),
          surface: Color(0xFF1D122C),
          primary: Color(0xFFFB923C),
          secondary: Color(0xFF9333EA),
          accentText: Color(0xFFFED7AA),
          featuredGameKeys: ['cercle_maudit', 'undercover', 'pyramide'],
        );
      case AppSeason.thanksgiving:
        return const SeasonConfig(
          season: AppSeason.thanksgiving,
          name: 'Thanksgiving',
          badgeText: 'ÉDITION FESTIN',
          icon: '🦃',
          subtitle: 'Grandes tablées & ambiance chaleureuse',
          backgroundAsset: 'assets/images/seasons/thanksgiving.png',
          bannerAsset: 'assets/images/seasons/thanksgiving.png',
          background: Color(0xFF24130B),
          backgroundBottom: Color(0xFF1A0F0A),
          surface: Color(0xFF331B10),
          primary: Color(0xFFF59E0B),
          secondary: Color(0xFFEA580C),
          accentText: Color(0xFFFEF3C7),
          featuredGameKeys: ['tremie', 'bizkit', 'pyramide'],
        );
      case AppSeason.aventurePirate:
        return const SeasonConfig(
          season: AppSeason.aventurePirate,
          name: 'Pirate',
          badgeText: 'PACK VIP',
          icon: '🏴‍☠️',
          subtitle: 'À l’abordage des défis & du bluff',
          backgroundAsset: 'assets/images/seasons/aventure_pirate.png',
          bannerAsset: 'assets/images/seasons/aventure_pirate.png',
          background: Color(0xFF0A1922),
          backgroundBottom: Color(0xFF1C140C),
          surface: Color(0xFF112633),
          primary: Color(0xFFEAB308),
          secondary: Color(0xFF0EA5E9),
          accentText: Color(0xFFFEF08A),
          isPermanentPack: true,
          featuredGameKeys: ['quitte_ou_double', 'cercle_maudit', 'tremie'],
        );
      case AppSeason.football:
        return const SeasonConfig(
          season: AppSeason.football,
          name: 'Football',
          badgeText: 'PACK VIP',
          icon: '⚽',
          subtitle: 'Soirées match & troisième mi-temps',
          backgroundAsset: 'assets/images/seasons/football.png',
          bannerAsset: 'assets/images/seasons/football.png',
          background: Color(0xFF071F12),
          backgroundBottom: Color(0xFF0B1620),
          surface: Color(0xFF0E2E1D),
          primary: Color(0xFF22C55E),
          secondary: Color(0xFFF8FAFC),
          accentText: Color(0xFFDCFCE7),
          isPermanentPack: true,
          featuredGameKeys: ['chrono', 'bizkit', 'autoroute'],
        );
      case AppSeason.auto:
        return getCurrentSeason();
    }
  }
}