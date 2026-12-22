import 'package:flutter/material.dart';
import '../season_theme.dart';
import '../saisons/season_event_game.dart';

// =======================================================
// MODÈLE & LISTE DES PACKS D'AMBIANCE (VIP)
// =======================================================
class VipPackConfig {
  final String key; // Doit correspondre à la clé dans data/packs_vip.json
  final String name;
  final String subtitle;
  final String icon;
  final Color primary;
  final Color background;
  final String bannerAsset;

  const VipPackConfig({
    required this.key,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.primary,
    required this.background,
    required this.bannerAsset,
  });

  /// Convertit ce pack en SeasonConfig temporaire pour réutiliser SeasonEventSetupScreen.
  /// Les packs VIP sont permanents (badgeText == 'PACK VIP'), donc sans compte à rebours.
  SeasonConfig toSeasonConfig() {
    AppSeason mappedSeason = AppSeason.auto;
    if (key == 'pirate') {
      mappedSeason = AppSeason.aventurePirate;
    } else if (key == 'football') {
      mappedSeason = AppSeason.football;
    }

    return SeasonConfig(
      season: mappedSeason,
      name: name,
      badgeText: 'PACK VIP',
      icon: icon,
      subtitle: subtitle,
      backgroundAsset: bannerAsset,
      bannerAsset: bannerAsset,
      background: background,
      backgroundBottom: const Color(0xFF090717),
      surface: background,
      primary: primary,
      secondary: primary,
      accentText: Colors.white,
      featuredGameKeys: const [],
    );
  }
}

const List<VipPackConfig> kVipPacks = [
  VipPackConfig(
    key: 'pirate',
    name: 'Pirate',
    subtitle: 'À l’abordage des défis & du bluff',
    icon: '🏴‍☠️',
    primary: Color(0xFFEAB308),
    background: Color(0xFF0A1922),
    bannerAsset: 'assets/images/packs/aventure_pirate.png',
  ),
  VipPackConfig(
    key: 'football',
    name: 'Football',
    subtitle: 'Soirées match & troisième mi-temps',
    icon: '⚽',
    primary: Color(0xFF22C55E),
    background: Color(0xFF071F12),
    bannerAsset: 'assets/images/packs/football.png',
  ),
  VipPackConfig(
    key: 'casino',
    name: 'Casino',
    subtitle: 'Poker face, bluff et grosses mises',
    icon: '🎰',
    primary: Color(0xFFF59E0B),
    background: Color(0xFF1F0A0A),
    bannerAsset: 'assets/images/packs/casino.png',
  ),
  VipPackConfig(
    key: 'annees_2000',
    name: 'Années 2000',
    subtitle: 'Nostalgie, Skyblog & tubes cultes',
    icon: '💿',
    primary: Color(0xFFEC4899),
    background: Color(0xFF1A0B24),
    bannerAsset: 'assets/images/packs/annees_2000.png',
  ),
  VipPackConfig(
    key: 'campus',
    name: 'Campus',
    subtitle: 'Soirées étudiantes & excuses bidons',
    icon: '🎓',
    primary: Color(0xFF38BDF8),
    background: Color(0xFF0A1A2E),
    bannerAsset: 'assets/images/packs/campus.png',
  ),
  VipPackConfig(
    key: 'cinema',
    name: 'Cinéma',
    subtitle: 'Répliques cultes & quiz du 7e art',
    icon: '🎬',
    primary: Color(0xFFF43F5E),
    background: Color(0xFF1A0D12),
    bannerAsset: 'assets/images/packs/cinema.png',
  ),
  VipPackConfig(
    key: 'voyage',
    name: 'Voyage',
    subtitle: 'Capitales, road-trips & galères d’avion',
    icon: '✈️',
    primary: Color(0xFF14B8A6),
    background: Color(0xFF071F21),
    bannerAsset: 'assets/images/packs/voyage.png',
  ),
  VipPackConfig(
    key: 'apocalypse',
    name: 'Apocalypse',
    subtitle: 'Zombies, survie & alliances fragiles',
    icon: '🧟',
    primary: Color(0xFFEF4444),
    background: Color(0xFF1C0C0C),
    bannerAsset: 'assets/images/packs/apocalypse.png',
  ),
];

// =======================================================
// PAGE DÉDIÉE : PACKS D'AMBIANCE (VIP)
// =======================================================
class VipPacksPage extends StatefulWidget {
  static const String _packsJsonUrl =
      'https://raw.githubusercontent.com/juliendalle74-design/FiestaBox/refs/heads/main/data/packs_vip.json';
  static const String _backgroundAsset = 'assets/images/packs/vip_bg.png';

  final SeasonConfig season;
  final bool isPremium;
  final VoidCallback onRequirePremium;
  final VoidCallback? onBeforeStartGame;

  const VipPacksPage({
    super.key,
    required this.season,
    required this.isPremium,
    required this.onRequirePremium,
    this.onBeforeStartGame,
  });

  @override
  State<VipPacksPage> createState() => _VipPacksPageState();
}

class _VipPacksPageState extends State<VipPacksPage> {
  bool _isLaunchingPack = false;

  Future<void> _openPack(VipPackConfig pack) async {
    if (_isLaunchingPack) return;
    if (!widget.isPremium) {
      widget.onRequirePremium();
      return;
    }

    setState(() => _isLaunchingPack = true);
    widget.onBeforeStartGame?.call();

    try {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SeasonEventSetupScreen(
            season: pack.toSeasonConfig(),
            jsonUrl: VipPacksPage._packsJsonUrl,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLaunchingPack = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final season = widget.season;

    return Scaffold(
      backgroundColor: season.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Packs d’ambiance',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            VipPacksPage._backgroundAsset,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.58),
                  season.background.withValues(alpha: 0.86),
                  const Color(0xFF090717).withValues(alpha: 0.94),
                ],
              ),
            ),
          ),
          SafeArea(
            child: AbsorbPointer(
              absorbing: _isLaunchingPack,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    'THÈMES SPÉCIAUX (VIP)',
                    style: TextStyle(
                      color: const Color(0xFFFACC15).withValues(alpha: 0.92),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...kVipPacks.map((pack) {
                    final isLocked = !widget.isPremium;

                    return GestureDetector(
                      onTap: () => _openPack(pack),
                      child: Container(
                        height: 116,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: pack.background,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: pack.primary.withValues(alpha: 0.6),
                            width: 1.5,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(21),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                pack.bannerAsset,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const SizedBox.shrink(),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      pack.background.withValues(alpha: 0.92),
                                      pack.background.withValues(alpha: 0.4),
                                    ],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(18),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            '${pack.icon}  ${pack.name}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 22,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            pack.subtitle,
                                            style: TextStyle(
                                              color: Colors.white.withValues(alpha: 0.8),
                                              fontSize: 12.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isLocked
                                            ? const Color(0xFFFACC15)
                                            : pack.primary,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            isLocked
                                                ? Icons.lock_rounded
                                                : Icons.play_arrow_rounded,
                                            color: Colors.black,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            isLocked ? 'VIP' : 'JOUER',
                                            style: const TextStyle(
                                              color: Colors.black,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}