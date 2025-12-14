import 'package:flutter/material.dart';

class IconUtils {
  // Map icon codes to constant IconData values
  static IconData getIconData(int iconCode) {
    switch (iconCode) {
      // Expense icons
      case 0xe56c: // Icons.restaurant
        return Icons.restaurant;
      case 0xe531: // Icons.directions_car
        return Icons.directions_car;
      case 0xf1cc: // Icons.shopping_bag
        return Icons.shopping_bag;
      case 0xe404: // Icons.movie
        return Icons.movie;
      case 0xf1db: // Icons.receipt_long
        return Icons.receipt_long;
      case 0xe548: // Icons.local_hospital
        return Icons.local_hospital;
      case 0xea43: // Icons.school
        return Icons.school;
      case 0xe539: // Icons.flight
        return Icons.flight;
      case 0xe88a: // Icons.home
        return Icons.home;
      case 0xe32a: // Icons.security
        return Icons.security;
      case 0xe5d4: // Icons.more_horiz
        return Icons.more_horiz;

      // Income icons
      case 0xe227: // Icons.attach_money
        return Icons.attach_money;
      case 0xe0af: // Icons.business
        return Icons.business;
      case 0xe8e5: // Icons.trending_up
        return Icons.trending_up;
      case 0xe8f9: // Icons.work
        return Icons.work;
      case 0xe8f6: // Icons.card_giftcard
        return Icons.card_giftcard;

      // Default fallback
      default:
        return Icons.category;
    }
  }
}
