import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/api/shared_preferences.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';

class CompteParrainage extends StatelessWidget {
  const CompteParrainage({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = prefs.getString('mobile') ?? '';
    final code = mobile.isNotEmpty ? 'QIRHA-${mobile.substring(mobile.length > 4 ? mobile.length - 4 : 0)}' : 'QIRHA-XXXX';

    return Scaffold(
      backgroundColor: GREY,
      appBar: AppBar(
        backgroundColor: WHITE,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: const HeroIcon(HeroIcons.chevronLeft, size: 25),
        ),
        title: customText(
          'Parrainer un ami',
          style: TextStyle(fontSize: 17, color: DARK, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Hero banner
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [PRIMARY, PRIMARY.withValues(alpha: 0.75)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
              child: Column(
                children: [
                  const HeroIcon(HeroIcons.userPlus, size: 48, color: Colors.white),
                  espacementWidget(height: 14),
                  customCenterText(
                    'Invitez vos amis, gagnez ensemble !',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.w800),
                  ),
                  espacementWidget(height: 10),
                  customCenterText(
                    'Parrainez un ami et bénéficiez tous les deux d\'avantages exclusifs sur vos prochaines commandes.',
                    maxLines: 4,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.85)),
                  ),
                ],
              ),
            ),
            espacementWidget(height: 16),
            // Comment ça marche
            Container(
              color: WHITE,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  customText('Comment ça marche ?', style: TextStyle(fontSize: 14, color: DARK, fontWeight: FontWeight.w700)),
                  espacementWidget(height: 16),
                  _step('1', HeroIcons.share, 'Partagez votre code', 'Envoyez votre code de parrainage à vos amis via WhatsApp, SMS ou tout autre moyen.'),
                  _divider(),
                  _step('2', HeroIcons.userPlus, 'Votre ami s\'inscrit', 'Votre filleul crée son compte Qirha en utilisant votre code de parrainage.'),
                  _divider(),
                  _step('3', HeroIcons.gift, 'Profitez des avantages', 'Dès sa première commande, vous bénéficiez tous les deux d\'une réduction exclusive.'),
                ],
              ),
            ),
            espacementWidget(height: 10),
            // Code de parrainage
            Container(
              color: WHITE,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  customText('Votre code de parrainage', style: TextStyle(fontSize: 14, color: DARK, fontWeight: FontWeight.w700)),
                  espacementWidget(height: 12),
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: code));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Code copié !'),
                          backgroundColor: PRIMARY,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                      decoration: BoxDecoration(
                        color: INDIGO_LIGHT,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: PRIMARY.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          customText(
                            code,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: PRIMARY,
                              letterSpacing: 3,
                            ),
                          ),
                          const SizedBox(width: 12),
                          HeroIcon(HeroIcons.clipboardDocument, size: 20, color: PRIMARY),
                        ],
                      ),
                    ),
                  ),
                  espacementWidget(height: 8),
                  customCenterText(
                    'Appuyez pour copier',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: LIGHT),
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

  Widget _step(String num, HeroIcons icon, String title, String body) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: PRIMARY, shape: BoxShape.circle),
            child: Center(
              child: customText(num, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                customText(title, style: TextStyle(fontSize: 13, color: DARK, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                customText(body, maxLines: 4, style: TextStyle(fontSize: 12, color: LIGHT, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Divider(height: 1, color: INDIGO_LIGHT),
  );
}
