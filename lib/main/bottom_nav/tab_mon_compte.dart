// ignore_for_file: non_constant_identifier_names

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/api/shared_preferences.dart';
import 'package:qirha/main/compte/assistance.dart';
import 'package:qirha/main/compte/faq.dart';
import 'package:qirha/main/compte/favoris.dart';
import 'package:qirha/main/compte/historique.dart';
import 'package:qirha/main/compte/notifications.dart';
import 'package:qirha/main/compte/parrainage.dart';
import 'package:qirha/main/compte/portefeuille.dart';
import 'package:qirha/main/compte/recrutement.dart';
import 'package:qirha/main/compte/souscriptions.dart';
import 'package:qirha/main/parametres/parametres.dart';
import 'package:qirha/main/bottom_nav/tab_mes_commandes.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';
import 'package:qirha/widgets/need_to_login.dart';
import 'package:qirha/widgets/promo_section.dart';

class TabMonCompteScreen extends StatefulWidget {
  const TabMonCompteScreen({super.key});

  @override
  State<TabMonCompteScreen> createState() => _TabMonCompteScreenState();
}

class _TabMonCompteScreenState extends State<TabMonCompteScreen> {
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
      appBar: _compteAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            if (needToLogin == false)
              Container(
                color: WHITE,
                padding: const EdgeInsets.all(8),
                width: MediaQuery.of(context).size.width,
                child: Wrap(
                  alignment: WrapAlignment.spaceEvenly,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    iconLabelledItem(icon: HeroIcons.heart, text: 'Favoris', onTap: () => CustomPageRoute(const CompteFavoris(), context)),
                    iconLabelledItem(icon: HeroIcons.calendar, text: 'Historique', onTap: () => CustomPageRoute(const CompteHistorique(), context)),
                    iconLabelledItem(icon: HeroIcons.gift, text: 'Offrir un cadeau', onTap: () => _comingSoon(context, 'Offrir un cadeau')),
                    iconLabelledItem(icon: HeroIcons.banknotes, text: 'Portefeuille', onTap: () => CustomPageRoute(const ComptePortefeuille(), context)),
                  ],
                ),
              ),
            espacementWidget(height: 10),
            (needToLogin == true)
                ? Container(
                    margin: const EdgeInsets.symmetric(vertical: 40),
                    child: requestLogin(context),
                  )
                : (needToLogin == false
                    ? const SizedBox()
                    : const Center(child: CircularProgressIndicator())),
            if (needToLogin == false) mesCommandeView(context),
            espacementWidget(height: 10),
            nosServicesView(context),
            espacementWidget(height: 10),
            const PromoSection(title: 'Profitez de ces offres !'),
            espacementWidget(height: 40),
          ],
        ),
      ),
    );
  }

  void _comingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature — bientôt disponible !'),
        backgroundColor: PRIMARY,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Container nosServicesView(BuildContext context) {
    return Container(
      color: WHITE,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                customText('Autres', style: TextStyle(fontSize: 15, color: DARK, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Container(
            color: WHITE,
            padding: const EdgeInsets.all(8),
            width: MediaQuery.of(context).size.width,
            child: Wrap(
              alignment: WrapAlignment.spaceEvenly,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                iconLabelledItem(icon: HeroIcons.signal, text: 'Nous recrutons', onTap: () => CustomPageRoute(const CompteRecrutement(), context)),
                iconLabelledItem(
                  icon: HeroIcons.user,
                  text: 'Inscription',
                  onTap: () => triggerAuthentification(context),
                ),
                iconLabelledItem(icon: HeroIcons.phoneArrowUpRight, text: 'Assistance', onTap: () => CustomPageRoute(const CompteAssistance(), context)),
                iconLabelledItem(icon: HeroIcons.rss, text: 'Souscription E-mail', onTap: () => CustomPageRoute(const CompteSouscriptionsEmail(), context)),
                iconLabelledItem(
                  icon: HeroIcons.envelope,
                  text: 'Commentaires',
                  onTap: () => CustomPageRoute(const CompteAssistance(), context),
                ),
                iconLabelledItem(
                  icon: HeroIcons.share,
                  text: 'Partager',
                  onTap: () {
                    Clipboard.setData(const ClipboardData(text: 'Téléchargez Qirha — votre marketplace de confiance au Congo !'));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: const Text('Lien copié dans le presse-papiers !'), backgroundColor: PRIMARY),
                    );
                  },
                ),
                iconLabelledItem(icon: HeroIcons.chatBubbleLeftRight, text: 'FAQ', onTap: () => CustomPageRoute(const CompteFaq(), context)),
                iconLabelledItem(icon: HeroIcons.userPlus, text: 'Parrainer', onTap: () => CustomPageRoute(const CompteParrainage(), context)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Container mesCommandeView(BuildContext context) {
    return Container(
      color: WHITE,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                customText('Mes commandes', style: TextStyle(fontSize: 15, color: DARK, fontWeight: FontWeight.bold)),
                GestureDetector(
                  onTap: () => CustomPageRoute(const TabMesCommandesScreen(initialIndex: 0, canReturn: true), context),
                  child: Row(
                    children: [
                      customText('Toutes les commandes', style: TextStyle(fontSize: 12, color: DARK)),
                      espacementWidget(width: 5),
                      const HeroIcon(HeroIcons.chevronRight, size: 14),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            color: WHITE,
            padding: const EdgeInsets.all(8),
            width: MediaQuery.of(context).size.width,
            child: Wrap(
              alignment: WrapAlignment.spaceEvenly,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                iconLabelledItem(icon: HeroIcons.wallet, text: 'Non Payée', onTap: () => CustomPageRoute(const TabMesCommandesScreen(initialIndex: 1, canReturn: true), context)),
                iconLabelledItem(icon: HeroIcons.arrowLeftOnRectangle, text: 'Préparation', onTap: () => CustomPageRoute(const TabMesCommandesScreen(initialIndex: 2, canReturn: true), context)),
                iconLabelledItem(icon: HeroIcons.truck, text: 'Expédié', onTap: () => CustomPageRoute(const TabMesCommandesScreen(initialIndex: 3, canReturn: true), context)),
                iconLabelledItem(icon: HeroIcons.envelopeOpen, text: 'Donner un avis', onTap: () => CustomPageRoute(const TabMesCommandesScreen(initialIndex: 4, canReturn: true), context)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  GestureDetector iconLabelledItem({required HeroIcons icon, required String text, Function()? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 85,
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              HeroIcon(icon, size: 24),
              espacementWidget(height: 4),
              Center(
                child: customCenterText(
                  text,
                  softWrap: true,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: DARK),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _compteAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: WHITE,
      title: customText(
        needToLogin == false
            ? 'Bonjour, ${prefs.getString('nom_utilisateur') ?? prefs.getString('mobile') ?? 'vous'} !'
            : 'Bonjour, cher.e visiteur.e',
        style: TextStyle(fontSize: 17, color: DARK, fontWeight: FontWeight.bold),
      ),
      actions: [
        GestureDetector(
          onTap: () {
            Clipboard.setData(const ClipboardData(text: 'Téléchargez Qirha — votre marketplace de confiance au Congo !'));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: const Text('Lien copié !'), backgroundColor: PRIMARY),
            );
          },
          child: const HeroIcon(HeroIcons.share, size: 21),
        ),
        espacementWidget(width: 15),
        GestureDetector(
          onTap: () => CustomPageRoute(const CompteNotifications(), context),
          child: const HeroIcon(HeroIcons.bellAlert, size: 21),
        ),
        espacementWidget(width: 15),
        GestureDetector(
          onTap: () => CustomPageRoute(const CompteParametres(), context),
          child: const HeroIcon(HeroIcons.cog8Tooth, size: 21),
        ),
        espacementWidget(width: 15),
      ],
    );
  }
}
