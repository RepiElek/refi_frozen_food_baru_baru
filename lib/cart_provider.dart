import 'package:flutter/material.dart';

class CartProvider extends ChangeNotifier {
  final List<Map<String, dynamic>> _items = [];

  List<Map<String, dynamic>> get items => List.unmodifiable(_items);

  int get totalItems => _items.fold(0, (sum, item) => sum + (item['qty'] as int));

  int get subtotal => _items.fold(
        0,
        (sum, item) => sum + (item['price'] as int) * (item['qty'] as int),
      );

  // Perbaikan: Cek berdasarkan ID
  bool isInCart(String productId) {
    return _items.any((item) => item['id'] == productId);
  }

  void addItem({
    required String id,      // Tambahkan ID
    required String name,
    required int price,
    required String image,
    required int stock,      // Pastikan stock dikirim dari UI
  }) {
    if (!isInCart(id)) {
      _items.add({
        'id': id,            // Simpan ID
        'name': name,
        'price': price,
        'qty': 1,
        'image': image,
        'stock': stock,
      });
      notifyListeners();
    }
  }

  void removeItem(String productId) {
    _items.removeWhere((item) => item['id'] == productId);
    notifyListeners();
  }

  void increment(String productId) {
    final idx = _items.indexWhere((item) => item['id'] == productId);
    if (idx != -1) {
      final item = _items[idx];
      if (item['qty'] < item['stock']) {
        _items[idx] = {...item, 'qty': item['qty'] + 1};
        notifyListeners();
      }
    }
  }

  void decrement(String productId) {
    final idx = _items.indexWhere((item) => item['id'] == productId);
    if (idx != -1 && _items[idx]['qty'] > 1) {
      final item = _items[idx];
      _items[idx] = {...item, 'qty': item['qty'] - 1};
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  String formatRupiah(int amount) {
    final str = amount.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
      count++;
    }
    return 'Rp ${buffer.toString().split('').reversed.join()}';
  }
}