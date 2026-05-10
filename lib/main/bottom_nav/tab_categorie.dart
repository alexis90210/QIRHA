// ignore_for_file: non_constant_identifier_names

import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:qirha/api/services.dart';
import 'package:qirha/main/produits/produit_par_categorie.dart';
import 'package:qirha/main/produits/produit_par_groupe.dart';
import 'package:qirha/model/all_model.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/constantes.dart';
import 'package:qirha/res/utils.dart';
import 'package:qirha/widgets/app_bars.dart';
import 'package:qirha/widgets/empty/no_categories.dart';

class TabCategorieScreen extends StatefulWidget {
  const TabCategorieScreen({super.key});

  @override
  State<TabCategorieScreen> createState() => _TabCategorieScreenState();
}

class _TabCategorieScreenState extends State<TabCategorieScreen> {
  int _currentIndex = 0;
  final List<MainCategorieModel> main_categories = [];

  getMainCategorie() async {
    var data = await ApiServices().getMainCategorie();
    setState(() {
      main_categories.clear();
      for (var m in data) {
        main_categories.add(MainCategorieModel(
          main_categorie_id: m['main_categorie_id'].toString(),
          nom_main_categorie: m['nom_main_categorie'],
        ));
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _currentIndex = 0;
    getMainCategorie();
  }

  // ─── Shimmer sidebar ─────────────────────────────────────────────────────────
  Widget _shimmerSidebar() {
    return Column(
      children: List.generate(7, (_) => Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        child: FadeShimmer(
          height: 14, width: 70, radius: 6,
          highlightColor: const Color(0xFFF5F5F5),
          baseColor: const Color(0xFFE8E8E8),
        ),
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GREY,
      body: IconTheme(
        data: const IconThemeData(color: Colors.black),
        child: Column(
          children: [
            MyAppBar(context, canReturn: false, backgroundColor: Colors.white),
            main_categories.isEmpty
                ? const Expanded(child: Center(child: NoCategorieWidget()))
                : Expanded(
                    child: Row(
                      children: [
                        // ── Sidebar gauche ──────────────────────────────────
                        Container(
                          width: 100,
                          color: GREY,
                          child: main_categories.isEmpty
                              ? _shimmerSidebar()
                              : ListView.builder(
                                  itemCount: main_categories.length,
                                  itemBuilder: (_, i) => GestureDetector(
                                    onTap: () => setState(() => _currentIndex = i),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 180),
                                      color: _currentIndex == i ? WHITE : GREY,
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                      width: double.infinity,
                                      child: Text(
                                        main_categories[i].nom_main_categorie ?? '',
                                        textAlign: TextAlign.center,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: _currentIndex == i
                                              ? FontWeight.w700
                                              : FontWeight.normal,
                                          color: _currentIndex == i ? PRIMARY : DARK,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                        ),

                        // ── Contenu droite ──────────────────────────────────
                        Expanded(
                          child: Container(
                            color: WHITE,
                            height: MediaQuery.of(context).size.height,
                            child: SousCategorieSection(
                              main_categorie: main_categories[_currentIndex],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

// ─── SousCategorieSection ────────────────────────────────────────────────────

class SousCategorieSection extends StatefulWidget {
  const SousCategorieSection({super.key, required this.main_categorie});
  final MainCategorieModel main_categorie;

  @override
  State<SousCategorieSection> createState() => _SousCategorieSectionState();
}

class _SousCategorieSectionState extends State<SousCategorieSection> {
  List<GroupeCategorieModel> categorieGroupes = [];
  bool _loading = false;

  getMainCategorieGroupes(String id) async {
    setState(() {
      categorieGroupes = [];
      _loading = true;
    });

    var groupes = await ApiServices().getMainCategorieGroupes(id);

    final List<GroupeCategorieModel> result = [];
    for (var groupe in groupes) {
      final groupe_id = groupe['groupe_id'];
      final categories = await ApiServices().getCategoriesOfGroupe(groupe_id.toString());
      result.add(GroupeCategorieModel(
        id: groupe['groupe_id'].toString(),
        groupe: groupe['nom_groupe'],
        categorie: categories.map<CategorieModel>((c) => CategorieModel(
          libelle: c['nom_categorie'],
          categorie_id: c['categorie_id'].toString(),
          img: c['image_categorie'] ?? '',
        )).toList(),
      ));
    }

    setState(() {
      categorieGroupes = result;
      _loading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    getMainCategorieGroupes(widget.main_categorie.main_categorie_id.toString());
  }

  @override
  void didUpdateWidget(covariant SousCategorieSection oldScreen) {
    super.didUpdateWidget(oldScreen);
    if (widget.main_categorie.main_categorie_id !=
        oldScreen.main_categorie.main_categorie_id) {
      getMainCategorieGroupes(widget.main_categorie.main_categorie_id.toString());
    }
  }

  // ─── Shimmer grille contenu ───────────────────────────────────────────────
  Widget _shimmerContent() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titre groupe
          FadeShimmer(height: 14, width: 100, radius: 6,
              highlightColor: const Color(0xFFF5F5F5), baseColor: const Color(0xFFE8E8E8)),
          const SizedBox(height: 16),
          // Grille de cartes
          Wrap(
            spacing: 0,
            runSpacing: 12,
            children: List.generate(8, (_) => _shimmerCard()),
          ),
          const SizedBox(height: 24),
          FadeShimmer(height: 14, width: 80, radius: 6,
              highlightColor: const Color(0xFFF5F5F5), baseColor: const Color(0xFFE8E8E8)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 0,
            runSpacing: 12,
            children: List.generate(6, (_) => _shimmerCard()),
          ),
        ],
      ),
    );
  }

  Widget _shimmerCard() {
    return SizedBox(
      width: 82,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeShimmer(
            height: 64, width: 64, radius: 14,
            highlightColor: const Color(0xFFF5F5F5),
            baseColor: const Color(0xFFE8E8E8),
          ),
          const SizedBox(height: 6),
          FadeShimmer(
            height: 10, width: 60, radius: 4,
            highlightColor: const Color(0xFFF5F5F5),
            baseColor: const Color(0xFFE8E8E8),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return SingleChildScrollView(child: _shimmerContent());
    }
    return SingleChildScrollView(
      child: _buildGroupes(context, groupe: categorieGroupes),
    );
  }

  Widget _buildGroupes(BuildContext context, {required List<GroupeCategorieModel> groupe}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < groupe.length; i++)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              customCenterTitle(title: groupe[i].groupe as String),
              Wrap(
                alignment: WrapAlignment.start,
                children: [
                  // Carte "Tout" pour le groupe
                  customCardCategorie(
                    image: demoPic,
                    title: 'Tout',
                    press: () => CustomPageRoute(
                      ProduitParGroupe(groupe: groupe[i], typeView: 'DEFAULT'),
                      context,
                    ),
                  ),
                  // Cartes sous-catégories avec vraie image
                  for (var j = 0; j < groupe[i].categorie!.length; j++)
                    customCardCategorie(
                      image: (groupe[i].categorie![j].img?.isNotEmpty == true)
                          ? groupe[i].categorie![j].img!
                          : demoPic,
                      title: groupe[i].categorie![j].libelle ?? '',
                      press: () => CustomPageRoute(
                        ProduitParCategorie(
                          typeView: 'DEFAULT',
                          categorie: groupe[i].categorie![j],
                        ),
                        context,
                      ),
                    ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}
