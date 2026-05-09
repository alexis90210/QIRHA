// ignore_for_file: avoid_print, prefer_const_literals_to_create_immutables, prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:qirha/functions/util_functions.dart';
import 'package:qirha/res/constantes.dart';
import 'package:qirha/res/images.dart';

import 'package:qirha/api/services.dart';
import 'package:qirha/main/produits/produit_par_categorie.dart';
import 'package:qirha/model/all_model.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';
import 'package:qirha/widgets/app_bars.dart';

class ProduitParGroupe extends StatefulWidget {
  const ProduitParGroupe({
    super.key,
    required this.groupe,
    required this.typeView,
  });
  final GroupeCategorieModel groupe;
  final String typeView; //[HOT | DEFAULT]
  @override
  State<ProduitParGroupe> createState() => _ProduitParGroupeState();
}

class _ProduitParGroupeState extends State<ProduitParGroupe>
    with TickerProviderStateMixin {
  String currentTitle = '';

  var allGroupeCategories = [];
  getAllGroupeCategories() async {
    setState(() {
      allGroupeCategories = [];
    });

    var categories = await ApiServices().getCategoriesOfGroupe(
      widget.groupe.id.toString(),
    );

    categories.forEach(
      (data) => {
        setState(() {
          allGroupeCategories.add(
            CategorieModel(
              libelle: data['nom_categorie'],
              categorie_id: data['categorie_id'].toString(),
              img: data['image_categorie'],
            ),
          );
        }),
      },
    );
  }

  List<ProduitModel> allProduits = <ProduitModel>[];
  getProduitOfGroupe() async {
    setState(() {
      allProduits = [];
    });

    var produits = await ApiServices().getProduitOfGroupe(
      widget.groupe.id.toString(),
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

    // Produit of groupe [params]
    getAllGroupeCategories();
    getProduitOfGroupe();

    // Current title [current]
    // currentTitle = widget.groupe.groupe.toString();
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
                    Container(
                      width: MediaQuery.of(context).size.width,
                      decoration: BoxDecoration(
                        color: WHITE,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: categorieOfGroupe(),
                    ),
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

  //////////////////////////////////////////////////////
  ////         WIDGET FUNCTION SIDE                  ///
  //////////////////////////////////////////////////////

  // RIGHT FILTER

  Padding categorieOfGroupe() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            espacementWidget(width: 4),
            for (var index = 0; index < allGroupeCategories.length; index++)
              SizedBox(
                width: 80,
                height: 90,
                child: groupeCategorieItems(
                  index: 1,
                  img: demoPic,
                  text: allGroupeCategories[index].libelle.toString(),
                  press: () => {
                    CustomPageRoute(
                      ProduitParCategorie(
                        typeView: 'DEFAULT',
                        categorie: allGroupeCategories[index],
                      ),
                      context,
                    ),
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  GestureDetector groupeCategorieItems({
    required String img,
    required String text,
    required Function() press,
    required int index,
  }) {
    return GestureDetector(
      onTap: press,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadiusGeometry.circular(10),
            child: SizedBox(
              width: 43,
              child: FadeInImage.assetNetwork(
                placeholder: placeholder,
                image: pic,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(3),
            child: customCenterText(
              text,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 3,
              softWrap: true,
              style: TextStyle(fontSize: 11, color: DARK),
            ),
          ),
        ],
      ),
    );
  }
}
