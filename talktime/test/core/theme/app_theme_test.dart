import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talktime/core/constants/app_constants.dart';
import 'package:talktime/core/theme/app_colors.dart';
import 'package:talktime/core/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('Builds light and dark themes with accessible touch targets', () {
      final ThemeData light = AppTheme.build(brightness: Brightness.light);
      final ThemeData dark = AppTheme.build(brightness: Brightness.dark);

      expect(light.scaffoldBackgroundColor, AppColors.lightBackground);
      expect(light.colorScheme.primary, AppColors.lightPrimary);
      expect(
        light.elevatedButtonTheme.style?.minimumSize?.resolve({})?.height,
        AppConstants.minTouchTarget,
      );

      expect(dark.scaffoldBackgroundColor, AppColors.darkBackground);
      expect(dark.colorScheme.primary, AppColors.darkPrimary);
    });
  });
}