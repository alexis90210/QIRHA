import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/api/shared_preferences.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';

class CompteParametresSecuriteCompte extends StatelessWidget {
  const CompteParametresSecuriteCompte({super.key});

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
          'Sécurité du compte',
          style: TextStyle(fontSize: 17, color: DARK, fontWeight: FontWeight.bold),
        ),
        actions: [espacementWidget(width: 10)],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            espacementWidget(height: 8),
            // Changer mot de passe
            _actionItem(
              context,
              icon: HeroIcons.key,
              iconColor: PRIMARY,
              label: 'Changer le mot de passe',
              subtitle: 'Modifier votre mot de passe actuel',
              onTap: () => _showChangeMdp(context),
            ),
            const SizedBox(height: 1),
            // Geler le compte
            _actionItem(
              context,
              icon: HeroIcons.pauseCircle,
              iconColor: ORANGE,
              label: 'Geler le compte',
              subtitle: 'Suspendre temporairement votre compte',
              onTap: () => _confirmAction(
                context,
                title: 'Geler le compte',
                message: 'Votre compte sera suspendu temporairement. Vous pourrez le réactiver en vous reconnectant. Continuer ?',
                confirmLabel: 'Geler',
                confirmColor: ORANGE,
                onConfirm: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: const Text('Demande envoyée au support.'), backgroundColor: ORANGE),
                  );
                },
              ),
            ),
            espacementWidget(height: 16),
            // Zone danger
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: DANGER.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(8),
                color: DANGER.withValues(alpha: 0.04),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      HeroIcon(HeroIcons.exclamationTriangle, size: 16, color: DANGER),
                      const SizedBox(width: 6),
                      customText('Zone dangereuse', style: TextStyle(fontSize: 13, color: DANGER, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  espacementWidget(height: 12),
                  GestureDetector(
                    onTap: () => _confirmAction(
                      context,
                      title: 'Supprimer le compte',
                      message: 'Cette action est irréversible. Toutes vos données (commandes, favoris, historique) seront définitivement supprimées. Êtes-vous absolument certain ?',
                      confirmLabel: 'Supprimer définitivement',
                      confirmColor: DANGER,
                      onConfirm: () {
                        prefs.clear();
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                      decoration: BoxDecoration(
                        color: WHITE,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: DANGER.withValues(alpha: 0.5)),
                      ),
                      child: Row(
                        children: [
                          HeroIcon(HeroIcons.trash, size: 18, color: DANGER),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                customText('Supprimer le compte', style: TextStyle(fontSize: 13, color: DANGER, fontWeight: FontWeight.w600)),
                                customText('Action irréversible — toutes vos données seront effacées', style: TextStyle(fontSize: 11, color: LIGHT)),
                              ],
                            ),
                          ),
                          HeroIcon(HeroIcons.chevronRight, size: 14, color: DANGER),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            espacementWidget(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _actionItem(BuildContext context, {
    required HeroIcons icon,
    required Color iconColor,
    required String label,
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
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: Center(child: HeroIcon(icon, size: 18, color: iconColor)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  customText(label, style: TextStyle(fontSize: 13, color: DARK, fontWeight: FontWeight.w600)),
                  customText(subtitle, style: TextStyle(fontSize: 11, color: LIGHT)),
                ],
              ),
            ),
            HeroIcon(HeroIcons.chevronRight, size: 14, color: LIGHT),
          ],
        ),
      ),
    );
  }

  void _confirmAction(BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    required Color confirmColor,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message, style: const TextStyle(fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          TextButton(
            onPressed: onConfirm,
            child: Text(confirmLabel, style: TextStyle(color: confirmColor, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showChangeMdp(BuildContext context) {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              customText('Changer le mot de passe', style: TextStyle(fontSize: 16, color: DARK, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              _mdpField('Mot de passe actuel', oldCtrl),
              const SizedBox(height: 10),
              _mdpField('Nouveau mot de passe', newCtrl),
              const SizedBox(height: 10),
              _mdpField('Confirmer le nouveau mot de passe', confirmCtrl),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: PRIMARY, padding: const EdgeInsets.symmetric(vertical: 14)),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Confirmer', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mdpField(String hint, TextEditingController ctrl) {
    return TextField(
      controller: ctrl,
      obscureText: true,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }
}
