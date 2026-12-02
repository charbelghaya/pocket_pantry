  class PantryItem {
  final String id;
  final String name;
  final DateTime expiry; // date only (time is ignored)
  final int quantity;    // whole number > 0
  final String unit;     // 'pcs', 'kg' or 'L'

  const PantryItem({
    required this.id,
    required this.name,
    required this.expiry,
    required this.quantity,
    required this.unit,
  });

  /// Shown on the list and detail screens, e.g. "2 kg"
  String get quantityText => '$quantity $unit';

  PantryItem copyWith({
    String? name,
    DateTime? expiry,
    int? quantity,
    String? unit,
  }) =>
      PantryItem(
        id: id,
        name: name ?? this.name,
        expiry: expiry ?? this.expiry,
        quantity: quantity ?? this.quantity,
        unit: unit ?? this.unit,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'expiry': expiry.toIso8601String(),
        'quantity': quantity,
        'unit': unit,
      };

  factory PantryItem.fromJson(Map<String, dynamic> json) => PantryItem(
        id: json['id'] as String,
        name: json['name'] as String,
        expiry: DateTime.parse(json['expiry'] as String),
        quantity: json['quantity'] as int,
        unit: json['unit'] as String,
      );
}