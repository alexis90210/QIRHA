// ignore_for_file: prefer_const_constructors_in_immutables, non_constant_identifier_names

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/api/services.dart';
import 'package:qirha/api/shared_preferences.dart';
import 'package:qirha/res/alert_dialog.dart';
import 'package:qirha/res/constantes.dart';
import 'package:qirha/res/loading_process.dart';
import 'package:qirha/widgets/combo/custom_button.dart';
import 'package:qirha/widgets/need_to_login.dart';

import 'package:qirha/functions/util_functions.dart';
import 'package:qirha/main/recherche/search.dart';
import 'package:qirha/model/all_model.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/widgets/custom_counter_cart.dart';
import 'package:qirha/res/images.dart';
import 'package:qirha/res/utils.dart';

class TabPanierScreen extends StatefulWidget {
  TabPanierScreen({super.key, required this.canReturn});
  final bool canReturn;

  @override
  State<TabPanierScreen> createState() => _TabPanierScreenState();
}

class _TabPanierScreenState extends State<TabPanierScreen> {
  var cartProduit = [];

  bool isLoading = true;
  double prixTotalPanier = 0;

  getPanierUtilisateur() async {
    setState(() {
      isLoading = true;
      cartProduit = [];
    });

    double tmp = 0;

    var articles = await ApiServices().getPanierUtilisateur(
      utilisateur_id.toString(),
    );

    articles.forEach((article) {
      setState(() {
        cartProduit = articles;

        tmp += article['est_en_promo'] == true
            ? (article['prix_unitaire'] * article['quantite'] -
                  article['prix_unitaire'] *
                      article['quantite'] *
                      article['pourcentage_reduction'])
            : article['prix_unitaire'] * article['quantite'];
      });
    });

    setState(() {
      prixTotalPanier = tmp;
      isLoading = false;
    });
  }

  // UPDATE PRIX TOTAL DU PANIER
  updatePrixTotalPanier() {
    double tmp = 0;

    // calculate new prix
    for (var index = 0; index < cartProduit.length; index++) {
      tmp += cartProduit[index]['est_en_promo'] == true
          ? (cartProduit[index]['prix_unitaire'] *
                    cartProduit[index]['quantite'] -
                cartProduit[index]['prix_unitaire'] *
                    cartProduit[index]['quantite'] *
                    cartProduit[index]['pourcentage_reduction'])
          : cartProduit[index]['prix_unitaire'] *
                cartProduit[index]['quantite'];
    }

    setState(() {
      prixTotalPanier = tmp;
    });
  }

  updateQuantite(article) async {
    AddPanierModel panierItem = AddPanierModel(
      quantite: article['quantite'],
      produit_id: article['produit_id'].toString(),
      utilisateur_id: utilisateur_id.toString(),
      photo_cover: article['photo_cover'].toString(),
      prix_produit_id: article['prix_produit_id'].toString(),
    );

    await ApiServices().addPanierItem(utilisateur_id, panierItem);
  }

  late String? utilisateur_id;
  bool? needToLogin;
  late Timer main_timer;

  authGuard() {
    // Define the interval duration in milliseconds
    const intervalDuration = Duration(seconds: 1);

    // Set up a periodic timer
    main_timer = Timer.periodic(intervalDuration, (timer) async {
      if (utilisateur_id == null) {
        setState(() {
          needToLogin = true;
        });
      } else {
        setState(() {
          needToLogin = false;
        });
      }
      timer.cancel();
    });
  }

  submitCommande() async {
    LoadingProcess.showLoading(text: 'Creation de la commande en cours ...');

    var reponse = await ApiServices().createCommande(
      utilisateur_id: utilisateur_id.toString(),
      montant_total: prixTotalPanier,
      panierItems: cartProduit,
    );

    if (reponse['status'] == 'error') {
      CustomAlertDialog.showCustomAlert(
        context: context,
        title: 'Oops...',
        message: reponse['message'],
        icon: Icons.error,
        iconColor: Colors.red,
      );
    } else {
      CustomAlertDialog.showCustomAlert(
        context: context,
        title: 'Operation reussie...',
        message: reponse['message'],
        icon: Icons.error,
        iconColor: Colors.green,
      );
    }

    LoadingProcess.dismissLoading();
  }

