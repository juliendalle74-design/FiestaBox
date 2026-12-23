import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'fiesta_feedback.dart';
import 'season_theme.dart';
import 'vip_purchase_service.dart';

class SettingsPage extends StatefulWidget {
  final SeasonConfig season;
  final bool isPremium;
  final VipPurchaseService vipService;
  final VoidCallback onRequirePremium;
  final VoidCallback onRestoreSuccess;
  final ValueChanged<bool>? onVipChanged;

  const SettingsPage({
    super.key,
    required this.season,
    required this.isPremium,
    required this.vipService,
    required this.onRequirePremium,
    required this.onRestoreSuccess,
    this.onVipChanged,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _hapticsEnabled = true;
  bool _keepAwake = true;
  int? _defaultRounds = 50;
  int _savedPlayersCount = 0;
  bool _isRestoring = false;
  late bool _isPremium;

  @override
  void initState() {
    super.initState();
    _isPremium = widget.isPremium;
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final players = prefs.getStringList(FiestaFeedback.playersKey) ?? [];
    final haptics = await FiestaFeedback.getHaptics();
    final awake = await FiestaFeedback.getKeepAwake();
    final rounds = await FiestaFeedback.getDefaultRounds();

    if (!mounted) return;
    setState(() {
      _hapticsEnabled = haptics;
      _keepAwake = awake;
      _defaultRounds = rounds;
      _savedPlayersCount = players.length;
    });
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: widget.season.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _showSignInDialog() async {
    final firstNameCtrl = TextEditingController();
    final lastNameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();
    bool isRegisterMode = false;
    final s = widget.season;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: s.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            isRegisterMode ? '📝 Créer un compte' : '🔐 Connexion FiestaBox',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isRegisterMode
                      ? 'Inscris-toi pour lier ton VIP à ton compte et le retrouver sur tous tes appareils.'
                      : 'Connecte-toi pour récupérer ton statut VIP sur cet appareil.',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                if (kIsWeb && !isRegisterMode) ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () async {
                        final success = await widget.vipService.signInWithGoogle();
                        if (ctx.mounted) Navigator.pop(ctx, success);
                      },
                      icon: const Icon(Icons.login_rounded, size: 18),
                      label: const Text(
                        'Continuer avec Google',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
                if (isRegisterMode) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: firstNameCtrl,
                    textCapitalization: TextCapitalization.words,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Prénom',
                      hintStyle: TextStyle(color: Colors.white38),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: lastNameCtrl,
                    textCapitalization: TextCapitalization.words,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Nom',
                      hintStyle: TextStyle(color: Colors.white38),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Email',
                    hintStyle: TextStyle(color: Colors.white38),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: passCtrl,
                  obscureText: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Mot de passe (6 car. min.)',
                    hintStyle: TextStyle(color: Colors.white38),
                  ),
                ),
                if (isRegisterMode) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: confirmPassCtrl,
                    obscureText: true,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Confirmer le mot de passe',
                      hintStyle: TextStyle(color: Colors.white38),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => setDialogState(() => isRegisterMode = !isRegisterMode),
                  child: Text(
                    isRegisterMode
                        ? 'Déjà un compte ? Se connecter'
                        : 'Pas encore de compte ? S’inscrire',
                    style: TextStyle(color: s.accentText, fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler', style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: s.primary,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                final bool success = isRegisterMode
                    ? await widget.vipService.registerWithEmail(
                        firstName: firstNameCtrl.text,
                        lastName: lastNameCtrl.text,
                        email: emailCtrl.text,
                        password: passCtrl.text,
                        confirmPassword: confirmPassCtrl.text,
                      )
                    : await widget.vipService.signInWithEmail(
                        emailCtrl.text,
                        passCtrl.text,
                      );
                if (ctx.mounted) Navigator.pop(ctx, success);
              },
              child: Text(
                isRegisterMode ? 'S’inscrire' : 'Connexion',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
      ),
    );

    if (ok == true && mounted) {
      final isVip = await widget.vipService.syncVipFromServer();
      if (!mounted) return;
      setState(() => _isPremium = isVip);
      widget.onVipChanged?.call(isVip);
      _showToast(
        isVip
            ? 'Connecté ! Ton accès VIP est actif ✨'
            : 'Connecté (aucun VIP actif sur ce compte)',
      );
    }
  }

  Future<void> _signOut() async {
    final confirm = await _confirmDialog(
      title: 'Se déconnecter ?',
      message: 'Tu pourras te reconnecter quand tu veux pour retrouver ton VIP.',
    );
    if (!confirm) return;
    await widget.vipService.signOut();
    if (!mounted) return;
    setState(() => _isPremium = false);
    widget.onVipChanged?.call(false);
    _showToast('Déconnecté');
  }

  Future<void> _restorePurchases() async {
    setState(() => _isRestoring = true);
    try {
      if (kIsWeb) {
        if (!widget.vipService.isSignedIn) {
          await _showSignInDialog();
        } else {
          final isVip = await widget.vipService.syncVipFromServer();
          if (mounted) {
            setState(() => _isPremium = isVip);
            widget.onVipChanged?.call(isVip);
            _showToast(isVip ? 'Accès VIP synchronisé ✅' : 'Aucun VIP actif sur ce compte.');
          }
        }
        return;
      }

      final available = await InAppPurchase.instance.isAvailable();
      if (!available) {
        if (mounted) {
          _showToast('Boutique indisponible pour le moment.');
        }
        return;
      }
      await InAppPurchase.instance.restorePurchases();
      if (mounted) {
        _showToast('Recherche de vos achats en cours...');
      }
    } catch (_) {
      if (mounted) {
        _showToast('Impossible de restaurer les achats pour le moment.');
      }
    } finally {
      if (mounted) setState(() => _isRestoring = false);
    }
  }

  Future<void> _clearPlayers() async {
    final confirm = await _confirmDialog(
      title: 'Vider les joueurs ?',
      message: 'Les $_savedPlayersCount joueur(s) mémorisés seront supprimés.',
    );
    if (!confirm) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(FiestaFeedback.playersKey);
    if (!mounted) return;
    setState(() => _savedPlayersCount = 0);
    _showToast('Liste des joueurs vidée');
  }

  Future<void> _resetSeenCards() async {
    final confirm = await _confirmDialog(
      title: 'Réinitialiser les cartes vues ?',
      message: 'Toutes les cartes pourront retomber dès la prochaine partie.',
    );
    if (!confirm) return;
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith('seen_season_')).toList();
    for (final k in keys) {
      await prefs.remove(k);
    }
    if (!mounted) return;
    _showToast('Historique des cartes réinitialisé');
  }

  Future<void> _refreshPacks() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith('cache_')).toList();
    for (final k in keys) {
      await prefs.remove(k);
    }
    if (!mounted) return;
    _showToast('Packs actualisés !');
  }

  Future<bool> _confirmDialog({
    required String title,
    required String message,
  }) async {
    final res = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: widget.season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        content: Text(message, style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF2A75),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmer', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
    return res ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.season;
    final user = widget.vipService.currentUser;

    return Scaffold(
      backgroundColor: s.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Paramètres', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              s.backgroundAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    s.background.withValues(alpha: 0.72),
                    s.backgroundBottom.withValues(alpha: 0.92),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
              children: [
                _sectionTitle('EXPÉRIENCE DE JEU', s.primary),
                _cardGroup(s, [
                  _switchTile(
                    icon: Icons.vibration_rounded,
                    color: const Color(0xFF38BDF8),
                    title: 'Vibrations',
                    subtitle: 'Retours tactiles en jeu et sur les pénalités',
                    value: _hapticsEnabled,
                    onChanged: (v) async {
                      setState(() => _hapticsEnabled = v);
                      await FiestaFeedback.setHaptics(v);
                      if (v) await FiestaFeedback.vibrateMedium();
                    },
                  ),
                  _divider(),
                  _switchTile(
                    icon: Icons.light_mode_rounded,
                    color: const Color(0xFFFACC15),
                    title: 'Garder l’écran allumé',
                    subtitle: 'Évite la mise en veille pendant la partie',
                    value: _keepAwake,
                    onChanged: (v) async {
                      setState(() => _keepAwake = v);
                      await FiestaFeedback.setKeepAwake(v);
                      await FiestaFeedback.vibrateLight();
                    },
                  ),
                  _divider(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.flag_rounded, color: s.primary, size: 20),
                            const SizedBox(width: 12),
                            const Text(
                              'Manches par défaut',
                              style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            for (final opt in [50, 100, 150, null])
                              Expanded(
                                child: GestureDetector(
                                  onTap: () async {
                                    setState(() => _defaultRounds = opt);
                                    await FiestaFeedback.setDefaultRounds(opt);
                                    await FiestaFeedback.vibrateLight();
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 3),
                                    padding: const EdgeInsets.symmetric(vertical: 9),
                                    decoration: BoxDecoration(
                                      color: _defaultRounds == opt
                                          ? s.primary
                                          : Colors.white.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      opt == null ? '∞' : '$opt',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: _defaultRounds == opt ? Colors.black : Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: opt == null ? 16 : 13,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ]),

                const SizedBox(height: 24),

                _sectionTitle('JOUEURS & CARTES', s.primary),
                _cardGroup(s, [
                  _actionTile(
                    icon: Icons.people_alt_rounded,
                    color: const Color(0xFF10B981),
                    title: 'Vider les joueurs mémorisés',
                    subtitle: '$_savedPlayersCount joueur(s) enregistré(s)',
                    onTap: _savedPlayersCount > 0 ? _clearPlayers : null,
                  ),
                  _divider(),
                  _actionTile(
                    icon: Icons.refresh_rounded,
                    color: const Color(0xFFF59E0B),
                    title: 'Réinitialiser les cartes vues',
                    subtitle: 'Permet de revoir toutes les cartes des packs',
                    onTap: _resetSeenCards,
                  ),
                  _divider(),
                  _actionTile(
                    icon: Icons.auto_awesome_rounded,
                    color: const Color(0xFF38BDF8),
                    title: 'Actualiser les packs',
                    subtitle: 'Récupère les dernières cartes et nouveautés',
                    onTap: _refreshPacks,
                  ),
                ]),

                const SizedBox(height: 24),

                _sectionTitle('COMPTE & VIP', s.primary),
                _cardGroup(s, [
                  if (user == null)
                    _actionTile(
                      icon: Icons.account_circle_rounded,
                      color: const Color(0xFFA78BFA),
                      title: 'Se connecter / Récupérer mon VIP',
                      subtitle: 'Lie ton compte pour synchroniser ton accès',
                      onTap: _showSignInDialog,
                    )
                  else ...[
                    _actionTile(
                      icon: Icons.verified_user_rounded,
                      color: const Color(0xFF10B981),
                      title: user.email ?? 'Compte connecté',
                      subtitle: 'Appuie pour synchroniser ton statut VIP',
                      onTap: _restorePurchases,
                    ),
                    _divider(),
                    _actionTile(
                      icon: Icons.logout_rounded,
                      color: const Color(0xFFFF2A75),
                      title: 'Se déconnecter',
                      subtitle: 'Changer de compte FiestaBox',
                      onTap: _signOut,
                    ),
                  ],
                  _divider(),
                  _actionTile(
                    icon: _isPremium ? Icons.workspace_premium_rounded : Icons.lock_open_rounded,
                    color: const Color(0xFFFACC15),
                    title: _isPremium ? 'Statut VIP : Actif' : 'Passer FiestaBox VIP',
                    subtitle: _isPremium
                        ? 'Tous les packs d’ambiance sont débloqués'
                        : 'Débloque les 8 packs d’ambiance',
                    onTap: _isPremium ? null : widget.onRequirePremium,
                  ),
                  _divider(),
                  _actionTile(
                    icon: Icons.restore_rounded,
                    color: const Color(0xFF60A5FA),
                    title: _isRestoring ? 'Restauration en cours...' : 'Restaurer mes achats',
                    subtitle: kIsWeb
                        ? 'Vérifie ton VIP sur ton compte connecté'
                        : 'Récupère ton accès VIP sur ce téléphone',
                    onTap: _isRestoring ? null : _restorePurchases,
                  ),
                  _divider(),
                  const ListTile(
                    leading: Icon(Icons.info_outline_rounded, color: Colors.white54),
                    title: Text(
                      'Version',
                      style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    trailing: Text(
                      '1.0.0',
                      style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w700),
                    ),
                  ),
                ]),

                const SizedBox(height: 24),
                Text(
                  'L’abus d’alcool est dangereux pour la santé.\nÀ consommer avec modération.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.45),
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.4),
      ),
    );
  }

  Widget _cardGroup(SeasonConfig s, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: s.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(children: children),
    );
  }

  Widget _divider() => Divider(height: 1, color: Colors.white.withValues(alpha: 0.08));

  Widget _switchTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      secondary: Icon(icon, color: color, size: 22),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12)),
      value: value,
      activeThumbColor: widget.season.primary,
      onChanged: onChanged,
    );
  }

  Widget _actionTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color, size: 22),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12)),
      trailing: onTap != null ? const Icon(Icons.chevron_right_rounded, color: Colors.white38) : null,
      onTap: onTap,
    );
  }
}