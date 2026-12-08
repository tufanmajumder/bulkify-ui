import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ============================================================================
// RIVERPOD 3.x NOTIFIER PROVIDERS (BEGINNER-FRIENDLY)
// ============================================================================

/// Selected tab in BottomNavigationBar (0: Home, 1: Browse, 2: Reorder, 3: Orders, 4: Account)
class BottomNavNotifier extends Notifier<int> {
  @override
  int build() => 0;

  set state(int value) => super.state = value;
  void setIndex(int index) => state = index;
}

final bottomNavIndexProvider = NotifierProvider<BottomNavNotifier, int>(
  BottomNavNotifier.new,
);

/// Current Delivery Location and Slot
class DeliverySlotNotifier extends Notifier<String> {
  @override
  String build() => 'Salt Lake - Tomorrow 6-8 AM';

  set state(String value) => super.state = value;
  void setSlot(String slot) => state = slot;
}

final deliverySlotProvider = NotifierProvider<DeliverySlotNotifier, String>(
  DeliverySlotNotifier.new,
);

/// Active promo banner carousel index
class ActivePromoNotifier extends Notifier<int> {
  @override
  int build() => 0;

  set state(int value) => super.state = value;
  void setIndex(int index) => state = index;
}

final activePromoIndexProvider = NotifierProvider<ActivePromoNotifier, int>(
  ActivePromoNotifier.new,
);

/// Number of items in the floating cart pill
class CartItemCountNotifier extends Notifier<int> {
  @override
  int build() => 3;

  set state(int value) => super.state = value;
  void setCount(int count) => state = count;
}

final cartItemCountProvider = NotifierProvider<CartItemCountNotifier, int>(
  CartItemCountNotifier.new,
);

/// Total price in the floating cart pill
class CartTotalNotifier extends Notifier<int> {
  @override
  int build() => 412;

  set state(int value) => super.state = value;
  void setTotal(int total) => state = total;
}

final cartTotalProvider = NotifierProvider<CartTotalNotifier, int>(
  CartTotalNotifier.new,
);

/// Search query string
class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => 'pyaz';

  set state(String value) => super.state = value;
  void setQuery(String query) => state = query;
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

/// Active filter tab in Search Screen (0: Items, 1: Categories, 2: Brands)
class SearchFilterTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  set state(int value) => super.state = value;
  void setTab(int index) => state = index;
}

final searchFilterTabProvider =
    NotifierProvider<SearchFilterTabNotifier, int>(
  SearchFilterTabNotifier.new,
);

// ============================================================================
// DATA MODELS & PROVIDERS
// ============================================================================

/// Search product item model
class SearchProductItem {
  final String id;
  final String name;
  final String subtitle;
  final int price;
  final int quantity;
  final Color bgColor;
  final String emoji;
  final bool isOutOfStock;
  final bool isNotified;

  const SearchProductItem({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.price,
    this.quantity = 0,
    required this.bgColor,
    this.emoji = '🧅',
    this.isOutOfStock = false,
    this.isNotified = false,
  });

  SearchProductItem copyWith({
    String? id,
    String? name,
    String? subtitle,
    int? price,
    int? quantity,
    Color? bgColor,
    String? emoji,
    bool? isOutOfStock,
    bool? isNotified,
  }) {
    return SearchProductItem(
      id: id ?? this.id,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      bgColor: bgColor ?? this.bgColor,
      emoji: emoji ?? this.emoji,
      isOutOfStock: isOutOfStock ?? this.isOutOfStock,
      isNotified: isNotified ?? this.isNotified,
    );
  }
}

