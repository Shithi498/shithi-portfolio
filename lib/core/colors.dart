import 'package:flutter/material.dart';

abstract final class AppColors {
  static const background = Color(0xFF2D423F);
  static const alternateBand = Color(0xFF263835);
  static const surface = Color(0xFF324A46);
  static const elevatedSurface = Color(0xFF3A544F);
  static const border = Color(0x24EAF0EC);
  static const heading = Color(0xFFEAF0EC);
  static const secondary = Color(0xFFC5D3CC);
  static const textMuted = Color(0xFF96ABA1);
  static const primary = Color(0xFF14B8A6);
  static const primaryHover = Color(0xFF0D9488);
  static const accentSoft = Color(0x2914B8A6);
  static const onPrimary = Color(0xFF263835);
  static const accentText = Color(0xFF74E1D5);

  // Existing component names remain available while layouts adopt the new tokens.
  static const white = heading;
  static const accent = accentSoft;
  static const muted = secondary;
}
