import 'dart:convert';

List<ModulProduct> modulProductFromJson(String str) =>
    List<ModulProduct>.from(
        json.decode(str).map((x) => ModulProduct.fromJson(x)));

String modulProductToJson(List<ModulProduct> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ModulProduct {
  final int id;
  final String name;
  final int price;
  final String description;

  ModulProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
  });

  factory ModulProduct.fromJson(Map<String, dynamic> json) => ModulProduct(
        id: json["id"],
        name: json["name"],
        price: json["price"],
        description: json["Description"] ?? "",
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "price": price,
        "Description": description,
      };
}
