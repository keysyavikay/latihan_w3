// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'drink.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Drink _$DrinkFromJson(Map<String, dynamic> json) => Drink(
  id: (json['id'] as num?)?.toInt(),
  name: json['title'] as String,
  price: (json['price'] as num).toDouble(),
  description:
      json['description'] as String? ??
      'Premium coffee beverage crafted with finest ingredients.',
  imageUrl: json['thumbnail'] as String? ?? 'assets/cafe.png',
);

Map<String, dynamic> _$DrinkToJson(Drink instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.name,
  'price': instance.price,
  'description': instance.description,
  'thumbnail': instance.imageUrl,
};
