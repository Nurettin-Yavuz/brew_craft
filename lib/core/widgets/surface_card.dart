import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// BrewCraft ortak dokunsal yüzey kartı.
///
/// Gölge yerine 1px [AppColors.border] kenar çizgisi ve 20px köşe yarıçapı
/// ile temiz, nefes alan bir editorial kapsayıcı sunar.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.backgroundColor = AppColors.surface,
    this.borderColor = AppColors.border,
    this.borderRadius = 20,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final Color borderColor;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final effectivePadding = padding ?? const EdgeInsets.all(16);

    return Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: borderColor, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap != null
          ? InkWell(
              onTap: onTap,
              borderRadius: radius,
              splashColor: AppColors.terracotta.withValues(alpha: 0.08),
              highlightColor: AppColors.terracotta.withValues(alpha: 0.04),
              child: Padding(
                padding: effectivePadding,
                child: child,
              ),
            )
          : Padding(
              padding: effectivePadding,
              child: child,
            ),
    );
  }
}
