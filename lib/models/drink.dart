import 'package:json_annotation/json_annotation.dart';

part 'drink.g.dart';

@JsonSerializable()
class Drink {
  final int? id;

  @JsonKey(name: 'title')
  final String name;

  final double price;

  final String description;

  @JsonKey(name: 'thumbnail')
  final String imageUrl;

  Drink({
    this.id,
    required this.name,
    required this.price,
    this.description = 'Premium coffee beverage crafted with finest ingredients.',
    this.imageUrl = 'assets/cafe.png',
  });

  factory Drink.fromJson(Map<String, dynamic> json) => _$DrinkFromJson(json);

  Map<String, dynamic> toJson() => _$DrinkToJson(this);

  Drink copyWith({
    int? id,
    String? name,
    double? price,
    String? description,
    String? imageUrl,
  }) {
    return Drink(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}