/// Search products notifier
class SearchProductsNotifier extends Notifier<List<SearchProductItem>> {
  @override
  List<SearchProductItem> build() {
    return const [
      SearchProductItem(
        id: 'onion_reg',
        name: 'Onion (Regular), 5 Kg',
        subtitle: '₹273 · ₹54.6/kg · bought 6×',
        price: 273,
        quantity: 2,
        bgColor: Color(0xFFFEF3C7),
        emoji: '🧅',
      ),
      SearchProductItem(
        id: 'onion_small',
        name: 'Onion (Small), 1 Kg',
        subtitle: '₹39 · ₹39/kg',
        price: 39,
        quantity: 0,
        bgColor: Color(0xFFF3E8FF),
        emoji: '🧅',
      ),
      SearchProductItem(
        id: 'spring_onion',
        name: 'Spring Onion, 250 gm',
        subtitle: '₹17 · ₹68/kg',
        price: 17,
        quantity: 0,
        bgColor: Color(0xFFDCFCE7),
        emoji: '🌱',
      ),
      SearchProductItem(
        id: 'onion_red',
        name: 'Onion (Red), 10 Kg',
        subtitle: 'Out of stock · similar items',
        price: 520,
        quantity: 0,
        bgColor: Color(0xFFEFF6FF),
        emoji: '🧅',
        isOutOfStock: true,
      ),
    ];
  }

  void increment(String id) {
    state = [
      for (final item in state)
        if (item.id == id)
          item.copyWith(quantity: item.quantity + 1)
        else
          item,
    ];
  }

  void decrement(String id) {
    state = [
      for (final item in state)
        if (item.id == id && item.quantity > 0)
          item.copyWith(quantity: item.quantity - 1)
        else
          item,
    ];
  }

  void toggleNotify(String id) {
    state = [
      for (final item in state)
        if (item.id == id)
          item.copyWith(isNotified: !item.isNotified)
        else
          item,
    ];
  }
}

final searchProductsProvider =
    NotifierProvider<SearchProductsNotifier, List<SearchProductItem>>(
  SearchProductsNotifier.new,
);

/// Category item model
class CategoryItem {
  final String id;
  final String name;
  final IconData icon;
  final String emoji;
  final Color? accentColor;

  const CategoryItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.emoji,
    this.accentColor,
  });
}

/// Provider supplying the 12 categories shown on the Home screen
final categoriesProvider = Provider<List<CategoryItem>>((ref) {
  return const [
    CategoryItem(
      id: 'veg',
      name: 'Veg',
      icon: Icons.eco_rounded,
      emoji: '🥬',
      accentColor: Color(0xFF2E7D32),
    ),
    CategoryItem(
      id: 'oils',
      name: 'Edible Oils',
      icon: Icons.opacity_rounded,
      emoji: '🛢️',
      accentColor: Color(0xFFE65100),
    ),
    CategoryItem(
      id: 'pulses',
      name: 'Pulses',
      icon: Icons.grain_rounded,
      emoji: '🥣',
      accentColor: Color(0xFFF57F17),
    ),
    CategoryItem(
      id: 'flours',
      name: 'Flours',
      icon: Icons.bakery_dining_rounded,
      emoji: '🌾',
      accentColor: Color(0xFF8D6E63),
    ),
    CategoryItem(
      id: 'dairy',
      name: 'Fresh Dairy',
      icon: Icons.local_drink_rounded,
      emoji: '🥛',
      accentColor: Color(0xFF1976D2),
    ),
    CategoryItem(
      id: 'rice',
      name: 'Rice & Rice\nProducts',
      icon: Icons.rice_bowl_rounded,
      emoji: '🍚',
      accentColor: Color(0xFF5D4037),
    ),
    CategoryItem(
      id: 'butter',
      name: 'Butter\n& Cheese',
      icon: Icons.breakfast_dining_rounded,
      emoji: '🧀',
      accentColor: Color(0xFFFBC02D),
    ),
    CategoryItem(
      id: 'non_veg',
      name: 'Chicken\n& Eggs',
      icon: Icons.egg_rounded,
      emoji: '🍗',
      accentColor: Color(0xFFD84315),
    ),
    CategoryItem(
      id: 'masala',
      name: 'Masala,\nSalt & Sugar',
      icon: Icons.soup_kitchen_rounded,
      emoji: '🧂',
      accentColor: Color(0xFFC2185B),
    ),
    CategoryItem(
      id: 'sauces',
      name: 'Sauces &\nSeasoning',
      icon: Icons.liquor_rounded,
      emoji: '🥫',
      accentColor: Color(0xFFE53935),
    ),
    CategoryItem(
      id: 'instant',
      name: 'Frozen &\nInstant Food',
      icon: Icons.ramen_dining_rounded,
      emoji: '🍜',
      accentColor: Color(0xFF00897B),
    ),
    CategoryItem(
      id: 'cleaning',
      name: 'Cleaning &\nConsumab..',
      icon: Icons.cleaning_services_rounded,
      emoji: '🧴',
      accentColor: Color(0xFF0288D1),
    ),
  ];
});

