import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/main/messagerie/discussions.dart';
import 'package:qirha/main/compte/notifications.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';
import 'package:qirha/widgets/cart_widget.dart';
import 'package:qirha/widgets/empty/empty_state.dart';

class MessagerieScreen extends StatefulWidget {
  const MessagerieScreen({super.key});

  @override
  State<MessagerieScreen> createState() => _MessagerieScreenState();
}

class _MessagerieScreenState extends State<MessagerieScreen> with TickerProviderStateMixin {
  late final TabController _tabController;

  final List<Tab> _tabs = const [
    Tab(icon: HeroIcon(HeroIcons.chatBubbleLeftRight), text: 'Messages'),
    Tab(icon: HeroIcon(HeroIcons.bell), text: 'Alertes'),
    Tab(icon: HeroIcon(HeroIcons.megaphone), text: 'Promotions'),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: WHITE,
        automaticallyImplyLeading: false,
        title: customText('Messagerie', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
        actions: [
          MyCartWidget(size: 25, color: DARK),
          espacementWidget(width: 20),
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: const HeroIcon(HeroIcons.arrowRightOnRectangle, size: 25),
          ),
          espacementWidget(width: 14),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: _tabs,
          labelColor: PRIMARY,
          unselectedLabelColor: LIGHT,
          indicatorColor: PRIMARY,
          labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          const MessagerieDiscussions(),
          _alertesTab(),
          _promotionsTab(),
        ],
      ),
    );
  }

  Widget _alertesTab() {
    final alertes = [
      _Alerte(HeroIcons.shoppingBag, PRIMARY, 'Commande confirmée', 'Votre dernière commande a été confirmée et est en cours de préparation.', 'Il y a 2h'),
      _Alerte(HeroIcons.truck, const Color(0xFF2E7D32), 'Commande expédiée', 'Votre colis est en route ! Livraison estimée sous 24-48h.', 'Il y a 1 jour'),
      _Alerte(HeroIcons.checkCircle, const Color(0xFF1565C0), 'Compte vérifié', 'Votre compte Qirha a été vérifié avec succès.', 'Il y a 3 jours'),
    ];

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: alertes.length,
      separatorBuilder: (_, __) => const SizedBox(height: 1),
      itemBuilder: (_, i) {
        final a = alertes[i];
        return Container(
          color: WHITE,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: a.color.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Center(child: HeroIcon(a.icon, size: 18, color: a.color)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        customText(a.titre, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: DARK)),
                        customText(a.time, style: TextStyle(fontSize: 10, color: LIGHT)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    customText(a.body, maxLines: 3, style: TextStyle(fontSize: 12, color: LIGHT, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _promotionsTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: PRIMARY,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                const HeroIcon(HeroIcons.bolt, size: 18, color: Colors.white),
                const SizedBox(width: 8),
                customText('Offres et promotions exclusives', style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          EmptyState(
            icon: HeroIcons.tag,
            title: 'Aucune promotion active',
            subtitle: 'Abonnez-vous aux notifications pour recevoir nos meilleures offres en avant-première.',
            ctaLabel: 'Activer les notifications',
            onCta: () => CustomPageRoute(const CompteNotifications(), context),
          ),
        ],
      ),
    );
  }
}

class _Alerte {
  final HeroIcons icon;
  final Color color;
  final String titre;
  final String body;
  final String time;
  const _Alerte(this.icon, this.color, this.titre, this.body, this.time);
}
