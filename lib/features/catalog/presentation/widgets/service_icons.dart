import 'package:flutter/material.dart';

/// Traduit les clés d'icône du domaine en icônes Material.
IconData iconForKey(String key) {
  switch (key) {
    case 'washer':
      return Icons.local_laundry_service_outlined;
    case 'iron':
      return Icons.iron_outlined;
    case 'hanger':
      return Icons.checkroom_outlined;
    case 'dry':
      return Icons.dry_cleaning_outlined;
    case 'bed':
      return Icons.bed_outlined;
    case 'curtain':
      return Icons.curtains_closed_outlined;
    case 'shirt':
    default:
      return Icons.checkroom;
  }
}
