class ShoppingItem {
  final int id;
  final String name;
  final int quantity;
  final bool bought;

  const ShoppingItem({
    required this.id,
    required this.name,
    required this.quantity,
    this.bought = false,
  });

  ShoppingItem copyWith({bool? bought}) {
    return ShoppingItem(
      id: id,
      name: name,
      quantity: quantity,
      bought: bought ?? this.bought,
    );
  }
}
