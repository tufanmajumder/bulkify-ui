import 'package:flutter/material.dart';

enum SortOption {
  defaultOrder,
  priceLowToHigh,
  priceHighToLow,
  discountHighToLow,
  nameAZ,
}

class VegetableProduct {
  final String id;
  final String name;
  final double price;
  final String unit;
  final int discountPercent;
  final Color badgeBgColor;
  final Color badgeTextColor;
  final String imageUrl;
  final String emojiFallback;
  final int quantity;

  const VegetableProduct({
    required this.id,
    required this.name,
    required this.price,
    this.unit = 'kg',
    required this.discountPercent,
    required this.badgeBgColor,
    required this.badgeTextColor,
    required this.imageUrl,
    required this.emojiFallback,
    this.quantity = 0,
  });

  double get discountedUnitPrice {
    if (discountPercent <= 0) return price;
    return price * (1 - discountPercent / 100);
  }

  double get lineTotal => discountedUnitPrice * quantity;

  VegetableProduct copyWith({int? quantity}) {
    return VegetableProduct(
      id: id,
      name: name,
      price: price,
      unit: unit,
      discountPercent: discountPercent,
      badgeBgColor: badgeBgColor,
      badgeTextColor: badgeTextColor,
      imageUrl: imageUrl,
      emojiFallback: emojiFallback,
      quantity: quantity ?? this.quantity,
    );
  }
}
