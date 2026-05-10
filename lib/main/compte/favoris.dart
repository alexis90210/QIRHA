import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/api/services.dart';
import 'package:qirha/api/shared_preferences.dart';
import 'package:qirha/functions/util_functions.dart';
import 'package:qirha/main/produits/detail_produit.dart';
import 'package:qirha/model/all_model.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/images.dart';
import 'package:qirha/res/utils.dart';
import 'package:qirha/widgets/cart_widget.dart';
import 'package:qirha/widgets/empty/empty_state.dart';
import 'package:qirha/widgets/promo_section.dart';

class CompteFavoris extends StatefulWidget {
  const CompteFavoris({super.key});

  @override
  State<CompteFavoris> createState() => _CompteFavorisState();
}

class _CompteFavorisState extends State<CompteFavoris> {
  List<ProduitModel> _produits = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final uid = prefs.getString('utilisateur_id');
    if (uid == null) {
      setState(() => _loading = false);
      return;
    }
    final raw = await ApiServices().getFavorisOfUser(uid);
    if (!mounted) return;
    final List<ProduitModel> list = [];
    if (raw is List) {
      for (var f in raw) {
        try {
          list.add(ProduitModel(
            produit_id: f['produit_id'].toString(),
            nom: f['nom'],
            url_image: f['url_image'],
            est_en_promo: f['est_en_promo'],
            taux_reduction: parseDouble(f['taux_reduction']),
            prix_minimum: parseDouble(f['prix_minimum']),
            prix_promo: parseDouble(f['prix_promo']),
            prix_produit_id: f['prix_produit_id'].toString(),
            note_moyenne: (f['note_moyenne'] as num?)?.toDouble(),
            nombre_avis: f['nombre_avis'],
          ));
        } catch (_) {}
      }
    }
    setState(() {
      _produits = list;
      _loading = false;
    });
  }

  Future<void> _removeFavori(ProduitModel p) async {
    final uid = prefs.getString('utilisateur_id');
    if (uid == null) return;
    final check = await ApiServices().checkFavori(uid, p.produit_id ?? '');
    if (check != null && check['utilisateur_produit_favoris_id'] != null) {
      await ApiServices().deleteFavori(check['utilisateur_produit_favoris_id']);
    }
    setState(() => _produits.removeWhere((x) => x.produit_id == p.produit_id));
  }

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
          _loading ? 'Mes favoris' : 'Mes favoris (${_produits.length})',
          style: TextStyle(fontSize: 17, color: DARK, fontWeight: FontWeight.bold),
        ),
        actions: [MyCartWidget(size: 25, color: DARK), espacementWidget(width: 10)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              color: PRIMARY,
              child: _produits.isEmpty
                  ? SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        children: [
                          EmptyState(
                            icon: HeroIcons.heart,
                            title: 'Aucun favori',
                            subtitle: 'Vous n\'avez pas encore ajouté d\'article à vos favoris.\nAppuyez sur ♡ sur un produit pour commencer.',
                            ctaLabel: 'Découvrir les produits',
                            onCta: () => Navigator.of(context).pop(),
                          ),
                          const PromoSection(title: 'Vous aimerez peut-être'),
                          espacementWidget(height: 40),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                      itemCount: _produits.length,
                      itemBuilder: (_, i) => _favoriCard(_produits[i]),
                    ),
            ),
    );
  }

  Widget _favoriCard(ProduitModel p) {
    final bool enPromo = p.est_en_promo == true;
    final double prix = enPromo ? (p.prix_promo ?? p.prix_minimum ?? 0) : (p.prix_minimum ?? 0);

    return GestureDetector(
      onTap: () => CustomPageRoute(DetailProduit(produit: p), context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: WHITE,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: INDIGO_LIGHT),
        ),
        child: Row(
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(10)),
              child: FadeInImage.assetNetwork(
                placeholder: placeholder,
                image: (p.url_image ?? '').isNotEmpty ? p.url_image! : placeholder,
                width: 90,
                height: 90,
                fit: BoxFit.cover,
                imageErrorBuilder: (_, __, ___) => Image.asset(placeholder, width: 90, height: 90, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    customText(p.nom ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: DARK)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        customText(formatMoney(prix.toString()), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: PRIMARY)),
                        if (enPromo) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                            decoration: BoxDecoration(color: DANGER, borderRadius: BorderRadius.circular(4)),
                            child: customText('-${(p.taux_reduction ?? 0).toStringAsFixed(0)}%', style: const TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Supprimer
            GestureDetector(
              onTap: () => _removeFavori(p),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: HeroIcon(HeroIcons.heart, size: 22, color: DANGER, style: HeroIconStyle.solid),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
