import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'auth_page.dart';
import 'season_theme.dart';
import 'vip_purchase_service.dart';

enum SubscriptionPlanId { weekly, monthly, yearly, lifetime }

class SubscriptionPlanOption {
  final SubscriptionPlanId id;
  final String title;
  final String price;
  final String periodLabel;
  final String? badge;
  final String? subtitle;

  const SubscriptionPlanOption({
    required this.id,
    required this.title,
    required this.price,
    required this.periodLabel,
    this.badge,
    this.subtitle,
  });
}

class PaywallPage extends StatefulWidget {
  final SeasonConfig season;
  final VipPurchaseService? vipService;
  final Uri? termsUrl;
  final Uri? privacyUrl;
  final bool? trialEligibleOverride;
  final Future<bool> Function(SubscriptionPlanId plan)? onPurchasePlan;
  final Future<bool> Function(String code)? onRedeemCode;
  final Future<bool> Function()? onEnsureSignedIn;
  final VoidCallback? onSuccessUnlock;
  final Future<bool> Function()? onRestorePurchases;

  const PaywallPage({
    super.key,
    required this.season,
    this.vipService,
    this.termsUrl,
    this.privacyUrl,
    this.trialEligibleOverride,
    this.onPurchasePlan,
    this.onRedeemCode,
    this.onEnsureSignedIn,
    this.onSuccessUnlock,
    this.onRestorePurchases,
  });

  @override
  State<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends State<PaywallPage> {
  static const String _trialUsedPrefKey = 'fiesta_vip_trial_used_v1';

  // Tes coordonnées de contact (Web uniquement) :
  static const String _contactEmail = 'party.festif@gmail.com';
  static const String _discordInviteUrl = 'https://discord.gg/NuBtSFVZpV';

  static const Color _authButtonColor = Color(0xFF7C3AED);

  final TextEditingController _codeCtrl = TextEditingController();

  int _selectedPlanIndex = 2; // Annuel par défaut
  bool _isSubmitting = false;
  bool _trialAlreadyUsedLocal = false;
  bool _showInlineCodeInput = false;

  static const List<SubscriptionPlanOption> _plans = [
    SubscriptionPlanOption(
      id: SubscriptionPlanId.weekly,
      title: 'Hebdomadaire',
      price: '2,99 €',
      periodLabel: '/ sem.',
      subtitle: 'Idéal pour un week-end',
    ),
    SubscriptionPlanOption(
      id: SubscriptionPlanId.monthly,
      title: 'Mensuel',
      price: '5,99 €',
      periodLabel: '/ mois',
      badge: '-54%',
      subtitle: 'Soit ~0,20 € / jour',
    ),
    SubscriptionPlanOption(
      id: SubscriptionPlanId.yearly,
      title: 'Annuel',
      price: '19,99 €',
      periodLabel: '/ an',
      badge: 'MEILLEURE OFFRE',
      subtitle: 'Soit 1,66 € / mois • Économise ~72 %',
    ),
    SubscriptionPlanOption(
      id: SubscriptionPlanId.lifetime,
      title: 'À vie',
      price: '39,99 €',
      periodLabel: 'paiement unique',
      badge: 'SANS ABO',
      subtitle: 'Payé une fois • Accès illimité pour toujours',
    ),
  ];

  bool get _isSignedIn => widget.vipService?.isSignedIn ?? false;

  bool get _canShowFreeTrial {
    if (widget.trialEligibleOverride != null) {
      return widget.trialEligibleOverride!;
    }
    return !_trialAlreadyUsedLocal;
  }

  @override
  void initState() {
    super.initState();
    _loadTrialState();
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadTrialState() async {
    final prefs = await SharedPreferences.getInstance();
    final used = prefs.getBool(_trialUsedPrefKey) ?? false;
    if (mounted) {
      setState(() => _trialAlreadyUsedLocal = used);
    }
  }

  Future<void> _markTrialUsedLocally() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_trialUsedPrefKey, true);
    if (mounted) {
      setState(() => _trialAlreadyUsedLocal = true);
    }
  }

