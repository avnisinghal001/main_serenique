import 'package:flutter/material.dart';

/// Centralized Color Palette for Serenique App
/// Premium, calming colors designed for mental wellness
class AppColors {
  // ============ BRAND COLORS ============
  
  /// Optimistic Gray - Neutral, calming base color
  static const optimisticGray10 = Color(0xFFFFFFFF); // White
  static const optimisticGray20 = Color(0xFFF5F5F5);
  static const optimisticGray30 = Color(0xFFE8E8E8);
  static const optimisticGray40 = Color(0xFFD4D4D4);
  static const optimisticGray50 = Color(0xFFB8B8B8);
  static const optimisticGray60 = Color(0xFF9E9E9E);
  static const optimisticGray70 = Color(0xFF7A7A7A);
  static const optimisticGray80 = Color(0xFF5C5C5C);
  static const optimisticGray90 = Color(0xFF3D3D3D);
  static const optimisticGray100 = Color(0xFF2C2C2C);
  
  /// Mindful Peach - Warm, comforting accent
  static const mindfulPeach10 = Color(0xFFFFF5F0);
  static const mindfulPeach20 = Color(0xFFFFE8DD);
  static const mindfulPeach30 = Color(0xFFFFD4C0);
  static const mindfulPeach40 = Color(0xFFFFBFA3);
  static const mindfulPeach50 = Color(0xFFFFAA86);
  static const mindfulPeach60 = Color(0xFFE89670);
  static const mindfulPeach70 = Color(0xFFD1825A);
  static const mindfulPeach80 = Color(0xFFBA6E44);
  static const mindfulPeach90 = Color(0xFFA35A2E);
  static const mindfulPeach100 = Color(0xFF8C4618);
  
  // Mindful Maroon - Deep, grounding accent
  static const mindfulMaroon10  = Color(0xFFFFF4F7); // very pale tint
  static const mindfulMaroon20  = Color(0xFFFCE8EF);
  static const mindfulMaroon30  = Color(0xFFF7D0E0);
  static const mindfulMaroon40  = Color(0xFFF0AFCF);
  static const mindfulMaroon50  = Color(0xFFE78EAD); // lighter accent
  static const mindfulMaroon60  = Color(0xFFDB6E95); // core accent (use sparingly)
  static const mindfulMaroon70  = Color(0xFFC94F7D);
  static const mindfulMaroon80  = Color(0xFFA83A62);
  static const mindfulMaroon90  = Color(0xFF85284A);
  static const mindfulMaroon100 = Color(0xFF6B1E36); // deep maroon

  /// Serenity Blue - Calm, trustworthy primary
  static const serenityBlue10 = Color(0xFFEFF6FF);
  static const serenityBlue20 = Color(0xFFDBEAFE);
  static const serenityBlue30 = Color(0xFFBFDBFE);
  static const serenityBlue40 = Color(0xFF93C5FD);
  static const serenityBlue50 = Color(0xFF60A5FA);
  static const serenityBlue60 = Color(0xFF3B82F6);
  static const serenityBlue70 = Color(0xFF2563EB);
  static const serenityBlue80 = Color(0xFF1D4ED8);
  static const serenityBlue90 = Color(0xFF1E40AF);
  static const serenityBlue100 = Color(0xFF1E3A8A);
  
  /// Empathy Orange - Energetic, positive accent
  static const empathyOrange10 = Color(0xFFFFF7ED);
  static const empathyOrange20 = Color(0xFFFFEDD5);
  static const empathyOrange30 = Color(0xFFFED7AA);
  static const empathyOrange40 = Color(0xFFFDBB7F);
  static const empathyOrange50 = Color(0xFFFB923C);
  static const empathyOrange60 = Color(0xFFF97316);
  static const empathyOrange70 = Color(0xFFEA580C);
  static const empathyOrange80 = Color(0xFFC2410C);
  static const empathyOrange90 = Color(0xFF9A3412);
  static const empathyOrange100 = Color(0xFF7C2D12);
  
  /// Zen Yellow - Uplifting, bright accent
  static const zenYellow10 = Color(0xFFFEFCE8);
  static const zenYellow20 = Color(0xFFFEF9C3);
  static const zenYellow30 = Color(0xFFFEF08A);
  static const zenYellow40 = Color(0xFFFDE047);
  static const zenYellow50 = Color(0xFFFACC15);
  static const zenYellow60 = Color(0xFFEAB308);
  static const zenYellow70 = Color(0xFFCA8A04);
  static const zenYellow80 = Color(0xFFA16207);
  static const zenYellow90 = Color(0xFF854D0E);
  static const zenYellow100 = Color(0xFF713F12);
  
  /// Gentle Green - Growth, healing accent
  static const gentleGreen10 = Color(0xFFF0FDF4);
  static const gentleGreen20 = Color(0xFFDCFCE7);
  static const gentleGreen30 = Color(0xFFBBF7D0);
  static const gentleGreen40 = Color(0xFF86EFAC);
  static const gentleGreen50 = Color(0xFF4ADE80);
  static const gentleGreen60 = Color(0xFF22C55E);
  static const gentleGreen70 = Color(0xFF16A34A);
  static const gentleGreen80 = Color(0xFF15803D);
  static const gentleGreen90 = Color(0xFF166534);
  static const gentleGreen100 = Color(0xFF14532D);
  
  // ============ LEGACY COLORS (kept for backward compatibility) ============
  static const lightBeige = Color(0xFFDAD7CD);
  static const sageGreen = Color(0xFFA3B18A);
  static const forestGreen = Color(0xFF588157);
  static const deepGreen = Color(0xFF3A5A40);
  static const darkGreen = Color(0xFF344E41);
  static const mutedBlue = Color(0xFF7BA3AC);
  static const softPink = Color(0xFFDDA9A9);
  static const skyBlue = Color(0xFFBBDEFB);
  static const lavender = Color(0xFFE1BEE7);
  static const mintGreen = Color(0xFFC8E6C9);
  static const softPeach = Color(0xFFFFCCBC);
  
  // ============ SEMANTIC COLORS ============
  static const primaryColor = serenityBlue60;
  static const secondaryColor = mindfulPeach60;
  static const accentColor = empathyOrange60;
  static const backgroundColor = optimisticGray10;
  static const surfaceColor = optimisticGray20;
  static const errorColor = Color(0xFFEF4444);
  static const successColor = gentleGreen60;
  static const warningColor = zenYellow60;
  static const textPrimary = optimisticGray100;
  static const textSecondary = optimisticGray70;
  static const textTertiary = optimisticGray50;
  static const dividerColor = optimisticGray30;
}
