import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:momoking_admin_app/models/vegetable_product.dart';

class VegetablesState {
  final List<VegetableProduct> products;
  final int minDiscountFilter;
  final bool onlyInCartFilter;
  final SortOption sortOption;

  const VegetablesState({
    required this.products,
    this.minDiscountFilter = 0,
    this.onlyInCartFilter = false,
    this.sortOption = SortOption.defaultOrder,
  });

  List<VegetableProduct> get displayedProducts {
    final list = products.where((p) {
      if (minDiscountFilter > 0 && p.discountPercent < minDiscountFilter) {
        return false;
      }
      if (onlyInCartFilter && p.quantity <= 0) {
        return false;
      }
      return true;
    }).toList();

    switch (sortOption) {
      case SortOption.priceLowToHigh:
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortOption.priceHighToLow:
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortOption.discountHighToLow:
        list.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
        break;
      case SortOption.nameAZ:
        list.sort((a, b) => a.name.compareTo(b.name));
        break;
      case SortOption.defaultOrder:
        break;
    }
    return list;
  }

  List<VegetableProduct> get cartItems =>
      products.where((p) => p.quantity > 0).toList();

  int get totalCartQty => cartItems.length;

  double get subtotal =>
      cartItems.fold(0.0, (sum, item) => sum + item.lineTotal);

  VegetablesState copyWith({
    List<VegetableProduct>? products,
    int? minDiscountFilter,
    bool? onlyInCartFilter,
    SortOption? sortOption,
  }) {
    return VegetablesState(
      products: products ?? this.products,
      minDiscountFilter: minDiscountFilter ?? this.minDiscountFilter,
      onlyInCartFilter: onlyInCartFilter ?? this.onlyInCartFilter,
      sortOption: sortOption ?? this.sortOption,
    );
  }
}

class VegetablesNotifier extends Notifier<VegetablesState> {
  @override
  VegetablesState build() {
    return const VegetablesState(
      products: [
        VegetableProduct(
          id: '1',
          name: 'Red Chili',
          price: 1.2,
          discountPercent: 10,
          badgeBgColor: Color(0xFFFDE9DF),
          badgeTextColor: Color(0xFFE67E22),
          imageUrl:
              'https://images.unsplash.com/photo-1588252303782-cb80119abd6d?auto=format&fit=crop&w=400&q=80',
          emojiFallback: '🌶️',
          quantity: 0,
        ),
        VegetableProduct(
          id: '2',
          name: 'Onion',
          price: 1.8,
          discountPercent: 5,
          badgeBgColor: Color(0xFFFDE9DF),
          badgeTextColor: Color(0xFFE67E22),
          imageUrl:
              'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?auto=format&fit=crop&w=400&q=80',
          emojiFallback: '🧅',
          quantity: 1,
        ),
        VegetableProduct(
          id: '3',
          name: 'Tomato',
          price: 2.5,
          discountPercent: 5,
          badgeBgColor: Color(0xFFFEF6D8),
          badgeTextColor: Color(0xFFD99B26),
          imageUrl:
              'https://images.unsplash.com/photo-1546470427-e26264be0b11?auto=format&fit=crop&w=400&q=80',
          emojiFallback: '🍅',
          quantity: 0,
        ),
        VegetableProduct(
          id: '4',
          name: 'Cabbage',
          price: 0.8,
          discountPercent: 15,
          badgeBgColor: Color(0xFFFEF6D8),
          badgeTextColor: Color(0xFFD99B26),
          imageUrl:
              'https://images.unsplash.com/photo-1594282486552-05b4d80fbb9f?auto=format&fit=crop&w=400&q=80',
          emojiFallback: '🥬',
          quantity: 0,
        ),
        VegetableProduct(
          id: '5',
          name: 'Cauliflower',
          price: 1.5,
          discountPercent: 10,
          badgeBgColor: Color(0xFFDCF5EA),
          badgeTextColor: Color(0xFF27AE60),
          imageUrl:
              'https://images.unsplash.com/photo-1568584711075-3d021a7c3ca3?auto=format&fit=crop&w=400&q=80',
          emojiFallback: '🥦',
          quantity: 0,
        ),
        VegetableProduct(
          id: '6',
          name: 'Carrot',
          price: 1.0,
          discountPercent: 10,
          badgeBgColor: Color(0xFFDCF5EA),
          badgeTextColor: Color(0xFF27AE60),
          imageUrl:
              'https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?auto=format&fit=crop&w=400&q=80',
          emojiFallback: '🥕',
          quantity: 0,
        ),
      ],
    );
  }

  void incrementQuantity(String productId) {
    final updated = [
      for (final p in state.products)
        if (p.id == productId) p.copyWith(quantity: p.quantity + 1) else p,
    ];
    state = state.copyWith(products: updated);
  }

  void decrementQuantity(String productId) {
    final updated = [
      for (final p in state.products)
        if (p.id == productId && p.quantity > 0)
          p.copyWith(quantity: p.quantity - 1)
        else
          p,
    ];
    state = state.copyWith(products: updated);
  }

  void setFilter({required int minDiscount, required bool onlyInCart}) {
    state = state.copyWith(
      minDiscountFilter: minDiscount,
      onlyInCartFilter: onlyInCart,
    );
  }

  void setSortOption(SortOption option) {
    state = state.copyWith(sortOption: option);
  }

  void clearCart() {
    final updated = [
      for (final p in state.products) p.copyWith(quantity: 0),
    ];
    state = state.copyWith(products: updated);
  }
}

final vegetablesProvider =
    NotifierProvider<VegetablesNotifier, VegetablesState>(
      VegetablesNotifier.new,
    );
