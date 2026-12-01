import 'package:flutter/material.dart';

/// Palette reprise du site Heki Africa (styles.css).
class AppColors {
  AppColors._();

  static const navy = Color(0xFF102753);
  static const navyDark = Color(0xFF0A1A3A);
  static const gold = Color(0xFFF7C528);
  static const goldSoft = Color(0xFFFDF0BF);
  static const cream = Color(0xFFF4F7FC);

  /// Fond des écrans en mode clair : un ton un peu plus soutenu que [cream],
  /// pour que les cartes blanches des listes ressortent nettement.
  static const canvas = Color(0xFFE9EFF9);
  static const paper = Color(0xFFFFFFFF);
  static const ink = Color(0xFF141A2B);
  static const line = Color(0xFFDDE4F0);

  /// Texte secondaire (version adoucie du bleu marine du site).
  static const muted = Color(0xFF4A5875);

  // Mode sombre
  static const darkBg = Color(0xFF081327);
  static const darkSurface = Color(0xFF102753);
  static const darkSurfaceHigh = Color(0xFF18305F);
  static const darkLine = Color(0xFF26407A);
  static const darkMuted = Color(0xFFA9B6D3);

  // Statuts
  static const success = Color(0xFF2E8B6A);
  static const danger = Color(0xFFC0392B);
}
