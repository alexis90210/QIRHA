import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';

class PolitiqueConfidentialite extends StatelessWidget {
  const PolitiqueConfidentialite({super.key});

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
          'Politique de confidentialité',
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
              _section('Collecte des données', '''Nous collectons les informations que vous nous fournissez lors de l'inscription :
• Numéro de téléphone
• Nom d'utilisateur
• Adresse de livraison
• Historique de commandes

Nous collectons également automatiquement des données techniques (type d'appareil, version de l'OS, adresse IP) à des fins d'amélioration du service.'''),
              _section('Utilisation des données', '''Vos données personnelles sont utilisées pour :
• Traiter et livrer vos commandes
• Communiquer avec vous sur l'état de vos commandes
• Améliorer nos services et personnaliser votre expérience
• Vous envoyer des offres promotionnelles (si vous y avez consenti)
• Prévenir la fraude et assurer la sécurité de la plateforme'''),
              _section('Partage des données', '''Vos données ne sont jamais vendues à des tiers. Elles peuvent être partagées avec :
• Nos partenaires logistiques pour la livraison
• Les prestataires de paiement
• Les autorités compétentes en cas d'obligation légale'''),
              _section('Conservation des données', 'Vos données sont conservées pendant toute la durée de votre relation avec Qirha, puis pendant 5 ans après la clôture de votre compte conformément aux obligations légales.'),
              _section('Vos droits', '''Conformément à la réglementation en vigueur, vous disposez des droits suivants :
• Droit d'accès à vos données personnelles
• Droit de rectification des données inexactes
• Droit à l'effacement (droit à l'oubli)
• Droit d'opposition au traitement
• Droit à la portabilité des données

Pour exercer ces droits, contactez-nous à : contact@qirha.net'''),
              _section('Sécurité', 'Nous mettons en œuvre des mesures de sécurité techniques et organisationnelles appropriées pour protéger vos données contre tout accès non autorisé, perte ou destruction.'),
              _section('Cookies', 'Notre application utilise des technologies similaires aux cookies pour améliorer votre expérience. Vous pouvez désactiver ces technologies dans les paramètres de votre appareil.'),
              _section('Contact', 'Délégué à la Protection des Données :\nE-mail : contact@qirha.net\nTéléphone : +242'),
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
