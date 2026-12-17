import 'package:flutter/material.dart';

/// Relative icon per service category (admin-managed names, so match
/// by keyword with a handyman fallback for unknown trades).
IconData categoryIcon(String name) {
  final n = name.trim().toLowerCase();
  bool has(List<String> keys) => keys.any(n.contains);
  if (has(['electric'])) return Icons.electrical_services_outlined;
  if (has(['plumb', 'pipe', 'sanitary'])) return Icons.plumbing_outlined;
  if (has(['paint'])) return Icons.format_paint_outlined;
  if (has(['ac ', 'a/c', 'air condition', 'hvac', 'refriger', 'fridge'])) {
    return Icons.ac_unit_outlined;
  }
  if (has(['mechanic', 'car ', 'auto', 'vehicle', 'bike'])) {
    return Icons.car_repair_outlined;
  }
  if (has(['carpent', 'wood', 'furniture'])) return Icons.carpenter_outlined;
  if (has(['clean'])) return Icons.cleaning_services_outlined;
  if (has(['tailor', 'stitch', 'sew'])) return Icons.checkroom_outlined;
  if (has(['cook', 'chef', 'food', 'cater'])) {
    return Icons.restaurant_outlined;
  }
  if (has(['garden', 'lawn', 'plant'])) return Icons.yard_outlined;
  if (has(['mason', 'brick', 'construct', 'cement'])) {
    return Icons.foundation_outlined;
  }
  if (has(['welder', 'welding', 'iron', 'steel'])) {
    return Icons.precision_manufacturing_outlined;
  }
  if (has(['tile', 'marble', 'floor'])) return Icons.grid_view_outlined;
  if (has(['roof'])) return Icons.roofing_outlined;
  if (has(['pest', 'fumigat'])) return Icons.pest_control_outlined;
  if (has(['laundry', 'wash', 'iron press'])) {
    return Icons.local_laundry_service_outlined;
  }
  if (has(['move', 'pack', 'shift', 'transport'])) {
    return Icons.local_shipping_outlined;
  }
  if (has(['beauty', 'salon', 'hair', 'barber'])) {
    return Icons.content_cut_outlined;
  }
  if (has(['cctv', 'camera', 'security'])) return Icons.videocam_outlined;
  if (has(['solar'])) return Icons.solar_power_outlined;
  if (has(['generator', 'ups', 'battery'])) return Icons.battery_charging_full;
  if (has(['water', 'tank', 'motor pump'])) return Icons.water_drop_outlined;
  if (has(['glass', 'aluminium', 'aluminum', 'window'])) {
    return Icons.window_outlined;
  }
  if (has(['lock', 'key'])) return Icons.key_outlined;
  if (has(['appliance', 'washing machine', 'microwave', 'oven'])) {
    return Icons.kitchen_outlined;
  }
  return Icons.handyman_outlined;
}

/// Curated icons Admin can assign to a category at runtime. Stored in
/// Firestore as the stable [key]; unknown/empty keys fall back to the
/// keyword-matched [categoryIcon] so existing categories keep working.
class CategoryIconChoice {
  const CategoryIconChoice(this.key, this.label, this.icon);
  final String key;
  final String label;
  final IconData icon;
}

const categoryIconChoices = <CategoryIconChoice>[
  CategoryIconChoice(
      'electric', 'Electric', Icons.electrical_services_outlined),
  CategoryIconChoice('plumbing', 'Plumbing', Icons.plumbing_outlined),
  CategoryIconChoice('paint', 'Paint', Icons.format_paint_outlined),
  CategoryIconChoice('ac', 'AC', Icons.ac_unit_outlined),
  CategoryIconChoice('car', 'Car', Icons.car_repair_outlined),
  CategoryIconChoice('carpenter', 'Carpenter', Icons.carpenter_outlined),
  CategoryIconChoice('cleaning', 'Cleaning', Icons.cleaning_services_outlined),
  CategoryIconChoice('tailor', 'Tailor', Icons.checkroom_outlined),
  CategoryIconChoice('cook', 'Cook', Icons.restaurant_outlined),
  CategoryIconChoice('garden', 'Garden', Icons.yard_outlined),
  CategoryIconChoice('mason', 'Mason', Icons.foundation_outlined),
  CategoryIconChoice(
      'welder', 'Welder', Icons.precision_manufacturing_outlined),
  CategoryIconChoice('tile', 'Tile', Icons.grid_view_outlined),
  CategoryIconChoice('roof', 'Roof', Icons.roofing_outlined),
  CategoryIconChoice('pest', 'Pest', Icons.pest_control_outlined),
  CategoryIconChoice(
      'laundry', 'Laundry', Icons.local_laundry_service_outlined),
  CategoryIconChoice('moving', 'Moving', Icons.local_shipping_outlined),
  CategoryIconChoice('salon', 'Salon', Icons.content_cut_outlined),
  CategoryIconChoice('cctv', 'CCTV', Icons.videocam_outlined),
  CategoryIconChoice('solar', 'Solar', Icons.solar_power_outlined),
  CategoryIconChoice('battery', 'Battery', Icons.battery_charging_full),
  CategoryIconChoice('water', 'Water', Icons.water_drop_outlined),
  CategoryIconChoice('window', 'Window', Icons.window_outlined),
  CategoryIconChoice('lock', 'Lock', Icons.key_outlined),
  CategoryIconChoice('appliance', 'Appliance', Icons.kitchen_outlined),
  CategoryIconChoice('tools', 'Tools', Icons.handyman_outlined),
  CategoryIconChoice('home', 'Home', Icons.home_outlined),
  CategoryIconChoice('security', 'Security', Icons.shield_outlined),
];

bool isValidCategoryIconKey(Object? key) =>
    key is String &&
    (key.isEmpty || categoryIconChoices.any((c) => c.key == key));

/// Stored Admin icon wins; empty/unknown falls back to keyword match.
IconData categoryIconFor(String name, String? storedKey) {
  for (final c in categoryIconChoices) {
    if (c.key == storedKey) return c.icon;
  }
  return categoryIcon(name);
}
