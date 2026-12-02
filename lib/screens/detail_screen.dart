import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/pantry_store.dart';
import '../logic/pantry_logic.dart';
import 'form_screen.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.store, required this.itemId});

  final PantryStore store;
  final String itemId; // we keep the id, not the item, so edits show up here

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

  Future<void> _confirmDelete(BuildContext context, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete $name?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    // Only the Delete button returns true. Cancel or tapping outside = no change.
    if (confirmed != true) return;
    await store.delete(itemId);
    if (!context.mounted) return;
    Navigator.of(context).pop(); // back to the list
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final matches = store.items.where((i) => i.id == itemId);
        if (matches.isEmpty) {
          // The item was just deleted; the screen is closing.
          return const Scaffold();
        }
        final item = matches.first;
        final today = DateTime.now();
        final days = daysLeft(item.expiry, today);
        final status = statusFor(days);

        return Scaffold(
          appBar: AppBar(title: Text(item.name)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _row('Name', item.name),
              _row('Expiry date', DateFormat('yyyy-MM-dd').format(item.expiry)),
              _row('Days left', daysText(days)),
              _row(
                'Status',
                statusLabel(status),
                valueColor: _statusColor(status),
              ),
              _row('Quantity', item.quantityText),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => FormScreen(store: store, item: item),
                  ),
                ),
                icon: const Icon(Icons.edit),
                label: const Text('Edit'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _confirmDelete(context, item.name),
                icon: const Icon(Icons.delete),
                label: const Text('Delete'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _row(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}