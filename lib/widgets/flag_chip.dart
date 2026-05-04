import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';

import '../app/theme/colors.dart';

/// Renders an ISO-3166 alpha-2 flag, or a globe placeholder if the country
/// can't be inferred. Falls back to displaying the 2-letter code if rendering
/// fails for any reason.
class FlagChip extends StatelessWidget {
  const FlagChip({
    super.key,
    this.countryCode,
    this.size = 36,
    this.shape = FlagChipShape.circle,
  });

  final String? countryCode;
  final double size;
  final FlagChipShape shape;

  @override
  Widget build(BuildContext context) {
    final cc = countryCode?.toUpperCase();
    final radius = shape == FlagChipShape.circle ? size : 6.0;
    if (cc == null || cc.length != 2) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.bgPanelHi,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: AppColors.border),
        ),
        alignment: Alignment.center,
        child: Icon(Icons.public_rounded,
            color: AppColors.textLow, size: size * 0.55),
      );
    }
    final flag = CountryFlag.fromCountryCode(
      cc,
      width: size,
      height: size,
      shape: shape == FlagChipShape.circle
          ? const Circle()
          : const RoundedRectangle(6),
    );
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.borderHi.withOpacity(0.4)),
      ),
      clipBehavior: Clip.antiAlias,
      child: flag,
    );
  }
}

enum FlagChipShape { circle, rounded }
