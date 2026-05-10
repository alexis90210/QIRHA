import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';

class CompteRecrutement extends StatelessWidget {
  const CompteRecrutement({super.key});

  static const _postes = [
    _Poste('Livreur', 'Brazzaville / Pointe-Noire', 'Temps plein', HeroIcons.truck),
    _Poste('Agent commercial', 'Tout le Congo', 'Freelance', HeroIcons.briefcase),
    _Poste('Responsable entrepôt', 'Brazzaville', 'Temps plein', HeroIcons.buildingStorefront),
    _Poste('Développeur mobile', 'Remote', 'CDI', HeroIcons.devicePhoneMobile),
    _Poste('Service client', 'Brazzaville', 'Temps plein', HeroIcons.chatBubbleLeftRight),
  ];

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
          'Nous recrutons',
          style: TextStyle(fontSize: 17, color: DARK, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: PRIMARY,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const HeroIcon(HeroIcons.briefcase, size: 40, color: Colors.white),
                  espacementWidget(height: 10),
                  customText(
                    'Rejoignez l\'équipe Qirha',
                    style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.w800),
                  ),
                  espacementWidget(height: 8),
                  customText(
                    'Construisons ensemble le commerce en ligne de demain en République du Congo.',
                    maxLines: 4,
                    style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.85)),
                  ),
                ],
              ),
            ),
            espacementWidget(height: 10),
            Container(
              color: WHITE,
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
              child: customText(
                'Postes ouverts',
                style: TextStyle(fontSize: 14, color: DARK, fontWeight: FontWeight.w700),
              ),
            ),
            ...(_postes.map((p) => _posteTile(context, p))),
            espacementWidget(height: 10),
            Container(
              color: WHITE,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  customText('Candidature spontanée', style: TextStyle(fontSize: 14, color: DARK, fontWeight: FontWeight.w700)),
                  espacementWidget(height: 8),
                  customText(
                    'Vous ne trouvez pas le poste qui vous correspond ? Envoyez votre CV et lettre de motivation à :\n\nrecrutement@qirha.net',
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

  Widget _posteTile(BuildContext context, _Poste p) {
    return Container(
      color: WHITE,
      margin: const EdgeInsets.only(bottom: 1),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: INDIGO_LIGHT, borderRadius: BorderRadius.circular(10)),
            child: Center(child: HeroIcon(p.icon, size: 20, color: PRIMARY)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                customText(p.titre, style: TextStyle(fontSize: 14, color: DARK, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    HeroIcon(HeroIcons.mapPin, size: 12, color: LIGHT),
                    const SizedBox(width: 4),
                    customText(p.lieu, style: TextStyle(fontSize: 11, color: LIGHT)),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: PRIMARY.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: customText(p.type, style: TextStyle(fontSize: 10, color: PRIMARY)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          HeroIcon(HeroIcons.chevronRight, size: 14, color: LIGHT),
        ],
      ),
    );
  }
}

class _Poste {
  final String titre;
  final String lieu;
  final String type;
  final HeroIcons icon;
  const _Poste(this.titre, this.lieu, this.type, this.icon);
}