// ============================================================================
// FRUITS & VEGETABLES CATEGORY SCREEN STATE
// ============================================================================

class CategoryProductItem {
  final String id;
  final String subcategory;
  final String name;
  final String ratingAndTier;
  final List<String> packSizes;
  final int selectedPackIndex;
  final int pricePerKg;
  final int quantity;
  final Color bgColor;

  const CategoryProductItem({
    required this.id,
    required this.subcategory,
    required this.name,
    required this.ratingAndTier,
    required this.packSizes,
    this.selectedPackIndex = 0,
    required this.pricePerKg,
    this.quantity = 0,
    required this.bgColor,
  });

  CategoryProductItem copyWith({
    int? selectedPackIndex,
    int? quantity,
  }) {
    return CategoryProductItem(
      id: id,
      subcategory: subcategory,
      name: name,
      ratingAndTier: ratingAndTier,
      packSizes: packSizes,
      selectedPackIndex: selectedPackIndex ?? this.selectedPackIndex,
      pricePerKg: pricePerKg,
      quantity: quantity ?? this.quantity,
      bgColor: bgColor,
    );
  }
}

class SelectedSubcategoryNotifier extends Notifier<String> {
  @override
  String build() => 'Veg';

  void select(String category) => state = category;
}

final selectedSubcategoryProvider =
    NotifierProvider<SelectedSubcategoryNotifier, String>(
  SelectedSubcategoryNotifier.new,
);

class CategoryFilterChipNotifier extends Notifier<int> {
  @override
  int build() => 1; // Default: "Bought before"

  void select(int index) => state = index;
}

final categoryFilterChipProvider =
    NotifierProvider<CategoryFilterChipNotifier, int>(
  CategoryFilterChipNotifier.new,
);

