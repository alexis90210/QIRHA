import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/api/services.dart';
import 'package:qirha/functions/util_functions.dart';
import 'package:qirha/main/produits/detail_produit.dart';
import 'package:qirha/model/all_model.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/images.dart';
import 'package:qirha/res/utils.dart';

class PromoSection extends StatefulWidget {
  const PromoSection({super.key, this.title = 'Promotions du moment'});
  final String title;

  @override
  State<PromoSection> createState() => _PromoSectionState();
}

class _PromoSectionState extends State<PromoSection> {
  List<ProduitModel> _produits = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final raw = await ApiServices().getProduits();
    if (!mounted) return;
    final List<ProduitModel> promos = [];
    for (var p in raw) {
      if (p['est_en_promo'] == true) {
        promos.add(ProduitModel(
          produit_id: p['produit_id'].toString(),
          nom: p['nom'],
          url_image: p['url_image'],
          est_en_promo: p['est_en_promo'],
          taux_reduction: parseDouble(p['taux_reduction']),
          prix_minimum: parseDouble(p['prix_minimum']),
          prix_promo: parseDouble(p['prix_promo']),
          prix_produit_id: p['prix_produit_id'].toString(),
          note_moyenne: (p['note_moyenne'] as num?)?.toDouble(),
          nombre_avis: p['nombre_avis'],
        ));
        if (promos.length >= 12) break;
      }
    }
    setState(() {
      _produits = promos;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const SizedBox.shrink();
    if (_produits.isEmpty) return const SizedBox.shrink();

    return Container(
      color: WHITE,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header accrocheur
          Container(
            color: PRIMARY,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                HeroIcon(HeroIcons.bolt, size: 16, color: STAR_COLOR, style: HeroIconStyle.solid),
                const SizedBox(width: 6),
                Expanded(
                  child: customText(
                    widget.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                customText(
                  'Ne ratez pas ces offres !',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          // Scroll horizontal des produits
          SizedBox(
            height: 190,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              itemCount: _produits.length,
              itemBuilder: (_, i) => _PromoCard(produit: _produits[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.produit});
  final ProduitModel produit;

  @override
  Widget build(BuildContext context) {
    final bool enPromo = produit.est_en_promo == true;
    final double prix = produit.prix_minimum ?? 0;
    final double promo = produit.prix_promo ?? prix;

    return GestureDetector(
      onTap: () => CustomPageRoute(DetailProduit(produit: produit), context),
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: WHITE,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: INDIGO_LIGHT, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: FadeInImage.assetNetwork(
                    placeholder: placeholder,
                    image: (produit.url_image ?? '').isNotEmpty
                        ? produit.url_image!
                        : placeholder,
                    width: 120,
                    height: 100,
                    fit: BoxFit.cover,
                    imageErrorBuilder: (_, __, ___) =>
                        Image.asset(placeholder, width: 120, height: 100, fit: BoxFit.cover),
                  ),
                ),
                if (enPromo)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: DANGER,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: customText(
                        '-${((produit.taux_reduction ?? 0)).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    customText(
                      produit.nom ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10, color: DARK, height: 1.3),
                    ),
                    const Spacer(),
                    customText(
                      formatMoney(enPromo ? promo.toString() : prix.toString()),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: PRIMARY,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

