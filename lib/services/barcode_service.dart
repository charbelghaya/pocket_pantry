import 'dart:convert';

import 'package:http/http.dart' as http;

enum LookupStatus { found, notFound, failed }

class LookupResult {
  const LookupResult(this.status, [this.name]);

  final LookupStatus status;
  final String? name; // only set when status is found
}

class BarcodeService {
  Future<LookupResult> lookup(String barcode) async {
    try {
      final uri = Uri.parse(
        'https://world.openfoodfacts.org/api/v2/product/'
        '${Uri.encodeComponent(barcode)}.json?fields=product_name',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      // Server errors are a failure, not "product not found".
      if (response.statusCode >= 500) {
        return const LookupResult(LookupStatus.failed);
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['status'] == 0) {
        return const LookupResult(LookupStatus.notFound);
      }

      final product = data['product'] as Map<String, dynamic>?;
      final name = (product?['product_name'] as String?)?.trim() ?? '';
      if (name.isEmpty) return const LookupResult(LookupStatus.notFound);

      return LookupResult(LookupStatus.found, name);
    } catch (_) {
      // No internet, timeout, or unreadable answer.
      return const LookupResult(LookupStatus.failed);
    }
  }
}