import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/oxford_theme.dart';

class AcdsLogo extends StatelessWidget {
  const AcdsLogo({
    super.key,
    this.size = 44,
    this.backgroundColor = OxfordColors.navyDark,
    this.borderColor,
  });

  final double size;
  final Color backgroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.22;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.1),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? OxfordColors.gold.withValues(alpha: 0.75),
          width: size >= 64 ? 1.6 : 1.1,
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.menu_book_rounded,
              color: Colors.white,
              size: size * 0.46,
            ),
            SizedBox(height: size * 0.03),
            Text(
              'ACDS',
              textScaler: TextScaler.noScaling,
              style: GoogleFonts.merriweather(
                color: Colors.white,
                fontSize: size * 0.21,
                fontWeight: FontWeight.w800,
                letterSpacing: size * 0.02,
                height: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
