// ignore_for_file: non_constant_identifier_names

import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:heroicons/heroicons.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:qirha/api/services.dart';
import 'package:qirha/api/shared_preferences.dart';
import 'package:qirha/main/bottom_nav/tab_categorie.dart';
import 'package:qirha/main/bottom_nav/tab_mes_commandes.dart';
import 'package:qirha/main/bottom_nav/tab_mon_compte.dart';
import 'package:qirha/main/bottom_nav/tab_panier.dart';
import 'package:qirha/main/recherche/search.dart';
import 'package:qirha/main/recherche/search_camera.dart';
import 'package:qirha/main/tabs/tabLayout.dart';
import 'package:qirha/main/tabs/tout.dart';
import 'package:qirha/model/all_model.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';
import 'package:qirha/widgets/app_bars.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isAndroid || Platform.isIOS) {
    await PhotoManager.clearFileCache();
    cameras = await availableCameras();
  }
  prefs = await SharedPreferences.getInstance();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorObservers: [FlutterSmartDialog.observer],
      builder: FlutterSmartDialog.init(),
      onGenerateRoute: (RouteSettings settings) {
        switch (settings.name) {
          case '/recherche':
            return MaterialPageRoute(
              builder: (BuildContext context) => const SearchBarScreen(),
            );
          default:
            return MaterialPageRoute(
              builder: (BuildContext context) => const MyHomePage(),
            );
        }
      },
      initialRoute: '/',
      title: 'Qirha',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF3366)),
        useMaterial3: true,
        fontFamily: 'Lato',
        appBarTheme: const AppBarTheme(
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: const HeroIconTheme(
        style: HeroIconStyle.outline,
        child: MyHomePage(),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _currentIndex = 0;
  int nbCommandes = 0;
  int totalCart = 0;
  bool isLogged = false;

  late List<Widget> tabBottomNav;
  late List<BottomNavigationBarItem> _bottomNavigationItems;

  final List<MainCategorieModel> main_categories = <MainCategorieModel>[];
  List<Tab> tabs = <Tab>[];
  List<Widget> tabViews = const <Widget>[];
  Color? backgroundColor = Colors.transparent;

  late Timer main_timer;

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  getMainCategorie() async {
    var main_categorie = await ApiServices().getMainCategorie();

    var newTabs = <Tab>[const Tab(text: 'Tout')];
    var newTabViews = <Widget>[ToutTabScreen()];

    for (var main in main_categorie) {
      final model = MainCategorieModel(
        main_categorie_id: main['main_categorie_id'].toString(),
        nom_main_categorie: main['nom_main_categorie'],
      );
      newTabs.add(Tab(text: model.nom_main_categorie));
      newTabViews.add(TabLayout(mainCategorie: model));
    }

    setState(() {
      tabs = newTabs;
      tabViews = newTabViews;
    });
  }

  Future<void> checkIf1stUsage() async {
    var isFirstUsage = prefs.getString('first_usage');
    if (isFirstUsage == null) {
      prefs.setString('first_usage', "0");
    }
  }

  loadBadges() async {
    var utilisateur_id = prefs.getString('utilisateur_id');
    const intervalDuration = Duration(seconds: 1);

    if (utilisateur_id != null) {
      main_timer = Timer.periodic(intervalDuration, (timer) async {
        var articles = await ApiServices().getPanierUtilisateur(
          utilisateur_id.toString(),
        );
        var commandes = await ApiServices().getCommandes(utilisateur_id);

        setState(() {
          totalCart = articles.length;
          nbCommandes = commandes.length;
          isLogged = true;
          refreshBottomNavItems();
        });

        timer.cancel();
      });
    }
  }

  refreshBottomNavItems() {
    setState(() {
      _bottomNavigationItems = <BottomNavigationBarItem>[
        const BottomNavigationBarItem(
          icon: HeroIcon(HeroIcons.home),
          label: 'Acceuil',
        ),
        const BottomNavigationBarItem(
          icon: HeroIcon(HeroIcons.listBullet),
          label: 'Categorie',
        ),
        BottomNavigationBarItem(
          icon: Badge(
            isLabelVisible: isLogged,
            backgroundColor: PRIMARY,
            label: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: Text('$nbCommandes', style: const TextStyle(fontSize: 6)),
            ),
            child: const HeroIcon(HeroIcons.shoppingBag),
          ),
          label: 'Commandes',
        ),
        BottomNavigationBarItem(
          icon: Badge(
            isLabelVisible: isLogged,
            backgroundColor: PRIMARY,
            label: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: Text(
                totalCart.toString(),
                style: const TextStyle(fontSize: 6),
              ),
            ),
            child: const HeroIcon(HeroIcons.shoppingCart),
          ),
          label: 'Panier',
        ),
        const BottomNavigationBarItem(
          icon: HeroIcon(HeroIcons.user),
          label: 'Compte',
        ),
      ];
    });
  }

  @override
  void initState() {
    super.initState();

    tabBottomNav = [
      const Center(),
      const TabCategorieScreen(),
      const TabMesCommandesScreen(initialIndex: 0, canReturn: false),
      TabPanierScreen(canReturn: false),
      const TabMonCompteScreen(),
    ];

    getMainCategorie();
    refreshBottomNavItems();
    checkIf1stUsage();
    loadBadges();
  }

  @override
  void dispose() {
    super.dispose();
    main_timer.cancel();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      // ignore: deprecated_member_use
      child: WillPopScope(
        onWillPop: () async {
          final shouldPop = await showDialog<bool>(
            context: context,
            builder: (context) => appWillPopScope(context),
          );
          return shouldPop!;
        },
        child: Scaffold(
          backgroundColor: GREY,
          bottomNavigationBar: BottomNavigationBar(
            backgroundColor: WHITE,
            currentIndex: _currentIndex,
            onTap: _onTabTapped,
            items: _bottomNavigationItems,
            selectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
            unselectedLabelStyle: const TextStyle(fontSize: 10),
            type: BottomNavigationBarType.fixed,
            selectedFontSize: 12,
            selectedItemColor: PRIMARY,
            unselectedItemColor: LIGHT,
          ),
          body: IconTheme(
            data: const IconThemeData(color: Colors.black),
            child: _currentIndex == 0
                ? Stack(
                    children: [
                      NotificationListener<ScrollNotification>(
                        onNotification: (ScrollNotification notification) {
                          if (notification.metrics.axis == Axis.vertical) {
                            double currentPixels = notification.metrics.pixels;
                            if (currentPixels == 0.0) {
                              setState(() => backgroundColor = Colors.transparent);
                            } else if (currentPixels > 140) {
                              setState(() => backgroundColor = WHITE);
                            }
                          }
                          return false;
                        },
                        child: TabBarView(children: tabViews),
                      ),
                      Column(
                        children: [
                          MyAppBar(
                            context,
                            canReturn: false,
                            backgroundColor: backgroundColor,
                          ),
                          Container(
                            color: backgroundColor,
                            height: 35,
                            child: Scrollbar(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: TabBar(
                                      labelPadding:
                                          const EdgeInsets.symmetric(horizontal: 9),
                                      indicatorColor:
                                          backgroundColor == Colors.transparent
                                              ? WHITE
                                              : DARK,
                                      physics: const ScrollPhysics(
                                        parent: BouncingScrollPhysics(),
                                      ),
                                      isScrollable: true,
                                      tabs: tabs,
                                      labelStyle: TextStyle(
                                        fontSize: 12,
                                        color: backgroundColor == Colors.transparent
                                            ? WHITE
                                            : DARK,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      unselectedLabelColor:
                                          (backgroundColor == Colors.transparent
                                                  ? WHITE
                                                  : DARK)
                                              .withAlpha(210),
                                      tabAlignment: TabAlignment.start,
                                      dividerColor: backgroundColor == WHITE
                                          ? DARK.withAlpha(100)
                                          : Colors.transparent,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => CustomPageRoute(
                                      TabCategorieScreen(),
                                      context,
                                    ),
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      color: backgroundColor == Colors.transparent
                                          ? backgroundColor
                                          : WHITE,
                                      child: HeroIcon(
                                        HeroIcons.listBullet,
                                        color: backgroundColor == Colors.transparent
                                            ? WHITE
                                            : DARK,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                : tabBottomNav[_currentIndex],
          ),
        ),
      ),
    );
  }
}
