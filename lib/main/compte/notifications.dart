import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';
import 'package:qirha/widgets/empty/empty_state.dart';

class CompteNotifications extends StatefulWidget {
  const CompteNotifications({super.key});

  @override
  State<CompteNotifications> createState() => _CompteNotificationsState();
}

class _CompteNotificationsState extends State<CompteNotifications> {
  final List<_Notif> _notifs = const [
    _Notif(
      icon: HeroIcons.shoppingBag,
      color: Color(0xFF283593),
      title: 'Commande confirmée',
      body: 'Votre commande a été confirmée et est en cours de préparation.',
      time: 'Il y a 2h',
    ),
    _Notif(
      icon: HeroIcons.truck,
      color: Color(0xFF2E7D32),
      title: 'Commande expédiée',
      body: 'Votre colis est en route ! Livraison estimée sous 24-48h.',
      time: 'Il y a 1 jour',
    ),
    _Notif(
      icon: HeroIcons.bolt,
      color: Color(0xFFE53935),
      title: 'Promotion flash',
      body: 'Jusqu\'à -50% sur une sélection de produits. Offre valable 24h !',
      time: 'Il y a 2 jours',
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
          'Notifications',
          style: TextStyle(fontSize: 17, color: DARK, fontWeight: FontWeight.bold),
        ),
        actions: [
          GestureDetector(
            onTap: () => setState(() => _notifs.clear()),
            child: Padding(
              padding: const EdgeInsets.only(right: 14),
              child: customText('Tout lire', style: TextStyle(fontSize: 12, color: PRIMARY)),
            ),
          ),
        ],
      ),
      body: _notifs.isEmpty
          ? const Center(
              child: EmptyState(
                icon: HeroIcons.bell,
                title: 'Aucune notification',
                subtitle: 'Vous n\'avez pas encore de notifications.\nVos alertes commandes et promotions apparaîtront ici.',
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _notifs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 1),
              itemBuilder: (_, i) => _notifTile(_notifs[i]),
            ),
    );
  }

  Widget _notifTile(_Notif n) {
    return Container(
      color: WHITE,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: n.color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Center(child: HeroIcon(n.icon, size: 18, color: n.color)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    customText(n.title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: DARK)),
                    customText(n.time, style: TextStyle(fontSize: 10, color: LIGHT)),
                  ],
                ),
                const SizedBox(height: 4),
                customText(n.body, maxLines: 3, style: TextStyle(fontSize: 12, color: LIGHT, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Notif {
  final HeroIcons icon;
  final Color color;
  final String title;
  final String body;
  final String time;
  const _Notif({required this.icon, required this.color, required this.title, required this.body, required this.time});
}
