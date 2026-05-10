import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';

class DroitsPropriete extends StatelessWidget {
  const DroitsPropriete({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WHITE,
      appBar: AppBar(
        backgroundColor: WHITE,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: const HeroIcon(HeroIcons.chevronLeft, size: 25),
        ),
        title: customText(
          'Propriété intellectuelle',
          style: TextStyle(fontSize: 17, color: DARK, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _date('01 Janvier 2024'),
              _section('Titularité des droits', '''L'ensemble des éléments constituant l'application Qirha — incluant, sans s'y limiter, la marque « Qirha », les logos, les chartes graphiques, les interfaces, les textes, les photographies, les illustrations et les logiciels — sont la propriété exclusive de Qirha SARL ou font l'objet d'une autorisation d'utilisation accordée à Qirha SARL.'''),
              _section('Protection légale', '''Ces éléments sont protégés par les lois nationales et les conventions internationales relatives à la propriété intellectuelle, notamment le droit d'auteur, le droit des marques et le droit des bases de données.'''),
              _section('Interdictions', '''Toute reproduction, représentation, modification, publication, adaptation, exploitation commerciale ou non commerciale de tout ou partie des éléments de l'application, par quelque moyen ou procédé que ce soit, sans l'autorisation préalable écrite de Qirha SARL, est strictement interdite et constituerait une contrefaçon sanctionnée par les lois en vigueur.'''),
              _section('Contenu utilisateur', '''En publiant du contenu sur la plateforme Qirha (avis, commentaires, photos), vous accordez à Qirha SARL une licence mondiale, non exclusive, gratuite et transférable pour utiliser, reproduire, modifier, adapter et afficher ce contenu dans le cadre du fonctionnement et de la promotion du service.

Vous garantissez détenir tous les droits nécessaires sur le contenu que vous publiez et que celui-ci ne porte pas atteinte aux droits de tiers.'''),
              _section('Signalement de violation', '''Si vous estimez que votre propriété intellectuelle est utilisée de manière non autorisée sur notre plateforme, veuillez nous contacter à :\nE-mail : contact@qirha.net\nEn précisant la nature de la violation et les éléments concernés.'''),
              espacementWidget(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _date(String date) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: customText('Mis à jour le $date', style: TextStyle(fontSize: 11, color: LIGHT)),
  );

  Widget _section(String title, String body) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        customText(title, style: TextStyle(fontSize: 14, color: DARK, fontWeight: FontWeight.w700)),
        espacementWidget(height: 8),
        customText(body, maxLines: 10000, style: TextStyle(fontSize: 12, color: DARK, height: 1.6)),
      ],
    ),
  );
}
