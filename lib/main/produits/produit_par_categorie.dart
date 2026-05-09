// ignore_for_file: avoid_print, prefer_const_literals_to_create_immutables, prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:qirha/functions/util_functions.dart';

import 'package:qirha/api/services.dart';
import 'package:qirha/model/all_model.dart';
import 'package:qirha/res/utils.dart';
import 'package:qirha/widgets/app_bars.dart';

class ProduitParCategorie extends StatefulWidget {
  const ProduitParCategorie({
    super.key,
    required this.categorie,
    required this.typeView,
  });
  final CategorieModel categorie;
  final String typeView; //[HOT | DEFAULT]
  @override
  State<ProduitParCategorie> createState() => _ProduitParCategorieState();
}

class _ProduitParCategorieState extends State<ProduitParCategorie>
    with TickerProviderStateMixin {
  String currentTitle = '';

  List<ProduitModel> allProduits = <ProduitModel>[];
  getProduitOfCategorie() async {
    setState(() {
      allProduits = [];
    });

    var produits = await ApiServices().getProduitOfCategorie(
      widget.categorie.categorie_id.toString(),
    );

    produits.forEach((produit) {
      setState(() {
        allProduits.add(
          ProduitModel(
            nom: produit['nom'],
            url_image: produit['url_image'],
            status: produit['status'],
            description: produit['description'],
            est_en_promo: produit['est_en_promo'],
            taux_reduction: parseDouble(produit['taux_reduction']),
            prix_promo: parseDouble(produit['prix_promo']),
            prix_minimum: parseDouble(produit['prix_minimum']),
            cree_le: produit['cree_le'],
            date_fin: produit['date_fin'],
            fournisseur_id: produit['fournisseur_id'].toString(),
            nom_fournisseur: produit['nom_fournisseur'],
            produit_id: produit['produit_id'].toString(),
            prix_produit_id: produit['prix_produit_id'].toString(),
          ),
        );
      });
    });
  }

  @override
  void initState() {
    super.initState();

    // Produit of categorie [params]
    getProduitOfCategorie();

    // Current title [current]
    currentTitle = widget.categorie.libelle.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white.withAlpha(240),
      body: IconTheme(
        data: const IconThemeData(color: Colors.black),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MyAppBar(context, canReturn: true, backgroundColor: Colors.white),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    espacementWidget(height: 10),
                    produitView(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Column produitView(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: StaggeredGrid.count(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 12,
            children: [
              for (var i = 0; i < allProduits.length; i++)
                ProduitCardView(context, produit: allProduits[i]),
            ],
          ),
        ),
        espacementWidget(height: 50),
      ],
    );
  }
}
