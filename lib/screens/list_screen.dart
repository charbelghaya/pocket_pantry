import 'package:flutter/material.dart';

import '../data/pantry_store.dart';
import '../logic/pantry_logic.dart';
import 'form_screen.dart';  
import 'detail_screen.dart';

class ListScreen extends StatelessWidget {
  const ListScreen({super.key, required this.store});

  final PantryStore store;

  Color _statusColor(ItemStatus status) {
    switch (status) {
      case ItemStatus.expired:
        return Colors.red.shade700;
      case ItemStatus.soon:
        return Colors.orange.shade800;
      case ItemStatus.ok:
        return Colors.green.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds this screen every time the store calls notifyListeners().
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final today = DateTime.now();
        final items = sortItems(store.items, today);

        return Scaffold(
          appBar: AppBar(title: Text('PocketPantry (${items.length})')),
          body: items.isEmpty
              ? const Center(child: Text('Your pantry is empty'))
              : ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final days = daysLeft(item.expiry, today);
                    final status = statusFor(days);
                    final color = _statusColor(status);

                    return ListTile(
                      title: Text(item.name),
                      subtitle: Text('${daysText(days)} · ${item.quantityText}'),
                      trailing: Text(
                        statusLabel(status),
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      // Step 8 will open the detail screen here.
                      onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                      builder: (_) => DetailScreen(store: store, itemId: item.id),
                      ),
                      ),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton.extended(
            // Step 6 will open the add screen here.
            onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => FormScreen(store: store)),
),
            icon: const Icon(Icons.add),
            label: const Text('Add item'),
          ),
        );
      },
    );
  }
}