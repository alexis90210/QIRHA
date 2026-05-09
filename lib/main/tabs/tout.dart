// ignore_for_file: non_constant_identifier_names, no_leading_underscores_for_local_identifiers, prefer_const_constructors, avoid_function_literals_in_foreach_calls

import 'dart:async';
import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/api/services.dart';
import 'package:qirha/api/shared_preferences.dart';
import 'package:qirha/functions/util_functions.dart';
import 'package:qirha/main/tabs/tabLayout.dart';
import 'package:qirha/model/all_model.dart';
import 'package:qirha/res/colors.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:qirha/res/constantes.dart';
import 'package:qirha/res/images.dart';
import 'package:qirha/res/loading_process.dart';
import 'package:qirha/res/utils.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:qirha/main/produits/detail_produit.dart';

class ToutTabScreen extends StatefulWidget {
  const ToutTabScreen({super.key});

  @override
  State<ToutTabScreen> createState() => _ToutTabScreenState();
}

class _ToutTabScreenState extends State<ToutTabScreen> {
  // ─── Carousel ───────────────────────────────────────────────────────────────
  final List<MainCarouselModel> imageList = [
    MainCarouselModel(img: banner_1),
    MainCarouselModel(img: banner_3),
    MainCarouselModel(img: banner_4),
    MainCarouselModel(img: banner_5),
  ];
  int _currentCarouselBannerIndex = 0;
  final CarouselSliderController _controllerSlider = CarouselSliderController();

  // ─── Countdown flash sale ────────────────────────────────────────────────────
  late Timer _timer;
  late int _totalDurationInSeconds = 3600 * 10;
  String hours = '00';
  String minutes = '00';
  String remainingSeconds = '00';

  void _onTimerTick(Timer timer) {
    setState(() {
      if (_totalDurationInSeconds > 0) {
        _totalDurationInSeconds--;
      } else {
        _timer.cancel();
      }
    });
  }

  String _twoDigit(int n) => n.toString().padLeft(2, '0');

  void _formatDuration(int s) {
    setState(() {
      hours = _twoDigit(s ~/ 3600);
      minutes = _twoDigit((s % 3600) ~/ 60);
      remainingSeconds = _twoDigit(s % 60);
    });
  }

  // ─── Data ────────────────────────────────────────────────────────────────────
  late String? utilisateur_id;
  late Timer main_timer;
  bool? needToLogin;

  final List<ProduitModel> allProduits = [];
  final List<ProduitModel> ListProduitEnReduction = [];
  final List<MainCategorieModel> allCategories = [];

  // ─── Computed lists ──────────────────────────────────────────────────────────
  List<ProduitModel> get _topRated {
    final list = allProduits.where((p) => (p.note_moyenne ?? 0) > 0).toList()
      ..sort((a, b) => (b.note_moyenne ?? 0).compareTo(a.note_moyenne ?? 0));
    return list.take(12).toList();
  }

  List<ProduitModel> get _nouveautes {
    final list = allProduits.toList()
      ..sort((a, b) => (b.cree_le ?? '').compareTo(a.cree_le ?? ''));
    return list.take(12).toList();
  }

  Map<String, List<ProduitModel>> get _parFournisseur {
    final map = <String, List<ProduitModel>>{};
    for (final p in allProduits) {
      final key = (p.nom_fournisseur?.isNotEmpty == true)
          ? p.nom_fournisseur!
          : 'Autre';
      map.putIfAbsent(key, () => []).add(p);
    }
    final sorted = Map.fromEntries(
      map.entries.toList()
        ..sort((a, b) => b.value.length.compareTo(a.value.length)),
    );
    return sorted;
  }

  // ─── Loaders ─────────────────────────────────────────────────────────────────
  Future<void> _handleRefresh() async {
    setState(() {
      allProduits.clear();
      ListProduitEnReduction.clear();
    });
    await getProduits();
    await getCategories();
  }

  getProduits() async {
    var produits = await ApiServices().getProduits();
    produits.forEach((produit) {
      final model = ProduitModel(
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
        note_moyenne: parseDouble(produit['note_moyenne']),
        nombre_avis: produit['nombre_avis'] as int? ?? 0,
      );
      setState(() {
        allProduits.add(model);
        if (produit['est_en_promo'] == true) ListProduitEnReduction.add(model);
      });
    });
  }

