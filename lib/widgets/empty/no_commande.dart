import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/widgets/empty/empty_state.dart';

class NoCommandeWidget extends StatelessWidget {
  const NoCommandeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: HeroIcons.shoppingBag,
      title: 'Aucune commande',
      subtitle: 'Vous n\'avez pas encore passé de commande.\nAchetez et suivez vos commandes ici.',
      ctaLabel: 'Acheter maintenant',
      onCta: () => Navigator.of(context).popUntil((route) => route.isFirst),
    );
  }
}
