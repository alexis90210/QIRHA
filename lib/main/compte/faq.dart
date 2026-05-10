import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';

class CompteFaq extends StatelessWidget {
  const CompteFaq({super.key});

  static const _items = [
    _FaqItem(
      q: 'Comment passer une commande ?',
      a: 'Parcourez les produits, choisissez un article, sélectionnez vos options (taille, couleur, etc.) puis appuyez sur "Ajouter au panier". Depuis votre panier, validez la commande en appuyant sur "Valider le panier".',
    ),
    _FaqItem(
      q: 'Quels sont les délais de livraison ?',
      a: 'Les délais varient selon votre localisation :\n• Brazzaville : 24-48h\n• Pointe-Noire : 48-72h\n• Autres villes : 3-7 jours ouvrés\nCes délais sont donnés à titre indicatif.',
    ),
    _FaqItem(
      q: 'Comment suivre ma commande ?',
      a: 'Rendez-vous dans l\'onglet "Commandes" de votre application. Vous y trouverez le statut en temps réel de chacune de vos commandes.',
    ),
    _FaqItem(
      q: 'Puis-je annuler ma commande ?',
      a: 'Vous pouvez annuler une commande uniquement si elle n\'a pas encore été expédiée. Contactez notre service client via la messagerie le plus tôt possible.',
    ),
    _FaqItem(
      q: 'Quels modes de paiement sont acceptés ?',
      a: 'Nous acceptons :\n• Paiement à la livraison (cash)\n• Mobile Money (MTN, Airtel)\n• Virement bancaire',
    ),
    _FaqItem(
      q: 'Comment retourner un article ?',
      a: 'Vous disposez de 7 jours après réception pour demander un retour. L\'article doit être dans son état d\'origine. Contactez notre support via la messagerie pour initier la procédure.',
    ),
    _FaqItem(
      q: 'Mon article est défectueux, que faire ?',
      a: 'Contactez immédiatement notre service client avec des photos du problème. Nous vous proposerons un remplacement ou un remboursement intégral, frais de retour à notre charge.',
    ),
    _FaqItem(
      q: 'Comment modifier mon mot de passe ?',
      a: 'Allez dans Paramètres → Mon Compte → Sécurité du compte pour modifier votre mot de passe.',
    ),
    _FaqItem(
      q: 'Comment supprimer mon compte ?',
      a: 'Allez dans Paramètres → Mon Compte → Sécurité du compte → Supprimer le compte. Attention : cette action est irréversible et effacera toutes vos données.',
    ),
    _FaqItem(
      q: 'L\'application ne fonctionne pas, que faire ?',
      a: 'Essayez les étapes suivantes :\n1. Vérifiez votre connexion internet\n2. Fermez et relancez l\'application\n3. Mettez à jour l\'application\n4. Si le problème persiste, contactez notre support.',
    ),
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
          'Questions fréquentes',
          style: TextStyle(fontSize: 17, color: DARK, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Container(
            color: PRIMARY,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                const HeroIcon(HeroIcons.questionMarkCircle, size: 20, color: Colors.white),
                const SizedBox(width: 8),
                customText(
                  'Trouvez rapidement une réponse à vos questions',
                  style: const TextStyle(fontSize: 12, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ...(_items.map((item) => _FaqTile(item: item))),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

class _FaqTile extends StatefulWidget {
  const _FaqTile({required this.item});
  final _FaqItem item;

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: WHITE,
      margin: const EdgeInsets.only(bottom: 1),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(() => _open = !_open),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: customText(
                      widget.item.q,
                      style: TextStyle(fontSize: 13, color: DARK, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 8),
                  HeroIcon(
                    _open ? HeroIcons.chevronUp : HeroIcons.chevronDown,
                    size: 16,
                    color: PRIMARY,
                  ),
                ],
              ),
            ),
          ),
          if (_open)
            Container(
              width: double.infinity,
              color: INDIGO_LIGHT,
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: customText(
                widget.item.a,
                maxLines: 100,
                style: TextStyle(fontSize: 12, color: DARK, height: 1.6),
              ),
            ),
        ],
      ),
    );
  }
}

class _FaqItem {
  final String q;
  final String a;
  const _FaqItem({required this.q, required this.a});
}
