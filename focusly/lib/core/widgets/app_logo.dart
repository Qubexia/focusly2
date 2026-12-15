import 'package:flutter/material.dart';

import '../constants/app_assets.dart';

/// Brand logo used on splash, auth, and other branded surfaces.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.width = 200,
    this.height = 200,
    this.fit = BoxFit.contain,
    this.borderRadius,
    this.markOnly = false,
  });

  final double width;
  final double height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  /// Show only the "Z + book" mark, without the wordmark.
  final bool markOnly;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final asset = markOnly
        ? AppAssets.logoMark
        : (isDark ? AppAssets.logoDark : AppAssets.logo);
    final image = Image.asset(
      asset,
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.high,
    );

    if (borderRadius == null) {
      return image;
    }

    return ClipRRect(
      borderRadius: borderRadius!,
      child: image,
    );
  }
}