  Future<void> _openExternalLink(Uri? uri) async {
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _openEmailForPlan(SubscriptionPlanOption plan) async {
    final subject = Uri.encodeComponent('Code VIP FiestaBox - Offre ${plan.title}');
    final body = Uri.encodeComponent(
      'Salut !\n\n'
      'Je voudrais obtenir un code VIP FiestaBox :\n'
      '- Offre : ${plan.title} (${plan.price})\n'
      '- Mon pseudo / prénom : \n\n'
      'Merci !',
    );
    await _openExternalLink(
      Uri.parse('mailto:$_contactEmail?subject=$subject&body=$body'),
    );
  }

  void _showFeedback(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontWeight: FontWeight.w700)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleSubscribe() async {
    if (_isSubmitting) return;
    final plan = _plans[_selectedPlanIndex];

    // Sur Web (Vercel), redirige directement vers Discord
    if (kIsWeb) {
      await _openExternalLink(Uri.parse(_discordInviteUrl));
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final unlocked = widget.onPurchasePlan != null
          ? await widget.onPurchasePlan!(plan.id)
          : false;

      if (!mounted) return;
      if (unlocked) {
        if (_canShowFreeTrial && plan.id != SubscriptionPlanId.lifetime) {
          await _markTrialUsedLocally();
        }
        widget.onSuccessUnlock?.call();
      } else {
        _showFeedback('Achat annulé ou non confirmé.');
      }
    } catch (_) {
      _showFeedback('Impossible de finaliser l’abonnement pour le moment.');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _handleRestore() async {
    if (_isSubmitting || widget.onRestorePurchases == null) return;
    setState(() => _isSubmitting = true);
    try {
      final restored = await widget.onRestorePurchases!();
      if (!mounted) return;
      if (restored) {
        _showFeedback('Abonnement VIP restauré ✅');
        widget.onSuccessUnlock?.call();
      } else {
        _showFeedback('Aucun abonnement actif trouvé sur ce compte.');
      }
    } catch (_) {
      _showFeedback('Erreur lors de la restauration.');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _handleAuthOrCodeAction() async {
    if (widget.onRedeemCode == null || _isSubmitting) return;

    if (!_isSignedIn) {
      final service = widget.vipService;
      if (service != null) {
        final ok = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => AuthPage(
              season: widget.season,
              vipService: service,
            ),
          ),
        );
        if (!mounted) return;
        if (ok == true && service.isSignedIn) {
          setState(() => _showInlineCodeInput = true);
        }
        return;
      }

      if (widget.onEnsureSignedIn != null) {
        final ok = await widget.onEnsureSignedIn!();
        if (!mounted) return;
        if (ok) {
          setState(() => _showInlineCodeInput = true);
        }
        return;
      }

      _showFeedback('Service de connexion indisponible.');
      return;
    }

    setState(() => _showInlineCodeInput = !_showInlineCodeInput);
  }

  Future<void> _submitInlineCode() async {
    if (widget.onRedeemCode == null || _isSubmitting) return;
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      final ok = await widget.onRedeemCode!(code);
      if (!mounted) return;
      if (ok) {
        _codeCtrl.clear();
        setState(() => _showInlineCodeInput = false);
        widget.onSuccessUnlock?.call();
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.season;
    final selectedPlan = _plans[_selectedPlanIndex];
    final isLifetime = selectedPlan.id == SubscriptionPlanId.lifetime;
    final showTrial = _canShowFreeTrial && !isLifetime;

    return Scaffold(
      backgroundColor: s.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded, color: Colors.white),
          style: IconButton.styleFrom(
            backgroundColor: Colors.black.withValues(alpha: 0.45),
          ),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            s.backgroundAsset,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.52),
                  s.background.withValues(alpha: 0.88),
                  s.backgroundBottom.withValues(alpha: 0.97),
                ],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 20),
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: s.primary.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: s.primary.withValues(alpha: 0.65)),
                    ),
                    child: Text(
                      '${s.icon} FIESTABOX VIP • ${s.name.toUpperCase()}',
                      style: TextStyle(
                        color: s.accentText,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    showTrial ? '3 jours gratuits' : 'Passe en mode VIP',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isLifetime
                        ? 'Paiement unique de ${selectedPlan.price} • Accès VIP illimité pour toujours.'
                        : (showTrial
                            ? 'Offre découverte (1 seule fois par compte), puis ${selectedPlan.price} ${selectedPlan.periodLabel}.'
                            : 'Débloque tout le catalogue sans publicité • ${selectedPlan.price} ${selectedPlan.periodLabel}.'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.78),
                      fontSize: 13.5,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.42),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                    ),
                    child: const Column(
                      children: [
                        _BenefitRow(text: 'Tous les jeux & variantes débloqués'),
                        SizedBox(height: 7),
                        _BenefitRow(text: 'Fiesta Mix en illimité (fin de la limite gratuite)'),
                        SizedBox(height: 7),
                        _BenefitRow(text: 'Packs VIP permanents (hors saisons) & 0 publicité'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  ...List.generate(_plans.length, (index) {
                    final plan = _plans[index];
                    final isSelected = _selectedPlanIndex == index;
                    return GestureDetector(
                      onTap: _isSubmitting
                          ? null
                          : () => setState(() => _selectedPlanIndex = index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        margin: const EdgeInsets.only(bottom: 11),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? s.primary.withValues(alpha: 0.2)
                              : s.surface.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isSelected
                                ? s.primary
                                : Colors.white.withValues(alpha: 0.12),
                            width: isSelected ? 1.8 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: isSelected ? s.primary : Colors.white38,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          plan.title,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15.5,
                                          ),
                                        ),
                                      ),
                                      if (plan.badge != null) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: s.primary,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            plan.badge!,
                                            style: const TextStyle(
                                              color: Colors.black,
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  if (plan.subtitle != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      plan.subtitle!,
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.65),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  plan.price,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  plan.periodLabel,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.55),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: s.primary,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _isSubmitting ? null : _handleSubscribe,
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.black,
                              ),
                            )
                          : Text(
                              kIsWeb
                                  ? 'Demander un code VIP • ${selectedPlan.price}'
                                  : (isLifetime
                                      ? 'Débloquer à vie • ${selectedPlan.price}'
                                      : (showTrial
                                          ? 'Commencer l’essai gratuit de 3 jours'
                                          : 'S’abonner • ${selectedPlan.price} ${selectedPlan.periodLabel}')),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                    ),
                  ),
                  // Web : même format de bouton que "Demander un code VIP", en autre couleur
                  if (kIsWeb && widget.onRedeemCode != null) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isSignedIn ? s.surface : _authButtonColor,
                          foregroundColor: Colors.white,
                          side: _isSignedIn
                              ? BorderSide(color: s.primary.withValues(alpha: 0.7), width: 1.4)
                              : BorderSide.none,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: _isSubmitting ? null : _handleAuthOrCodeAction,
                        icon: Icon(
                          _isSignedIn ? Icons.vpn_key_rounded : Icons.login_rounded,
                          size: 20,
                        ),
                        label: Text(
                          _isSignedIn ? 'J’ai un code VIP' : 'Connexion',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    if (_isSignedIn && _showInlineCodeInput) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _codeCtrl,
                              textCapitalization: TextCapitalization.characters,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Écrivez-le ici',
                                hintStyle: const TextStyle(color: Colors.white38),
                                filled: true,
                                fillColor: s.surface.withValues(alpha: 0.9),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.25),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.25),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: s.primary, width: 1.5),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: s.primary,
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: _isSubmitting ? null : _submitInlineCode,
                              child: const Text(
                                'Valider',
                                style: TextStyle(fontWeight: FontWeight.w900),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                  const SizedBox(height: 12),
                  // Boutons Email et Discord sur Web (Vercel) uniquement
                  if (kIsWeb) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Besoin d’un code VIP ? Contacte-moi :',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => _openEmailForPlan(selectedPlan),
                          icon: const Icon(
                            Icons.mail_rounded,
                            size: 16,
                            color: Color(0xFFEA4335),
                          ),
                          label: const Text(
                            'Email',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => _openExternalLink(Uri.parse(_discordInviteUrl)),
                          icon: const Icon(
                            Icons.forum_rounded,
                            size: 16,
                            color: Color(0xFF5865F2),
                          ),
                          label: const Text(
                            'Discord',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.onRestorePurchases != null && !kIsWeb)
                        TextButton(
                          onPressed: _isSubmitting ? null : _handleRestore,
                          child: const Text(
                            'Restaurer',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      if (widget.onRestorePurchases != null && !kIsWeb)
                        Text(
                          '•',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                        ),
                      if (!kIsWeb)
                        TextButton(
                          onPressed: () async {
                            final uri = Uri.parse(
                              defaultTargetPlatform == TargetPlatform.iOS
                                  ? 'https://apps.apple.com/account/subscriptions'
                                  : 'https://play.google.com/store/account/subscriptions',
                            );
                            await _openExternalLink(uri);
                          },
                          child: Text(
                            'Gérer l’abonnement',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 12.5,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Text(
                    isLifetime
                        ? 'Achat unique sans renouvellement automatique.'
                        : 'L’abonnement se renouvelle automatiquement sauf annulation au moins 24 h avant la fin de la période en cours.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.52),
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                  if (widget.termsUrl != null || widget.privacyUrl != null) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 14,
                      alignment: WrapAlignment.center,
                      children: [
                        if (widget.termsUrl != null)
                          GestureDetector(
                            onTap: () => _openExternalLink(widget.termsUrl),
                            child: Text(
                              'Conditions d’utilisation',
                              style: TextStyle(
                                color: s.accentText.withValues(alpha: 0.85),
                                fontSize: 11.5,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        if (widget.privacyUrl != null)
                          GestureDetector(
                            onTap: () => _openExternalLink(widget.privacyUrl),
                            child: Text(
                              'Confidentialité',
                              style: TextStyle(
                                color: s.accentText.withValues(alpha: 0.85),
                                fontSize: 11.5,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  final String text;

  const _BenefitRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 17),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}