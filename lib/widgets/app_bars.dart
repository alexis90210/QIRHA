// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/main/messagerie/main_screen.dart';
import 'package:qirha/main/recherche/search.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';
import 'package:qirha/widgets/cart_widget.dart';

AppBar MyAppBar(
  BuildContext context, {
  bool canReturn = false,
  required Color? backgroundColor,
}) {
  final bool isTransparent = backgroundColor == Colors.transparent;
  return AppBar(
    elevation: 0,
    scrolledUnderElevation: 0,
    backgroundColor: backgroundColor,
    leading: GestureDetector(
      onTap: () => canReturn
          ? Navigator.of(context).pop()
          : CustomPageRoute(const MessagerieScreen(), context),
      child: HeroIcon(
        canReturn ? HeroIcons.chevronLeft : HeroIcons.envelope,
        size: 22,
        color: isTransparent ? WHITE : DARK,
      ),
    ),
    title: Container(
      height: 36,
      decoration: BoxDecoration(
        color: isTransparent
            ? Colors.white.withValues(alpha: 0.15)
            : WHITE,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isTransparent
              ? Colors.white.withValues(alpha: 0.3)
              : GREY,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => CustomPageRoute(const SearchBarScreen(), context),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 12),
              child: customText(
                'Rechercher...',
                style: TextStyle(
                  fontSize: 12,
                  color: isTransparent ? Colors.white70 : LIGHT,
                ),
              ),
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: () => checkPermissionAndOpenCanera(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: HeroIcon(
                    HeroIcons.camera,
                    size: 16,
                    color: isTransparent ? WHITE : LIGHT,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => CustomPageRoute(const SearchBarScreen(), context),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: PRIMARY,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const HeroIcon(
                    HeroIcons.magnifyingGlass,
                    size: 15,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
    actions: [
      GestureDetector(
        onTap: () {},
        child: HeroIcon(
          HeroIcons.heart,
          size: 22,
          color: isTransparent ? WHITE : DARK,
        ),
      ),
      espacementWidget(width: 14),
      MyCartWidget(
        size: 22,
        color: isTransparent ? WHITE : DARK,
      ),
      espacementWidget(width: 10),
    ],
  );
}

AppBar MesCommandesAppBar(
  BuildContext context, {
  required List<Widget> tabs,
  required TabController controller,
  required bool canReturn,
}) {
  return AppBar(
    backgroundColor: WHITE,
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(30),
      child: Container(
        color: WHITE,
        height: 48,
        child: Scrollbar(
          controller: ScrollController(),
          child: TabBar(
            controller: controller,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: tabs,
          ),
        ),
      ),
    ),
    leading: GestureDetector(
      onTap: () => canReturn ? Navigator.of(context).pop() : {},
      child: HeroIcon(
        canReturn ? HeroIcons.chevronLeft : HeroIcons.printer,
        size: 25,
      ),
    ),
    title: customText(
      'Mes commandes',
      style: TextStyle(fontSize: 17, color: DARK, fontWeight: FontWeight.bold),
    ),
    actions: [
      GestureDetector(
        onTap: () => CustomPageRoute(SearchBarScreen(), context),
        child: const HeroIcon(HeroIcons.magnifyingGlass, size: 24),
      ),
      espacementWidget(width: 20),
      GestureDetector(
        onTap: () {},
        child: const HeroIcon(HeroIcons.heart, size: 24),
      ),
      espacementWidget(width: 10),
    ],
  );
}