  // delete panier item
  deletePanierItem(article) async {
    await ApiServices().deletePanierItem(utilisateur_id, article);
    await onRefreshPanierContent();
  }

  Future<void> onRefreshPanierContent() async {
    // Load panier
    getPanierUtilisateur();

    // calculate prices
    updatePrixTotalPanier();
  }

  @override
  void initState() {
    super.initState();
    utilisateur_id = prefs.getString('utilisateur_id');
    authGuard();

    getPanierUtilisateur();
  }

  @override
  void dispose() {
    super.dispose();
    main_timer.cancel();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefreshPanierContent,
      backgroundColor: PRIMARY,
      triggerMode: RefreshIndicatorTriggerMode.onEdge,
      color: WHITE,
      child: Scaffold(
        backgroundColor: GREY,
        body: needToLogin == false
            ? Stack(
                children: [
                  Column(
                    children: [
                      espacementWidget(height: 40),
                      panierAppBar(),

                      if (cartProduit.isNotEmpty) ...[
                        notEmptyCart(),
                      ] else
                        emptyCart(),
                    ],
                  ),

                  if (cartProduit.isNotEmpty)
                    Positioned(
                      bottom: 0,
                      child: Container(
                        height: 90,
                        decoration: BoxDecoration(
                          color: WHITE,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(8),
                            topRight: Radius.circular(8),
                          ),
                        ),
                        padding: const EdgeInsets.all(10),
                        width: MediaQuery.of(context).size.width,
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  customText(
                                    'TOTAL :',
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                  customText(
                                    formatMoney(prixTotalPanier.toString()),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      overflow: TextOverflow.ellipsis,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              espacementWidget(height: 10),
                              SizedBox(
                                height: 40,
                                width: MediaQuery.of(context).size.width,
                                child: MyButtonWidget(
                                  onPressed: submitCommande,
                                  label: 'VALIDER LE PANIER',
                                  bgColor: PRIMARY,
                                  labelColor: WHITE,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              )
            : NeedToLogin(),
      ),
    );
  }

  notEmptyCart() {
    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          children: [
            espacementWidget(height: 5),
            for (var index = 0; index < cartProduit.length; index++)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8.0,
                  vertical: 4,
                ),
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: WHITE,
                        borderRadius: BorderRadius.all(Radius.circular(5)),
                        border: Border.all(
                          color: cartProduit[index]['est_en_promo'] == true
                              ? PRIMARY.withAlpha(80)
                              : WHITE,
                        ),
                      ),
                      padding: EdgeInsets.all(8),
                      child: panierItem(article: cartProduit[index]),
                    ),

                    // badge
                    if (cartProduit[index]['est_en_promo'] == true)
                      Positioned(
                        top: 0,
                        left: 0,
                        child: ClipRRect(
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(0),
                            topLeft: Radius.circular(5),
                            bottomLeft: Radius.circular(0),
                            bottomRight: Radius.circular(5),
                          ),
                          child: Container(
                            decoration: BoxDecoration(color: PRIMARY),
                            padding: EdgeInsets.all(5),
                            child: Row(
                              children: [
                                HeroIcon(
                                  HeroIcons.bolt,
                                  size: 12,
                                  color: WHITE,
                                ),
                                espacementWidget(width: 5),
                                customText(
                                  '- ${((cartProduit[index]['pourcentage_reduction'] ?? 0) * 100).toStringAsFixed(0)}%',
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: WHITE,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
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

  GestureDetector panierItem({required Map<String, dynamic> article}) {
    return GestureDetector(
      onLongPress: () => deletePanierItem(article),
      child: Stack(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              roundedImageContainer(
                image: article['photo_cover'].toString().isEmpty
                    ? demoPic
                    : article['photo_cover'].toString(),
                width: 50,
                height: 60,
              ),
              espacementWidget(width: 8),
              Container(
                width: MediaQuery.of(context).size.width - 100,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      child: customText(
                        article['nom_produit'].toString(),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 5,
                        style: TextStyle(fontSize: 12, color: DARK),
                      ),
                    ),

                    Row(
                      children: [
                        for (
                          var i = 0;
                          i <
                              article['attributs_produit_caracteristiques']
                                  .length;
                          i++
                        )
                          Container(
                            padding: EdgeInsets.all(5),
                            margin: EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: PRIMARY.withAlpha(20),
                              border: Border.all(width: .5),
                            ),
                            child: customText(
                              "${article['attributs_produit_caracteristiques'][i]['contenu_text']}",
                              style: TextStyle(fontSize: 9, color: PRIMARY),
                            ),
                          ),
                      ],
                    ),

                    espacementWidget(height: 2),
                    SizedBox(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          customText(
                            formatMoney(
                              (article['est_en_promo'] == true
                                      ? (article['prix_unitaire'] -
                                            article['prix_unitaire'] *
                                                article['pourcentage_reduction'])
                                      : article['prix_unitaire'])
                                  .toString(),
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              overflow: TextOverflow.ellipsis,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          espacementWidget(width: 10),
                          CustomizableCounter(
                            padding: 10,
                            count: article['quantite'],
                            step: 1,
                            minCount: 1,
                            maxCount: article['quantite_en_stock'],
                            incrementIcon: const Icon(
                              Icons.add,
                              color: Colors.white,
                            ),
                            decrementIcon: const Icon(
                              Icons.remove,
                              color: Colors.white,
                            ),
                            onCountChange: (count) {
                              setState(() {
                                article['quantite'] = count;
                              });
                              updatePrixTotalPanier();
                              updateQuantite(article);
                            },
                            onIncrement: (count) {
                              setState(() {
                                article['quantite'] = count;
                              });
                              updatePrixTotalPanier();
                              updateQuantite(article);
                            },
                            onDecrement: (count) {
                              setState(() {
                                article['quantite'] = count;
                              });
                              updatePrixTotalPanier();
                              updateQuantite(article);
                            },
                          ),
                        ],
                      ),
                    ),
                    customText(
                      "Total restant : ${article['quantite_en_stock']} articles",
                      style: TextStyle(fontSize: 9, color: PRIMARY),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Center emptyCart() {
    return Center(
      child: Column(
        children: [
          const Image(image: AssetImage(empty_cart), height: 230, width: 230),
          customText(
            'Votre panier est vide',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          espacementWidget(height: 10),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: WHITE,
                    border: Border.all(width: 1, color: WHITE),
                  ),
                  child: customText(
                    'Achetez Maintenant',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: DARK,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Container panierAppBar() {
    return Container(
      color: WHITE,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () =>
                      widget.canReturn ? Navigator.of(context).pop() : {},
                  child: HeroIcon(
                    widget.canReturn
                        ? HeroIcons.chevronLeft
                        : HeroIcons.shoppingCart,
                    size: 20,
                  ),
                ),
                espacementWidget(width: 10),
                customText(
                  cartProduit.isEmpty
                      ? 'Panier'
                      : 'Panier (${cartProduit.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                espacementWidget(width: 10),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: PRIMARY,
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Row(
                    children: [
                      HeroIcon(HeroIcons.mapPin, size: 12, color: WHITE),
                      espacementWidget(width: 5),
                      customText(
                        'Congo RC',
                        style: TextStyle(fontSize: 9, color: WHITE),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Row(
              children: [
                GestureDetector(
                  onTap: () =>
                      CustomPageRoute(const SearchBarScreen(), context),
                  child: const Padding(
                    padding: EdgeInsets.all(4.0),
                    child: HeroIcon(HeroIcons.magnifyingGlass, size: 25),
                  ),
                ),

                espacementWidget(width: 20),
                GestureDetector(
                  onTap: () => {},
                  child: const Padding(
                    padding: EdgeInsets.all(4.0),
                    child: HeroIcon(HeroIcons.trash, size: 25),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
