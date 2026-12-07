import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../data/meal_store.dart';
import '../models/pantry_item.dart';
import '../models/shopping_item.dart';
import '../widgets/section_card.dart';

class PantryScreen extends StatefulWidget {
  const PantryScreen({super.key, required this.store});

  final MealStore store;

  @override
  State<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends State<PantryScreen> {
  final _item = TextEditingController();
  bool showShopping = false;

  @override
  void dispose() {
    _item.dispose();
    super.dispose();
  }

  void _add() {
    final name = _item.text.trim();
    if (name.isEmpty) return;
    if (showShopping) {
      widget.store.addShoppingItem(name, 1);
    } else {
      widget.store.addPantryItem(name, 1);
    }
    _item.clear();
  }

  void _moveToPantry() {
    final moved = widget.store.moveBoughtToPantry();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Moved $moved ${moved == 1 ? 'item' : 'items'} to your pantry. +${moved * MealStore.xpPerItemBought} XP',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final store = widget.store;
        final pantry = store.pantry;
        final shopping = store.shoppingList;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            ScreenHeader(
              eyebrow: showShopping
                  ? '${store.boughtCount} of ${shopping.length} bought'
                  : '${pantry.length} items',
              title: showShopping ? 'Shopping list' : 'Pantry',
            ),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Pantry'),
                  selected: !showShopping,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => showShopping = false),
                ),
                ChoiceChip(
                  label: Text('Shopping (${shopping.length})'),
                  selected: showShopping,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => showShopping = true),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _item,
                    decoration: InputDecoration(
                      hintText: showShopping
                          ? 'Add something to buy'
                          : 'Add an ingredient',
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 12),
                RoundIconButton(
                  icon: Icons.add,
                  tooltip: 'Add',
                  onPressed: _add,
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (showShopping)
              ..._shoppingList(shopping)
            else
              ..._pantryList(pantry),
          ],
        );
      },
    );
  }

  List<Widget> _pantryList(List<PantryItem> items) {
    if (items.isEmpty) {
      return const [
        SectionCard(
          child: Text(
            'Your pantry is empty.',
            style: TextStyle(color: AppColors.muted),
          ),
        ),
      ];
    }
    return [
      for (final item in items) ...[
        SectionCard(
          padding: const EdgeInsets.fromLTRB(20, 14, 10, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Pill('QTY ${item.quantity}', color: AppColors.blueSoft),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remove',
                onPressed: () => widget.store.removePantryItem(item.id),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    ];
  }

  List<Widget> _shoppingList(List<ShoppingItem> items) {
    if (items.isEmpty) {
      return const [
        SectionCard(
          child: Text(
            'Nothing to buy. Add items you need for this week.',
            style: TextStyle(color: AppColors.muted),
          ),
        ),
      ];
    }
    final store = widget.store;
    return [
      for (final item in items) ...[
        SectionCard(
          color: item.bought ? AppColors.blueSoft : Colors.white,
          padding: const EdgeInsets.fromLTRB(8, 8, 10, 8),
          child: Row(
            children: [
              Checkbox(
                value: item.bought,
                onChanged: (_) => store.toggleBought(item.id),
              ),
              Expanded(
                child: Text(
                  item.name,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: item.bought ? AppColors.muted : AppColors.ink,
                    decoration: item.bought
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
              ),
              Pill('x${item.quantity}'),
              IconButton(
                tooltip: 'Remove',
                onPressed: () => store.removeShoppingItem(item.id),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
      ],
      const SizedBox(height: 8),
      PopButton(
        label: 'Move bought items to pantry',
        icon: Icons.kitchen_outlined,
        color: AppColors.blue,
        onPressed: store.boughtCount == 0 ? null : _moveToPantry,
      ),
    ];
  }
}
