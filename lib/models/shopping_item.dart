import 'pantry_item.dart';

class ShoppingItem {
  final int id;
  final String name;
  final double quantity;
  final String unit;
  final String category;
  final bool bought;

  const ShoppingItem({
    required this.id,
    required this.name,
    required this.quantity,
    this.unit = 'pcs',
    this.category = 'Other',
    this.bought = false,
  });

  String get quantityLabel => PantryItem(
    id: id,
    name: name,
    quantity: quantity,
    unit: unit,
  ).quantityLabel;

  ShoppingItem copyWith({
    String? name,
    double? quantity,
    String? unit,
    String? category,
    bool? bought,
  }) {
    return ShoppingItem(
      id: id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      category: category ?? this.category,
      bought: bought ?? this.bought,
    );
  }
}
