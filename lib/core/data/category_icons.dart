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
