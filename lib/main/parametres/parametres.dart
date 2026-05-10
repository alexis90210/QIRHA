// ignore_for_file: non_constant_identifier_names

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/api/shared_preferences.dart';
import 'package:qirha/widgets/app_version.dart';
import 'package:qirha/main/parametres/accessibilite.dart';
import 'package:qirha/main/parametres/compte.dart';
import 'package:qirha/main/parametres/conditions_utilisation.dart';
import 'package:qirha/main/parametres/droits_propriete.dart';
import 'package:qirha/main/parametres/mentions_legales.dart';
import 'package:qirha/main/parametres/politique_confidentialite.dart';
import 'package:qirha/main/parametres/politique_retours.dart';
import 'package:qirha/main/parametres/qui_sommes_nous.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/images.dart';
import 'package:qirha/res/utils.dart';

class CompteParametres extends StatefulWidget {
  const CompteParametres({super.key});

  @override
  State<CompteParametres> createState() => _CompteParametresState();
}

class _CompteParametresState extends State<CompteParametres> {
  late String? utilisateur_id;
  bool? needToLogin;
  Timer? main_timer;

  authGuard() {
    const intervalDuration = Duration(seconds: 1);
    main_timer = Timer.periodic(intervalDuration, (timer) async {
      setState(() {
        needToLogin = utilisateur_id == null ? true : false;
      });
      timer.cancel();
    });
  }

  @override
  void initState() {
    super.initState();
    utilisateur_id = prefs.getString('utilisateur_id');
    authGuard();
  }

  @override
  void dispose() {
    super.dispose();
    main_timer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GREY,
      appBar: AppBar(
        backgroundColor: WHITE,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: const HeroIcon(HeroIcons.chevronLeft, size: 25),
        ),
        title: customText(
          'Paramètres',
          style: TextStyle(fontSize: 17, color: DARK, fontWeight: FontWeight.bold),
        ),
        actions: [espacementWidget(width: 10)],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            if (needToLogin == false) ...[
              espacementWidget(height: 8),
              listLinkItem(context, label: 'Mon Compte', actions: [], route: const CompteParametresMonCompte()),
            ],
            espacementWidget(height: 8),
            listLinkItem(context, label: 'Pays', trailingLabel: 'République du Congo', actions: [], route: _infoPage(context, 'Pays', 'République du Congo\n\nQirha opère actuellement en République du Congo (Congo-Brazzaville). D\'autres pays seront disponibles prochainement.')),
            listLinkItem(context, label: 'Langue', trailingLabel: 'Français', actions: [], route: _infoPage(context, 'Langue', 'Français\n\nD\'autres langues seront disponibles prochainement.')),
            listLinkItem(context, label: 'Monnaie', trailingLabel: 'XAF', actions: [], route: _infoPage(context, 'Monnaie', 'Franc CFA (XAF)\n\nTous les prix sont affichés en Francs CFA (XAF), monnaie officielle de la République du Congo.')),
            espacementWidget(height: 8),
            listLinkItem(
              context,
              label: 'Evaluer Qirha',
              trailingLabel: '',
              actions: [
                Row(children: [
                  for (int i = 0; i < 5; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 2),
                      child: HeroIcon(HeroIcons.star, size: 14, color: STAR_COLOR, style: HeroIconStyle.solid),
                    ),
                  const SizedBox(width: 6),
                  HeroIcon(HeroIcons.chevronRight, size: 14, color: LIGHT),
                ]),
              ],
              route: _infoPage(context, 'Evaluer Qirha', 'Merci de votre confiance !\n\nLa note sur le store arrive bientôt. En attendant, vous pouvez nous laisser vos commentaires via l\'assistance.'),
            ),
            listLinkItem(
              context,
              label: 'Suivez-nous',
              trailingLabel: '',
              actions: [
                roundedImageContainer(image: whatsapp, width: 21, height: 21, http: false),
                roundedImageContainer(image: facebook, width: 21, height: 21, http: false),
              ],
              route: _infoPage(context, 'Suivez-nous', 'Rejoignez la communauté Qirha !\n\nWhatsApp : +242 XX XXX XXXX\nFacebook : @QirhaOfficiel\nInstagram : @qirha_congo\n\nRestez informé de toutes nos offres et nouveautés.'),
            ),
            espacementWidget(height: 8),
            listLinkItem(context, label: 'Accessibilité', trailingLabel: '', actions: [], route: const CompteParametresAccessibilite()),
            listLinkItem(context, label: 'Qui sommes-nous', trailingLabel: '', actions: [], route: const CompteParametresQuiSommesNous()),
            listLinkItem(context, label: 'Mentions légales', trailingLabel: '', actions: [], route: const CompteParametresMentionLegale()),
            listLinkItem(context, label: 'Politique des retours', trailingLabel: '', actions: [], route: const PolitiqueRetours()),
            listLinkItem(context, label: "Conditions d'utilisation", trailingLabel: '', actions: [], route: const ConditionsUtilisation()),
            listLinkItem(context, label: 'Politique de confidentialité', trailingLabel: '', actions: [], route: const PolitiqueConfidentialite()),
            listLinkItem(context, label: 'Droit de propriété intellectuelle', trailingLabel: '', actions: [], route: const DroitsPropriete()),
            espacementWidget(height: 20),
            if (needToLogin == false)
              GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Déconnexion'),
                      content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
                        TextButton(
                          onPressed: () {
                            prefs.remove('utilisateur_id');
                            prefs.remove('access_token');
                            prefs.remove('nom_utilisateur');
                            prefs.remove('mobile');
                            Navigator.of(context).popUntil((route) => route.isFirst);
                          },
                          child: Text('Déconnecter', style: TextStyle(color: DANGER)),
                        ),
                      ],
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: WHITE,
                    border: Border.all(color: DANGER.withValues(alpha: 0.4)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: customText(
                      'Déconnexion',
                      style: TextStyle(fontSize: 14, color: DANGER, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            espacementWidget(height: 7),
            const Center(child: qirhaVersion()),
            espacementWidget(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _infoPage(BuildContext context, String title, String body) {
    return Scaffold(
      backgroundColor: WHITE,
      appBar: AppBar(
        backgroundColor: WHITE,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: const HeroIcon(HeroIcons.chevronLeft, size: 25),
        ),
        title: customText(title, style: TextStyle(fontSize: 17, color: DARK, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: customText(body, maxLines: 10000, style: TextStyle(fontSize: 13, color: DARK, height: 1.7)),
        ),
      ),
    );
  }
}
