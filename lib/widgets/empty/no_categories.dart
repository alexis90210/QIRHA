import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/widgets/empty/empty_state.dart';

class NoCategorieWidget extends StatelessWidget {
  const NoCategorieWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: HeroIcons.tag,
      title: 'Aucune catégorie',
      subtitle: 'L\'équipe Qirha travaille sans relâche pour vous garantir une meilleure expérience.',
    );
  }
}
