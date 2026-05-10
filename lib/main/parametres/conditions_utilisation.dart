import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';

class ConditionsUtilisation extends StatelessWidget {
  const ConditionsUtilisation({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WHITE,
      appBar: AppBar(
        backgroundColor: WHITE,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: const HeroIcon(HeroIcons.chevronLeft, size: 25),
        ),
        title: customText(
          "Conditions d'utilisation",
          style: TextStyle(fontSize: 17, color: DARK, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _date('01 Janvier 2024'),
              _section('Acceptation des conditions', '''En accédant et en utilisant l'application Qirha, vous acceptez d'être lié par ces conditions d'utilisation. Si vous n'acceptez pas ces conditions, veuillez ne pas utiliser notre application.'''),
              _section('Description du service', '''Qirha est une plateforme de commerce électronique permettant aux utilisateurs d'acheter des produits en ligne et de se les faire livrer en République du Congo. Nous nous réservons le droit de modifier ou d'interrompre le service à tout moment.'''),
              _section('Inscription et compte', '''• Vous devez avoir au moins 18 ans pour créer un compte
• Vous êtes responsable de la confidentialité de votre mot de passe
• Vous êtes responsable de toutes les activités effectuées depuis votre compte
• Vous devez nous notifier immédiatement de toute utilisation non autorisée de votre compte'''),
              _section('Commandes et paiements', '''• Les prix sont indiqués en Francs CFA (XAF)
• Qirha se réserve le droit d'annuler toute commande en cas de stock insuffisant
• Le paiement doit être effectué avant l'expédition de la commande
• Toute tentative de fraude entraînera la suspension immédiate du compte'''),
              _section('Livraison', '''Les délais de livraison sont donnés à titre indicatif et peuvent varier selon votre localisation en République du Congo. Qirha ne peut être tenu responsable des retards causés par des événements de force majeure.'''),
              _section('Propriété intellectuelle', '''Tous les contenus présents sur Qirha (marques, logos, textes, images) sont la propriété exclusive de Qirha SARL et sont protégés par les lois en vigueur. Toute reproduction non autorisée est interdite.'''),
              _section('Limitation de responsabilité', '''Qirha ne saurait être tenu responsable de tout dommage indirect, accessoire ou consécutif résultant de l'utilisation ou de l'impossibilité d'utiliser nos services.'''),
              _section('Droit applicable', "Ces conditions sont régies par le droit congolais. Tout litige sera soumis aux tribunaux compétents de Brazzaville, République du Congo."),
              _section('Contact', 'Pour toute question :\nE-mail : contact@qirha.net\nTéléphone : +242'),
              espacementWidget(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _date(String date) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: customText('Mis à jour le $date', style: TextStyle(fontSize: 11, color: LIGHT)),
  );

  Widget _section(String title, String body) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        customText(title, style: TextStyle(fontSize: 14, color: DARK, fontWeight: FontWeight.w700)),
        espacementWidget(height: 8),
        customText(body, maxLines: 10000, style: TextStyle(fontSize: 12, color: DARK, height: 1.6)),
      ],
    ),
  );
}
