import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/widgets/cart_widget.dart';
import 'package:qirha/widgets/empty/empty_state.dart';
import 'package:qirha/widgets/promo_section.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';

class CompteHistorique extends StatefulWidget {
  const CompteHistorique({super.key});

  @override
  State<CompteHistorique> createState() => _CompteHistoriqueState();
}

class _CompteHistoriqueState extends State<CompteHistorique> {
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
          'Mon historique',
          style: TextStyle(
            fontSize: 17,
            color: DARK,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          MyCartWidget(size: 24, color: DARK),
          espacementWidget(width: 10),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            EmptyState(
              icon: HeroIcons.clock,
              title: 'Historique vide',
              subtitle: 'Les produits que vous consultez apparaîtront ici.',
              ctaLabel: 'Découvrir les produits',
              onCta: () => Navigator.of(context).pop(),
            ),
            const PromoSection(title: 'Vous aimerez peut-être'),
            espacementWidget(height: 40),
          ],
        ),
      ),
    );
  }
}
