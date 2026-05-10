import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.ctaLabel,
    this.onCta,
    this.secondCtaLabel,
    this.onSecondCta,
  });

  final HeroIcons icon;
  final String title;
  final String subtitle;
  final String? ctaLabel;
  final VoidCallback? onCta;
  final String? secondCtaLabel;
  final VoidCallback? onSecondCta;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icone dans un cercle PRIMARY/léger
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: INDIGO_LIGHT,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: HeroIcon(icon, size: 36, color: PRIMARY),
            ),
          ),
          const SizedBox(height: 20),
          customCenterText(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: DARK,
            ),
          ),
          const SizedBox(height: 10),
          customCenterText(
            subtitle,
            maxLines: 4,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: LIGHT, height: 1.5),
          ),
          if (ctaLabel != null) ...[
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (secondCtaLabel != null) ...[
                  _ctaBtn(secondCtaLabel!, onSecondCta, outline: true),
                  const SizedBox(width: 10),
                ],
                _ctaBtn(ctaLabel!, onCta),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _ctaBtn(String label, VoidCallback? onTap, {bool outline = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: outline ? Colors.white : PRIMARY,
          border: Border.all(
            color: outline ? PRIMARY : PRIMARY,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: customText(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: outline ? PRIMARY : Colors.white,
          ),
        ),
      ),
    );
  }
}
