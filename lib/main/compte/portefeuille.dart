import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';
import 'package:qirha/widgets/empty/empty_state.dart';

class ComptePortefeuille extends StatelessWidget {
  const ComptePortefeuille({super.key});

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
          'Portefeuille',
          style: TextStyle(fontSize: 17, color: DARK, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Carte solde
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(14),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [PRIMARY, PRIMARY.withValues(alpha: 0.75)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  customText('Solde disponible', style: const TextStyle(fontSize: 12, color: Colors.white70)),
                  espacementWidget(height: 8),
                  customText('0 XAF', style: const TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.w800)),
                  espacementWidget(height: 16),
                  Row(
                    children: [
                      _cardAction(HeroIcons.arrowDownTray, 'Recharger'),
                      const SizedBox(width: 10),
                      _cardAction(HeroIcons.arrowUpTray, 'Retirer'),
                      const SizedBox(width: 10),
                      _cardAction(HeroIcons.clock, 'Historique'),
                    ],
                  ),
                ],
              ),
            ),
            // Transactions
            Container(
              color: WHITE,
              child: const EmptyState(
                icon: HeroIcons.banknotes,
                title: 'Aucune transaction',
                subtitle: 'Vos transactions apparaîtront ici une fois que vous aurez rechargé votre portefeuille ou effectué un paiement.',
              ),
            ),
            espacementWidget(height: 10),
            // Info
            Container(
              color: WHITE,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      HeroIcon(HeroIcons.informationCircle, size: 16, color: PRIMARY),
                      const SizedBox(width: 6),
                      customText('À propos du portefeuille', style: TextStyle(fontSize: 13, color: DARK, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  espacementWidget(height: 8),
                  customText(
                    'Le portefeuille Qirha vous permet de stocker des fonds pour régler vos commandes plus rapidement. Les crédits du portefeuille sont valables 12 mois.',
                    maxLines: 10,
                    style: TextStyle(fontSize: 12, color: LIGHT, height: 1.5),
                  ),
                ],
              ),
            ),
            espacementWidget(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _cardAction(HeroIcons icon, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            HeroIcon(icon, size: 18, color: Colors.white),
            const SizedBox(height: 4),
            customText(label, style: const TextStyle(fontSize: 10, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

