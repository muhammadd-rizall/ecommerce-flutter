import 'dart:convert';

class ModelCartItem {
  final int id;
  final String name;
  int quantity;
  final double price;

  ModelCartItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.price,
  });

  factory ModelCartItem.fromJson(Map<String, dynamic> json) {
    return ModelCartItem(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      quantity: json['quantity'] ?? 1,
      price: (json['price'] is int)
          ? (json['price'] as int).toDouble()
          : (json['price'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'price': price,
    };
  }
}

class ModelCart {
  List<ModelCartItem> items;
  double total;

  ModelCart({
    required this.items,
    required this.total,
  });

  factory ModelCart.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List? ?? [];
    final parsedItems = itemsJson.map((e) {
      if (e is Map<String, dynamic>) {
        return ModelCartItem.fromJson(e);
      } else if (e is Map) {
        // fallback jika Map<dynamic, dynamic>
        return ModelCartItem.fromJson(Map<String, dynamic>.from(e));
      } else {
        return ModelCartItem(id: 0, name: '', quantity: 1, price: 0.0);
      }
    }).toList();

    double totalValue;
    if (json['total'] is int) {
      totalValue = (json['total'] as int).toDouble();
    } else if (json['total'] is double) {
      totalValue = json['total'] as double;
    } else {
      totalValue = 0.0;
    }

    return ModelCart(
      items: parsedItems,
      total: totalValue,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'items': items.map((e) => e.toJson()).toList(),
      'total': total,
    };
  }
}
