import 'package:flutter/material.dart';

import 'app_colors.dart';

extension AppThemeColors on BuildContext {
  Color get appPrimary => Theme.of(this).colorScheme.primary;
  Color get appOnPrimary => Theme.of(this).colorScheme.onPrimary;
  Color get appText => Theme.of(this).colorScheme.onSurface;
  Color get appMuted => Theme.of(this).colorScheme.onSurfaceVariant;
  Color get appCard => Theme.of(this).colorScheme.surfaceContainerLow;
  Color get appBorder => Theme.of(this).colorScheme.outlineVariant;
  Color get appAi => Theme.of(this).colorScheme.tertiary;
  Color get appOnAi => Theme.of(this).colorScheme.onTertiary;
  Color get appAiSurface => Theme.of(this).colorScheme.tertiaryContainer;
  Color get appOnAiSurface => Theme.of(this).colorScheme.onTertiaryContainer;
  Color get appAiBubble => Theme.of(this).brightness == Brightness.dark
      ? appAiSurface
      : AppColors.ai;
  Color get appOnAiBubble => Theme.of(this).brightness == Brightness.dark
      ? appOnAiSurface
      : Colors.white;
  Color get appSoftGreen => Theme.of(this).brightness == Brightness.dark
      ? const Color(0xFF20382B)
      : AppColors.softGreen;
  Color get appAlertSurface => Theme.of(this).brightness == Brightness.dark
      ? const Color(0xFF3A3020)
      : AppColors.alertBg;
  Color get appWarning => Theme.of(this).brightness == Brightness.dark
      ? const Color(0xFFFFC96B)
      : AppColors.warning;
  Color get appDanger => Theme.of(this).brightness == Brightness.dark
      ? const Color(0xFFFF8A80)
      : AppColors.danger;
  Color get appOnDanger => Theme.of(this).colorScheme.onError;

  Color appTint(Color lightColor) {
    if (Theme.of(this).brightness == Brightness.light) return lightColor;
    return Color.alphaBlend(
      lightColor.withValues(alpha: 0.13),
      Theme.of(this).colorScheme.surfaceContainerLow,
    );
  }
}