class CategoryProductsNotifier extends Notifier<List<CategoryProductItem>> {
  @override
  List<CategoryProductItem> build() {
    return const [
      CategoryProductItem(
        id: 'cat_carrots',
        subcategory: 'Veg',
        name: 'Carrots (Big)',
        ratingAndTier: '4.8★ · ₹57/kg at 20 kg+',
        packSizes: ['1 kg', '5 kg'],
        pricePerKg: 58,
        quantity: 3,
        bgColor: Color(0xFFF3E8FF),
      ),
      CategoryProductItem(
        id: 'cat_chilli',
        subcategory: 'Veg',
        name: 'Green Chilli',
        ratingAndTier: '4.9★ · ₹56/kg at 10 kg+',
        packSizes: ['500 g', '1 kg'],
        pricePerKg: 60,
        quantity: 0,
        bgColor: Color(0xFFFCE7F3),
      ),
      CategoryProductItem(
        id: 'cat_mint',
        subcategory: 'Veg',
        name: 'Mint Leaves',
        ratingAndTier: '4.7★ · ₹64/kg at 5 kg+',
        packSizes: ['250 g', '500 g'],
        pricePerKg: 68,
        quantity: 0,
        bgColor: Color(0xFFDCFCE7),
      ),
      CategoryProductItem(
        id: 'cat_spinach',
        subcategory: 'Leafy',
        name: 'Fresh Spinach (Palak)',
        ratingAndTier: '4.8★ · ₹40/kg at 10 kg+',
        packSizes: ['500 g', '1 kg'],
        pricePerKg: 45,
        quantity: 0,
        bgColor: Color(0xFFDCFCE7),
      ),
      CategoryProductItem(
        id: 'cat_coriander',
        subcategory: 'Leafy',
        name: 'Coriander Leaves',
        ratingAndTier: '4.7★ · ₹70/kg at 5 kg+',
        packSizes: ['250 g', '500 g'],
        pricePerKg: 75,
        quantity: 0,
        bgColor: Color(0xFFDCFCE7),
      ),
      CategoryProductItem(
        id: 'cat_broccoli',
        subcategory: 'Exotic',
        name: 'Broccoli Florets',
        ratingAndTier: '4.9★ · ₹135/kg at 10 kg+',
        packSizes: ['500 g', '1 kg'],
        pricePerKg: 145,
        quantity: 0,
        bgColor: Color(0xFFDCFCE7),
      ),
      CategoryProductItem(
        id: 'cat_bell_pepper',
        subcategory: 'Exotic',
        name: 'Red & Yellow Bell Pepper',
        ratingAndTier: '4.8★ · ₹180/kg at 5 kg+',
        packSizes: ['500 g', '1 kg'],
        pricePerKg: 190,
        quantity: 0,
        bgColor: Color(0xFFFEF3C7),
      ),
      CategoryProductItem(
        id: 'cat_apple',
        subcategory: 'Fruits',
        name: 'Shimla Apple (Grade A)',
        ratingAndTier: '4.8★ · ₹145/kg at 15 kg+',
        packSizes: ['2 kg', '5 kg'],
        pricePerKg: 155,
        quantity: 0,
        bgColor: Color(0xFFFCE7F3),
      ),
      CategoryProductItem(
        id: 'cat_banana',
        subcategory: 'Fruits',
        name: 'Robusta Banana',
        ratingAndTier: '4.7★ · ₹42/kg at 10 kg+',
        packSizes: ['1 kg', '5 kg'],
        pricePerKg: 48,
        quantity: 0,
        bgColor: Color(0xFFFEF3C7),
      ),
      CategoryProductItem(
        id: 'cat_peas',
        subcategory: 'Frozen',
        name: 'Frozen Green Peas',
        ratingAndTier: '4.9★ · ₹110/kg at 10 kg+',
        packSizes: ['1 kg', '5 kg'],
        pricePerKg: 118,
        quantity: 0,
        bgColor: Color(0xFFE0F2FE),
      ),
      CategoryProductItem(
        id: 'cat_basil',
        subcategory: 'Herbs',
        name: 'Sweet Basil Leaves',
        ratingAndTier: '4.8★ · ₹240/kg at 2 kg+',
        packSizes: ['100 g', '250 g'],
        pricePerKg: 260,
        quantity: 0,
        bgColor: Color(0xFFDCFCE7),
      ),
    ];
  }

  void selectPack(String id, int packIndex) {
    state = [
      for (final item in state)
        if (item.id == id)
          item.copyWith(selectedPackIndex: packIndex)
        else
          item,
    ];
  }

  void increment(String id) {
    state = [
      for (final item in state)
        if (item.id == id)
          item.copyWith(quantity: item.quantity + 1)
        else
          item,
    ];
  }

  void decrement(String id) {
    state = [
      for (final item in state)
        if (item.id == id && item.quantity > 0)
          item.copyWith(quantity: item.quantity - 1)
        else
          item,
    ];
  }
}

final categoryProductsProvider =
    NotifierProvider<CategoryProductsNotifier, List<CategoryProductItem>>(
  CategoryProductsNotifier.new,
);
