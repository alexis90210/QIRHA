// ignore_for_file: avoid_print, prefer_const_literals_to_create_immutables, prefer_const_constructors

import 'package:carousel_slider/carousel_controller.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/functions/util_functions.dart';
import 'package:qirha/main/produits/produit_par_groupe.dart';
import 'package:qirha/model/all_model.dart';
import 'package:qirha/res/constantes.dart';
import 'package:qirha/res/images.dart';
import 'package:qirha/api/services.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';

class TabLayout extends StatefulWidget {
  const TabLayout({super.key, required this.mainCategorie});
  final MainCategorieModel mainCategorie;

  @override
  State<TabLayout> createState() => _TabLayoutState();
}

class _TabLayoutState extends State<TabLayout> with TickerProviderStateMixin {
  final ScrollController _mainScrollController = ScrollController();

  final List<MainCarouselModel> imageList = <MainCarouselModel>[
    MainCarouselModel(img: banner_1),
    MainCarouselModel(img: banner_3),
    MainCarouselModel(img: banner_4),
    MainCarouselModel(img: banner_5),
  ];

  int _currentCarouselBannerIndex = 0;

  final CarouselSliderController _controllerSlider = CarouselSliderController();

  double currentScrollPosition = 0;

  String currentTitle = '';

  Future<void> _handleRefresh() async {
    await Future.delayed(const Duration(seconds: 5));
    setState(() {});
  }

  List<ProduitModel> allProduits = <ProduitModel>[];
  getProduitOfMainCategorie({groupe_id = 0}) async {
    setState(() {
      allProduits = [];
    });

    var produits = [];

    if (groupe_id == 0) {
      produits = await ApiServices().getProduitOfMainCategorie(
        widget.mainCategorie.main_categorie_id,
      );
    } else {
      produits = await ApiServices().getProduitOfGroupe(groupe_id);
    }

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

  List<GroupeCategorieModel> allGroupeByMainCategorie =
      <GroupeCategorieModel>[];
  getallGroupeByMainCategorie() async {
    setState(() {
      allGroupeByMainCategorie = [];
    });

    var groupes = await ApiServices().getallGroupeByMainCategorie(
      widget.mainCategorie.main_categorie_id.toString(),
    );

    groupes.forEach((groupe) {
      setState(() {
        allGroupeByMainCategorie.add(
          GroupeCategorieModel(
            id: groupe['groupe_id'].toString(),
            groupe: groupe['nom_groupe'].toString(),
          ),
        );
      });
    });
  }

  @override
  void initState() {
    currentScrollPosition = 0;
    super.initState();

    getallGroupeByMainCategorie();

    // Produit of categorie [params]
    getProduitOfMainCategorie();

    // Current title [current]
    currentTitle = widget.mainCategorie.nom_main_categorie.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        backgroundColor: PRIMARY,
        triggerMode: RefreshIndicatorTriggerMode.onEdge,
        color: WHITE,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                controller: _mainScrollController,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        Stack(
                          children: [
                            BannerCarouselSlider(),
                            Container(
                              width: MediaQuery.of(context).size.width,
                              height: 275,
                              decoration: BoxDecoration(
                                color: DARK.withAlpha(100),
                              ),
                            ),
                          ],
                        ),
                        Positioned(
                          bottom: 0,
                          right: 10,
                          child: BannerCarouselIndicator(context),
                        ),
                      ],
                    ),

                    Transform.translate(
                      offset: Offset(1, -4),
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                          color: WHITE,
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            espacementWidget(height: 8),
                            Container(
                              height: allGroupeByMainCategorie.length < 6
                                  ? 91
                                  : 198,
                              padding: EdgeInsets.only(top: 10, bottom: 5),
                              decoration: BoxDecoration(color: WHITE),
                              child: GridView.builder(
                                scrollDirection: Axis.horizontal,
                                physics: BouncingScrollPhysics(),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount:
                                          allGroupeByMainCategorie.length < 6
                                          ? 1
                                          : 2,
                                    ),
                                itemCount: allGroupeByMainCategorie.length,
                                itemBuilder: (context, index) {
                                  return GestureDetector(
                                    onTap: () {
                                      CustomPageRoute(
                                        ProduitParGroupe(
                                          groupe:
                                              allGroupeByMainCategorie[index],
                                          typeView: 'DEFAULT',
                                        ),
                                        context,
                                      );
                                    },
                                    child: Column(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadiusGeometry.circular(10),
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
                                            allGroupeByMainCategorie[index]
                                                .groupe
                                                .toString(),
                                            textAlign: TextAlign.center,
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 2,
                                            softWrap: true,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: DARK,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),

                            espacementWidget(height: 5),
                            Container(
                              color: GREY.withAlpha(130),
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    margin: EdgeInsets.only(left: 10),
                                    width: 130,
                                    child: QuickBarItem(
                                      title: 'Charger tout',
                                      icon: HeroIcons.listBullet,
                                      press: () {
                                        getProduitOfMainCategorie();
                                      },
                                    ),
                                  ),

                                  espacementWidget(height: 8),
                                  produitView(context),
                                ],
                              ),
                            ),
                          ],
                        ),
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

  // BANNER CAROUSEL

  Row BannerCarouselIndicator(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: imageList.asMap().entries.map((entry) {
        return GestureDetector(
          onTap: () => _controllerSlider.animateToPage(entry.key),
          child: Container(
            width: 8.0,
            height: 8.0,
            margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  (Theme.of(context).brightness == Brightness.dark
                          ? WHITE
                          : PRIMARY)
                      .withOpacity(
                        _currentCarouselBannerIndex == entry.key ? 0.9 : 0.4,
                      ),
            ),
          ),
        );
      }).toList(),
    );
  }

  CarouselSlider BannerCarouselSlider() {
    return CarouselSlider(
      carouselController: _controllerSlider,
      items: imageList.map((image) {
        return Builder(
          builder: (BuildContext context) {
            return GestureDetector(
              onTap: () {
                // action au clic
              },
              child: Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 0,
                  vertical: 0,
                ), // espace entre images
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(0),
                  child: Image.asset(
                    image.img as String,
                    fit: BoxFit.cover,
                    width: MediaQuery.of(context).size.width,
                  ),
                ),
              ),
            );
          },
        );
      }).toList(),
      options: CarouselOptions(
        autoPlay: true,
        enlargeCenterPage: false,
        aspectRatio: 1.3,
        viewportFraction:
            0.99, // chaque image occupe 99% → pour laisser la prochaine image charger rapidement dans les 0.1% restant
        enableInfiniteScroll: true,
        autoPlayCurve: Curves.easeInOut,
        autoPlayAnimationDuration: const Duration(milliseconds: 800),
        onPageChanged: (index, reason) {
          setState(() {
            _currentCarouselBannerIndex = index;
          });
        },
      ),
    );
  }

  // fin
}