  getCategories() async {
    final cats = await ApiServices().getMainCategorie();
    setState(() {
      allCategories.clear();
      for (var c in cats) {
        allCategories.add(
          MainCategorieModel(
            main_categorie_id: c['main_categorie_id'].toString(),
            nom_main_categorie: c['nom_main_categorie'],
          ),
        );
      }
    });
  }

  authGuard() {
    main_timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      setState(() => needToLogin = utilisateur_id == null);
      timer.cancel();
    });
  }

  @override
  void initState() {
    super.initState();
    main_timer = Timer.periodic(Duration(seconds: 1), (timer) {});
    utilisateur_id = prefs.getString('utilisateur_id');
    authGuard();
    LoadingProcess.showLoading(text: 'Chargement');
    _timer = Timer.periodic(const Duration(seconds: 1), _onTimerTick);
    getProduits();
    getCategories();
    LoadingProcess.dismissLoading();
  }

  @override
  void dispose() {
    _timer.cancel();
    main_timer.cancel();
    super.dispose();
  }

  // ─── Widgets utilitaires ─────────────────────────────────────────────────────
  Widget _sectionHeader(
    String title, {
    String? action,
    VoidCallback? onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: DARK,
            ),
          ),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                action,
                style: TextStyle(
                  fontSize: 12,
                  color: INDIGO,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _smallProductCard(ProduitModel p) {
    final price = p.est_en_promo == true ? p.prix_promo : p.prix_minimum;
    return GestureDetector(
      onTap: () => CustomPageRoute(DetailProduit(produit: p), context),
      child: Container(
        width: 128,
        decoration: BoxDecoration(
          color: WHITE,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: INDIGO.withValues(alpha: 0.07),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.0,
                  child: FadeInImage.assetNetwork(
                    placeholder: placeholder,
                    image: p.url_image?.isNotEmpty == true
                        ? p.url_image!
                        : demoPic,
                    fit: BoxFit.cover,
                  ),
                ),
                if (p.est_en_promo == true)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: STAR_COLOR,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '-${((p.taux_reduction ?? 0) * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 7, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.nom ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: DARK,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatMoney(price?.toString() ?? '0'),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: INDIGO,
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

  Widget _horizontalProductScroll(List<ProduitModel> produits) {
    return SizedBox(
      height: 220,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: produits.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => _smallProductCard(produits[i]),
      ),
    );
  }

  Widget _flashSaleSection() {
    if (ListProduitEnReduction.isEmpty) return const SizedBox.shrink();
    if (_totalDurationInSeconds > 0) _formatDuration(_totalDurationInSeconds);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 18, 12, 10),
          child: Row(
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                color: DANGER,
                size: 20,
              ),
              const SizedBox(width: 6),
              Text(
                'Flash Sale',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: DARK,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: DARK,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    _countdownChip(hours),
                    Text(
                      ' : ',
                      style: TextStyle(
                        color: WHITE,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    _countdownChip(minutes),
                    Text(
                      ' : ',
                      style: TextStyle(
                        color: WHITE,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    _countdownChip(remainingSeconds),
                  ],
                ),
              ),
            ],
          ),
        ),
        _horizontalProductScroll(ListProduitEnReduction),
      ],
    );
  }

  Widget _countdownChip(String value) {
    return Text(
      value,
      style: TextStyle(
        color: STAR_COLOR,
        fontSize: 12,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _topRatedSection() {
    if (_topRated.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Meilleures notes', action: 'Voir tout'),
        _horizontalProductScroll(_topRated),
      ],
    );
  }

  Widget _nouveautesSection() {
    if (_nouveautes.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Nouveautés', action: 'Voir tout'),
        _horizontalProductScroll(_nouveautes),
      ],
    );
  }

  Widget _fournisseursSection() {
    final fournisseurs = _parFournisseur.entries
        .where((e) => e.key != 'Autre' && e.value.length > 1)
        .take(8)
        .toList();
    if (fournisseurs.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Marques & Fournisseurs'),
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: fournisseurs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final entry = fournisseurs[i];
              return GestureDetector(
                onTap: () {
                  // filtre local sur la grille principale via la recherche
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: INDIGO_LIGHT,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: INDIGO.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        entry.key,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: INDIGO,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: INDIGO,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${entry.value.length}',
                          style: TextStyle(
                            color: WHITE,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        backgroundColor: PRIMARY,
        triggerMode: RefreshIndicatorTriggerMode.onEdge,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              Stack(
                children: [
                  BannerCarouselSlider(),
                  Positioned(
                    bottom: 0,
                    right: 10,
                    child: BannerCarouselIndicator(context),
                  ),
                ],
              ),
              Transform.translate(
                offset: const Offset(1, -4),
                child: ClipRRect(
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                  child: Container(
                    color: WHITE,
                    child: Column(
                      children: [
                        espacementWidget(height: 10),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: MediaQuery.of(context).size.width - 8,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: PRIMARY.withAlpha(15),
                          ),
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 7),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  espacementWidget(width: 10),
                                  QuickBarItem(
                                    title: 'Categories',
                                    backGround: PRIMARY,
                                    icon: HeroIcons.star,
                                    press: () {},
                                  ),
                                  QuickBarItem(
                                    title: 'Mes favoris',
                                    icon: HeroIcons.tag,
                                    press: () {},
                                  ),
                                  QuickBarItem(
                                    title: 'Meilleur ventre',
                                    icon: HeroIcons.trophy,
                                    press: () {},
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _MainContent(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _MainContent(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: GREY),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Flash Sale
          if (ListProduitEnReduction.isNotEmpty)
            Container(color: WHITE, child: _flashSaleSection()),
          if (ListProduitEnReduction.isNotEmpty) const SizedBox(height: 8),

          // Meilleures notes
          if (_topRated.isNotEmpty)
            Container(color: WHITE, child: _topRatedSection()),
          if (_topRated.isNotEmpty) const SizedBox(height: 8),

          // Nouveautés
          if (_nouveautes.isNotEmpty)
            Container(color: WHITE, child: _nouveautesSection()),
          if (_nouveautes.isNotEmpty) const SizedBox(height: 8),

          // Fournisseurs
          if (_parFournisseur.length > 1)
            Container(
              color: WHITE,
              child: Column(
                children: [_fournisseursSection(), const SizedBox(height: 12)],
              ),
            ),
          if (_parFournisseur.length > 1) const SizedBox(height: 8),

          // Tous les produits
          Container(
            color: WHITE,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // _sectionHeader('Tous les produits'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: allProduits.isEmpty
                      ? _buildShimmerGrid()
                      : StaggeredGrid.count(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 12,
                          children: [
                            for (var i = 0; i < allProduits.length; i++)
                              ProduitCardView(
                                context,
                                produit: allProduits[i],
                                tall: i % 2 == 0,
                              ),
                            espacementWidget(height: 50),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Shimmer ─────────────────────────────────────────────────────────────────
  Widget _buildShimmerGrid() {
    return StaggeredGrid.count(
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 12,
      children: List.generate(6, (_) => _shimmerCard()),
    );
  }

  Widget _shimmerCard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        return Container(
          decoration: BoxDecoration(
            color: WHITE,
            borderRadius: BorderRadius.circular(8),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeShimmer(
                height: w / 0.75,
                width: w,
                radius: 0,
                highlightColor: const Color(0xFFF5F5F5),
                baseColor: const Color(0xFFE8E8E8),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FadeShimmer(
                      height: 12,
                      width: w - 16,
                      radius: 4,
                      highlightColor: const Color(0xFFF5F5F5),
                      baseColor: const Color(0xFFE8E8E8),
                    ),
                    const SizedBox(height: 6),
                    FadeShimmer(
                      height: 10,
                      width: 80,
                      radius: 4,
                      highlightColor: const Color(0xFFF5F5F5),
                      baseColor: const Color(0xFFE8E8E8),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ─── Carousel ────────────────────────────────────────────────────────────────
  Row BannerCarouselIndicator(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: imageList.asMap().entries.map((entry) {
        return GestureDetector(
          onTap: () => _controllerSlider.animateToPage(entry.key),
          child: Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  (Theme.of(context).brightness == Brightness.dark
                          ? WHITE
                          : PRIMARY)
                      .withValues(
                        alpha: _currentCarouselBannerIndex == entry.key
                            ? 0.9
                            : 0.4,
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
              onTap: () {},
              child: ClipRRect(
                borderRadius: BorderRadius.circular(0),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      image.img as String,
                      fit: BoxFit.cover,
                      width: MediaQuery.of(context).size.width,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.10),
                            Colors.black.withValues(alpha: 0.52),
                          ],
                        ),
                      ),
                    ),
                  ],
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
        viewportFraction: 0.99,
        enableInfiniteScroll: true,
        autoPlayCurve: Curves.easeInOut,
        autoPlayAnimationDuration: const Duration(milliseconds: 800),
        onPageChanged: (index, reason) =>
            setState(() => _currentCarouselBannerIndex = index),
      ),
    );
  }
}
