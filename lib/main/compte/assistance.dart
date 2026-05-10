import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/main/messagerie/main_screen.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';

class CompteAssistance extends StatelessWidget {
  const CompteAssistance({super.key});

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
          'Assistance',
          style: TextStyle(fontSize: 17, color: DARK, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Banner
            Container(
              width: double.infinity,
              color: PRIMARY,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const HeroIcon(HeroIcons.lifebuoy, size: 36, color: Colors.white),
                  espacementWidget(height: 10),
                  customText(
                    'Comment pouvons-nous vous aider ?',
                    style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                  espacementWidget(height: 6),
                  customText(
                    'Notre équipe est disponible 7j/7 pour répondre à vos questions.',
                    maxLines: 3,
                    style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.8)),
                  ),
                ],
              ),
            ),
            espacementWidget(height: 10),
            // CTA messagerie
            _actionCard(
              context,
              icon: HeroIcons.chatBubbleLeftRight,
              iconColor: PRIMARY,
              title: 'Messagerie en direct',
              subtitle: 'Chattez avec un agent Qirha',
              onTap: () => CustomPageRoute(const MessagerieScreen(), context),
            ),
            const SizedBox(height: 1),
            _actionCard(
              context,
              icon: HeroIcons.phoneArrowUpRight,
              iconColor: const Color(0xFF2E7D32),
              title: 'Nous appeler',
              subtitle: '+242 XX XXX XXXX',
              onTap: () {},
            ),
            const SizedBox(height: 1),
            _actionCard(
              context,
              icon: HeroIcons.envelope,
              iconColor: const Color(0xFFE65100),
              title: 'Envoyer un e-mail',
              subtitle: 'contact@qirha.net',
              onTap: () {},
            ),
            espacementWidget(height: 10),
            // Topics rapides
            Container(
              color: WHITE,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  customText('Sujets fréquents', style: TextStyle(fontSize: 14, color: DARK, fontWeight: FontWeight.w700)),
                  espacementWidget(height: 12),
                  _topic(context, HeroIcons.shoppingBag, 'Suivi de commande'),
                  _topic(context, HeroIcons.arrowUturnLeft, 'Retourner un article'),
                  _topic(context, HeroIcons.banknotes, 'Remboursement'),
                  _topic(context, HeroIcons.truck, 'Problème de livraison'),
                  _topic(context, HeroIcons.shieldCheck, 'Sécurité du compte'),
                ],
              ),
            ),
            espacementWidget(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _actionCard(BuildContext context, {
    required HeroIcons icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: WHITE,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(child: HeroIcon(icon, size: 20, color: iconColor)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  customText(title, style: TextStyle(fontSize: 14, color: DARK, fontWeight: FontWeight.w600)),
                  customText(subtitle, style: TextStyle(fontSize: 12, color: LIGHT)),
                ],
              ),
            ),
            HeroIcon(HeroIcons.chevronRight, size: 14, color: LIGHT),
          ],
        ),
      ),
    );
  }

  Widget _topic(BuildContext context, HeroIcons icon, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          HeroIcon(icon, size: 16, color: PRIMARY),
          const SizedBox(width: 10),
          customText(label, style: TextStyle(fontSize: 13, color: DARK)),
          const Spacer(),
          HeroIcon(HeroIcons.chevronRight, size: 13, color: LIGHT),
        ],
      ),
    );
  }
}
