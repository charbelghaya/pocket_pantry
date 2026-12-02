import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/pantry_store.dart';
import '../models/pantry_item.dart';
import '../services/barcode_service.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key, required this.store, this.item});

  final PantryStore store;
  final PantryItem? item; // null = add a new item, not null = edit it

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  static const List<String> units = ['pcs', 'kg', 'L'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  final _dateController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _barcodeService = BarcodeService();
  bool _loading = false;
  String? _lookupMessage;
  late String _unit;
  DateTime? _expiry;

  bool get _isEditing => widget.item != null;

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _nameController = TextEditingController(text: item?.name ?? '');
    _quantityController =
        TextEditingController(text: item == null ? '' : '${item.quantity}');
    _unit = item?.unit ?? units.first;
    _expiry = item?.expiry;
    if (_expiry != null) _dateController.text = _formatDate(_expiry!);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _dateController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  Future<void> _pickDate() async {
    // When adding, the picker does not allow past dates.
    final firstDate = _isEditing ? DateTime(2000) : _today;
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiry ?? _today,
      firstDate: firstDate,
      lastDate: DateTime(_today.year + 10),
    );
    if (picked != null) {
      setState(() {
        _expiry = picked;
        _dateController.text = _formatDate(picked);
      });
    }
  }

  String? _validateName(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Name is required';
    if (text.length > 40) return 'Name must be at most 40 characters';
    return null;
  }

  String? _validateDate(String? value) {
    if (_expiry == null) return 'Choose an expiry date';
    if (!_isEditing && _expiry!.isBefore(_today)) {
      return 'Expiry date cannot be in the past';
    }
    return null;
  }

  String? _validateQuantity(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Quantity is required';
    final number = int.tryParse(text);
    if (number == null) return 'Enter a whole number';
    if (number <= 0) return 'Quantity must be greater than 0';
    return null;
  }

  Future<void> _lookup() async {
    final barcode = _barcodeController.text.trim();
    if (barcode.isEmpty) {
      setState(() => _lookupMessage = 'Enter a barcode first');
      return;
    }

    setState(() {
      _loading = true; // shows the spinner and disables the button
      _lookupMessage = null;
    });

    final result = await _barcodeService.lookup(barcode);
    if (!mounted) return; // the screen may have been closed while waiting

    setState(() {
      _loading = false;
      switch (result.status) {
        case LookupStatus.found:
          _nameController.text = result.name!;
        case LookupStatus.notFound:
          _lookupMessage = 'Product not found';
        case LookupStatus.failed:
          _lookupMessage = 'No connection, try again';
      }
    });
  }

  Future<void> _save() async {
    // Nothing is saved unless every field is valid.
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final quantity = int.parse(_quantityController.text.trim());

    if (_isEditing) {
      await widget.store.update(widget.item!.copyWith(
        name: name,
        expiry: _expiry,
        quantity: quantity,
        unit: _unit,
      ));
    } else {
      await widget.store.add(PantryItem(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        expiry: _expiry!,
        quantity: quantity,
        unit: _unit,
      ));
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit item' : 'Add item')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              validator: _validateName,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _barcodeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Barcode (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    onPressed: _loading ? null : _lookup,
                    child: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Look up'),
                  ),
                ),
              ],
            ),
            if (_lookupMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _lookupMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _dateController,
              readOnly: true,
              onTap: _pickDate,
              decoration: const InputDecoration(
                labelText: 'Expiry date',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
              validator: _validateDate,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Quantity',
                      border: OutlineInputBorder(),
                    ),
                    validator: _validateQuantity,
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 110,
                  child: DropdownButtonFormField<String>(
                    initialValue: _unit,
                    decoration: const InputDecoration(
                      labelText: 'Unit',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final u in units)
                        DropdownMenuItem(value: u, child: Text(u)),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _unit = value);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}