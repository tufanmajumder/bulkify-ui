import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/vegetable_product.dart';
import '../providers/vegetables_provider.dart';
import 'cart_screen.dart';
import 'my_account_screen.dart';
import 'my_order_screen.dart';

class VegetablesScreen extends ConsumerWidget {
  const VegetablesScreen({super.key});

  String _formatPrice(double price) {
    if (price == price.truncateToDouble()) {
      return '\$${price.toStringAsFixed(0)}';
    }
    return '\$${price.toStringAsFixed(1)}';
  }

  void _openCartPage(BuildContext context, {bool showBottomNav = false}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CartScreen(showBottomNav: showBottomNav),
      ),
    );
  }

  void _showFilterSheet(
    BuildContext context,
    WidgetRef ref,
    VegetablesState state,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        int tempDiscount = state.minDiscountFilter;
        bool tempInCart = state.onlyInCartFilter;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filter Vegetables',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setModalState(() {
                            tempDiscount = 0;
                            tempInCart = false;
                          });
                        },
                        child: const Text(
                          'Reset',
                          style: TextStyle(color: Color(0xFF2AB3B1)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Minimum Discount',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [0, 5, 10, 15].map((d) {
                      final selected = tempDiscount == d;
                      return ChoiceChip(
                        label: Text(d == 0 ? 'All' : '$d%+'),
                        selected: selected,
                        selectedColor: const Color(0xFF2AB3B1),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                          fontWeight: FontWeight.w500,
                        ),
                        onSelected: (_) {
                          setModalState(() => tempDiscount = d);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Only items added to cart',
                      style: TextStyle(fontSize: 14),
                    ),
                    activeThumbColor: const Color(0xFF2AB3B1),
                    value: tempInCart,
                    onChanged: (v) => setModalState(() => tempInCart = v),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2AB3B1),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        ref
                            .read(vegetablesProvider.notifier)
                            .setFilter(
                              minDiscount: tempDiscount,
                              onlyInCart: tempInCart,
                            );
                        Navigator.pop(ctx);
                      },
                      child: const Text('Apply Filter'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showSortSheet(
    BuildContext context,
    WidgetRef ref,
    SortOption currentSort,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final options = <SortOption, String>{
          SortOption.defaultOrder: 'Default',
          SortOption.priceLowToHigh: 'Price: Low to High',
          SortOption.priceHighToLow: 'Price: High to Low',
          SortOption.discountHighToLow: 'Discount: High to Low',
          SortOption.nameAZ: 'Name: A to Z',
        };
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sort By',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              ...options.entries.map((entry) {
                final isSelected = currentSort == entry.key;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    entry.value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isSelected ? const Color(0xFF2AB3B1) : null,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check, color: Color(0xFF2AB3B1))
                      : null,
                  onTap: () {
                    ref
                        .read(vegetablesProvider.notifier)
                        .setSortOption(entry.key);
                    Navigator.pop(ctx);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const Color surfaceColor = Colors.white;
    const Color outerBg = Color(0xFFF1F5F9);
    const Color appBarBg = Color(0xFFF7F9FC);
    const Color dividerColor = Color(0xFFEDF1F7);
    const Color titleColor = Color(0xFF222B45);
    const Color subTextColor = Color(0xFF475569);

    final state = ref.watch(vegetablesProvider);
    final products = state.displayedProducts;
    final totalCartQty = state.totalCartQty;

    final Widget phoneContent = Scaffold(
      backgroundColor: surfaceColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(58),
        child: Container(
          decoration: const BoxDecoration(
            color: appBarBg,
            border: Border(bottom: BorderSide(color: dividerColor, width: 1)),
          ),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: 58,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: Color(0xFF2AB3B1),
                      size: 22,
                    ),
                    onPressed: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                  const SizedBox(width: 4),
                  const Expanded(
                    child: Text(
                      'Vegetables',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: titleColor,
                      ),
                    ),
                  ),
                  // Cart Icon with Live Qty Badge (hides bottom nav on CartScreen)
                  InkWell(
                    onTap: () => _openCartPage(context, showBottomNav: false),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Icon(
                            Icons.shopping_cart_outlined,
                            color: titleColor,
                            size: 24,
                          ),
                          if (totalCartQty > 0)
                            Positioned(
                              right: -6,
                              top: -6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1.5,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 18,
                                  minHeight: 18,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2AB3B1),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: appBarBg,
                                    width: 1.5,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '$totalCartQty',
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    height: 1.0,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.menu_rounded,
                      color: titleColor,
                      size: 24,
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Vegetables Menu'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            ),
          ),
        ),
      ),
      body: products.isEmpty
          ? const Center(
              child: Text(
                'No vegetables match your filter',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  color: subTextColor,
                ),
              ),
            )
          : GridView.builder(
              padding: EdgeInsets.zero,
              itemCount: products.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.80,
                crossAxisSpacing: 0,
                mainAxisSpacing: 0,
              ),
              itemBuilder: (context, index) {
                final product = products[index];
                final isLeftColumn = index % 2 == 0;
                return _buildProductTile(
                  ref: ref,
                  product: product,
                  isLeftColumn: isLeftColumn,
                  surfaceColor: surfaceColor,
                  dividerColor: dividerColor,
                  titleColor: titleColor,
                );
              },
            ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Disabled Filter & Sort Bar on top of Bottom Navigation
          Container(
            height: 48,
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              border: Border(top: BorderSide(color: dividerColor, width: 1)),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.filter_alt_rounded,
                        size: 18,
                        color: Color(0xFFCBD5E1),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Filter',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(width: 1, height: 26, color: dividerColor),
                const Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.bar_chart_rounded,
                        size: 18,
                        color: Color(0xFFCBD5E1),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Sort',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Edge-to-edge Black Bottom Navigation Bar (no bottom/left/right padding)
          Container(
            width: double.infinity,
            color: Colors.black,
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 62,
                child: Row(
                  children: [
                    _buildBottomNavItem(
                      icon: Icons.shopping_bag_rounded,
                      label: 'Shop',
                      isSelected: true,
                      onTap: () {},
                    ),
                    _buildBottomNavItem(
                      icon: Icons.shopping_cart_outlined,
                      label: 'Cart',
                      isSelected: false,
                      badgeCount: totalCartQty,
                      onTap: () => _openCartPage(context, showBottomNav: true),
                    ),
                    _buildBottomNavItem(
                      icon: Icons.shopping_basket_rounded,
                      label: 'My Order',
                      isSelected: false,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MyOrderScreen(),
                          ),
                        );
                      },
                    ),
                    _buildBottomNavItem(
                      icon: Icons.person_rounded,
                      label: 'Account',
                      isSelected: false,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MyAccountScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 520) {
          return Container(
            color: outerBg,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.10),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: phoneContent,
              ),
            ),
          );
        }
        return phoneContent;
      },
    );
  }

  Widget _buildBottomNavItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    int badgeCount = 0,
    required VoidCallback onTap,
  }) {
    const Color activeColor = Color(0xFF00B4B8);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: isSelected ? activeColor : Colors.white,
                ),
                if (badgeCount > 0)
                  Positioned(
                    right: -8,
                    top: -5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4.5,
                        vertical: 1,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      decoration: BoxDecoration(
                        color: activeColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$badgeCount',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? activeColor : const Color(0xFFCBD5E1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductTile({
    required WidgetRef ref,
    required VegetableProduct product,
    required bool isLeftColumn,
    required Color surfaceColor,
    required Color dividerColor,
    required Color titleColor,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: surfaceColor,
        border: Border(
          right: isLeftColumn
              ? BorderSide(color: dividerColor, width: 1)
              : BorderSide.none,
          bottom: BorderSide(color: dividerColor, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top-left discount badge pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: product.badgeBgColor,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '${product.discountPercent}%',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: product.badgeTextColor,
              ),
            ),
          ),

          // Product image centered
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    product.imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Text(
                        product.emojiFallback,
                        style: const TextStyle(fontSize: 54),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Text(
                        product.emojiFallback,
                        style: const TextStyle(fontSize: 48),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 6),

          // Product name
          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: titleColor,
            ),
          ),

          const SizedBox(height: 6),

          // Bottom row: Price + Add / Quantity Stepper
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '${_formatPrice(product.price)}/${product.unit}',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2AB3B1),
                ),
              ),
              _buildQuantityControl(ref, product),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityControl(WidgetRef ref, VegetableProduct product) {
    const Color btnBg = Colors.white;
    const Color pillBg = Color(0xFFF8FAFC);

    if (product.quantity == 0) {
      return InkWell(
        onTap: () =>
            ref.read(vegetablesProvider.notifier).incrementQuantity(product.id),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: btnBg,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
            border: Border.all(color: const Color(0xFFF1F5F9)),
          ),
          child: const Icon(
            Icons.add_rounded,
            size: 18,
            color: Color(0xFFF39C53),
          ),
        ),
      );
    }

    return Container(
      height: 32,
      decoration: BoxDecoration(
        color: pillBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDF1F7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () => ref
                .read(vegetablesProvider.notifier)
                .incrementQuantity(product.id),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: btnBg,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.07),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 16,
                color: Color(0xFFF39C53),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '${product.quantity}',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF475569),
              ),
            ),
          ),
          InkWell(
            onTap: () => ref
                .read(vegetablesProvider.notifier)
                .decrementQuantity(product.id),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: btnBg,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.07),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: const Icon(
                Icons.remove_rounded,
                size: 16,
                color: Color(0xFFF39C53),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
