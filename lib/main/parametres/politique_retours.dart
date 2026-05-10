import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';

class PolitiqueRetours extends StatelessWidget {
  const PolitiqueRetours({super.key});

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
          'Politique des retours',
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
              _section('Délai de retour', '''Vous disposez de 7 jours calendaires à compter de la réception de votre commande pour retourner un article. Passé ce délai, aucun retour ne pourra être accepté.'''),
              _section('Conditions de retour', '''Pour être éligible à un retour, l'article doit :
• Être dans son état d'origine, non utilisé
• Être dans son emballage d'origine
• Être accompagné du bon de commande ou de la preuve d'achat
• Ne pas faire partie des articles non retournables (voir ci-dessous)'''),
              _section('Articles non retournables', '''Les articles suivants ne peuvent pas être retournés :
• Articles en promotion ou soldés
• Articles personnalisés ou sur mesure
• Articles d'hygiène et de beauté une fois ouverts
• Produits périssables'''),
              _section('Procédure de retour', '''1. Contactez notre service client via la messagerie de l'application
2. Indiquez votre numéro de commande et le motif du retour
3. Notre équipe vous communique l'adresse de retour sous 24h
4. Expédiez l'article à vos frais
5. Une fois l'article reçu et vérifié, le remboursement est traité sous 5-7 jours ouvrés'''),
              _section('Remboursement', '''Le remboursement est effectué sur le même moyen de paiement utilisé lors de la commande. Les frais de livraison ne sont pas remboursés sauf en cas d'erreur de notre part ou d'article défectueux.'''),
              _section('Contact', 'Pour toute question relative à notre politique de retours :\nE-mail : contact@qirha.net\nTéléphone : +242'),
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
