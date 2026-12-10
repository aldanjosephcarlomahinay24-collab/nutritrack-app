import 'package:flutter/material.dart';

class PantryItem {
  final int id;
  final String name;
  final double quantity;
  final String unit;
  final String category;
  final DateTime? expiresOn;

  const PantryItem({
    required this.id,
    required this.name,
    required this.quantity,
    this.unit = 'pcs',
    this.category = 'Other',
    this.expiresOn,
  });

  static const units = ['pcs', 'packs', 'cans', 'kg', 'g', 'L', 'mL'];
  static const categories = [
    'Grains',
    'Protein',
    'Produce',
    'Dairy',
    'Canned',
    'Snacks',
    'Drinks',
    'Condiments',
    'Other',
  ];

  double get step => switch (unit) {
    'kg' || 'L' => 0.25,
    'g' || 'mL' => 50,
    _ => 1,
  };

  bool get isLow => switch (unit) {
    'kg' || 'L' => quantity <= 0.25,
    'g' || 'mL' => quantity <= 100,
    _ => quantity <= 1,
  };

  int? get daysLeft => expiresOn == null
      ? null
      : DateUtils.dateOnly(expiresOn!)
            .difference(DateUtils.dateOnly(DateTime.now()))
            .inDays;

  bool get useSoon => daysLeft != null && daysLeft! <= 3;

  String? get expiryLabel {
    final d = daysLeft;
    if (d == null) return null;
    if (d < 0) return 'EXPIRED';
    if (d == 0) return 'USE TODAY';
    if (d == 1) return 'USE TOMORROW';
    if (d <= 3) return 'USE IN $d DAYS';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return 'EXP ${months[expiresOn!.month - 1].toUpperCase()} ${expiresOn!.day}';
  }

  String get quantityLabel {
    final q = quantity == quantity.roundToDouble()
        ? quantity.toStringAsFixed(0)
        : quantity.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), '');
    return '$q $unit';
  }

  PantryItem copyWith({
    String? name,
    double? quantity,
    String? unit,
    String? category,
    DateTime? expiresOn,
    bool clearExpiry = false,
  }) {
    return PantryItem(
      id: id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      category: category ?? this.category,
      expiresOn: clearExpiry ? null : expiresOn ?? this.expiresOn,
    );
  }
}
