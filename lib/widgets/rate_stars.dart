import 'package:flutter/material.dart';
import 'package:qirha/res/colors.dart';
import 'package:qirha/res/utils.dart';

class CustomRateStars extends StatelessWidget {
  const CustomRateStars({super.key, this.note, this.nombreAvis});
  final double? note;
  final int? nombreAvis;

  @override
  Widget build(BuildContext context) {
    final double n = note ?? 0.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(5, (i) {
          if (n >= i + 1) return Icon(Icons.star, size: 13, color: STAR_COLOR);
          if (n >= i + 0.5) return Icon(Icons.star_half, size: 13, color: STAR_COLOR);
          return Icon(Icons.star_border, size: 13, color: STAR_COLOR);
        }),
        if (nombreAvis != null) ...[
          espacementWidget(width: 3),
          customText('($nombreAvis)', style: TextStyle(color: LIGHT, fontSize: 11)),
        ],
      ],
    );
  }
}
