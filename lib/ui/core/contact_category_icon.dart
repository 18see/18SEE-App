import 'package:material_ui/material_ui.dart';

IconData contactCategoryIcon(String category) {
  return switch (category) {
    'registration' => Icons.badge_outlined,
    'travel' => Icons.directions_car_outlined,
    'accommodation' => Icons.hotel_outlined,
    'food' => Icons.restaurant_outlined,
    'general' => Icons.help_outline,
    _ => Icons.help_outline,
  };
}
