import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/asset_manager.dart';
import '../../core/utils/responsive.dart';
import '../../providers/home_provider.dart';
import '../product/product_detail_screen.dart';
import '../search/search_screen.dart';

class FruitsVegetablesScreen extends ConsumerStatefulWidget {
  const FruitsVegetablesScreen({super.key});

  @override
  ConsumerState<FruitsVegetablesScreen> createState() =>
      _FruitsVegetablesScreenState();
}

class _FruitsVegetablesScreenState
    extends ConsumerState<FruitsVegetablesScreen> {
  static const List<String> _subcategories = [
    'Veg',
    'Leafy',
    'Exotic',
    'Fruits',
    'Frozen',
    'Herbs',
  ];

  static const List<String> _filterChips = [
    'Sort ▾',
    'Bought before',
    'Brand',
    'Best rate',
  ];

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = context.isTablet;
    final isLandscape = context.isLandscape;
    final selectedSubcategory = ref.watch(selectedSubcategoryProvider);
    final activeFilterIndex = ref.watch(categoryFilterChipProvider);
    final allProducts = ref.watch(categoryProductsProvider);

    final visibleProducts = allProducts
        .where((p) => p.subcategory == selectedSubcategory)
        .toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 0.14, 0.28],
              colors: [
                Color(0xFFFEE8E9),
                Color(0xFFFEF2F2),
                Colors.white,
              ],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isTablet
                      ? (isLandscape ? 920 : 700)
                      : double.infinity,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Top Bar ("< Fruits & Vegetables" + "search" pill)
                    _buildTopBar(context),

                    // 2. Filter Chips Row ("Sort ▾", "Bought before", "Brand", "Best rate")
                    _buildFilterChipsRow(activeFilterIndex),

                    const SizedBox(height: 10),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: Color(0xFFF1F5F9),
                    ),

                    // 3. Split Body: Left Subcategory Sidebar + Right Product List
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Left Subcategory Sidebar
                          _buildLeftSidebar(selectedSubcategory),

                          // Vertical Divider
                          Container(
                            width: 1,
                            color: const Color(0xFFF1F5F9),
                          ),

                          // Right Product List
                          Expanded(
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(12, 8, 16, 16),
                              physics: const BouncingScrollPhysics(),
                              itemCount: visibleProducts.length,
                              separatorBuilder: (_, __) => const Divider(
                                height: 22,
                                thickness: 1,
                                color: Color(0xFFF1F5F9),
                              ),
                              itemBuilder: (context, index) {
                                final item = visibleProducts[index];
                                return _buildProductCard(context, item);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 4. Fixed Bottom Floating Cart Pill ("3 items · ₹412   View cart")
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: _buildFloatingCartPill(context, allProducts),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // 1. TOP BAR ("< Fruits & Vegetables" + "search" & "filter" buttons)
  // ==========================================================================
  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 6, 16, 10),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.chevron_left_rounded,
              color: Color(0xFF1E293B),
              size: 28,
            ),
            onPressed: () => Navigator.pop(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 36),
          ),
          const Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'Fruits & Vegetables',
                maxLines: 1,
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                  letterSpacing: -0.2,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _buildHeaderPillButton(
            label: 'search',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              );
            },
          ),
          const SizedBox(width: 8),
          _buildHeaderPillButton(
            label: 'filter',
            onTap: () => _showFilterBottomSheet(context),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderPillButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: 'Montserrat',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // FILTER & SORT MODAL BOTTOM SHEET
  // ==========================================================================
  void _showFilterBottomSheet(BuildContext context) {
    String selectedSort = 'Price per kg ↑';
    final selectedBrands = <String>{};
    String? selectedPackSize;
    bool onlyBoughtBefore = true;
    bool bestRateAvailable = false;

    const sortOptions = ['Price per kg ↑', 'Rating', 'Popular'];
    const brandOptions = ['Milky Mist', 'Amul', 'Govind', '+8'];
    const packOptions = ['< 1 kg', '1–5 kg', '5 kg+'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                MediaQuery.of(ctx).padding.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Drag Handle
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header: Filter + Clear
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filter',
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          setModalState(() {
                            selectedSort = 'Price per kg ↑';
                            selectedBrands.clear();
                            selectedPackSize = null;
                            onlyBoughtBefore = false;
                            bestRateAvailable = false;
                          });
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Text(
                            'Clear',
                            style: TextStyle(
                              fontFamily: 'Montserrat',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Section 1: Sort by
                  const Text(
                    'Sort by',
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: sortOptions.map((opt) {
                      final isSelected = selectedSort == opt;
                      return _buildModalChip(
                        label: opt,
                        isSelected: isSelected,
                        onTap: () {
                          setModalState(() => selectedSort = opt);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Section 2: Brand
                  const Text(
                    'Brand',
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: brandOptions.map((brand) {
                      final isSelected = selectedBrands.contains(brand);
                      return _buildModalChip(
                        label: brand,
                        isSelected: isSelected,
                        onTap: () {
                          setModalState(() {
                            if (isSelected) {
                              selectedBrands.remove(brand);
                            } else {
                              selectedBrands.add(brand);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Section 3: Pack size
                  const Text(
                    'Pack size',
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: packOptions.map((pack) {
                      final isSelected = selectedPackSize == pack;
                      return _buildModalChip(
                        label: pack,
                        isSelected: isSelected,
                        onTap: () {
                          setModalState(() {
                            selectedPackSize = isSelected ? null : pack;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),

                  // Toggle Card 1: Only items I've bought
                  _buildToggleCard(
                    title: "Only items I've bought",
                    value: onlyBoughtBefore,
                    onChanged: (val) {
                      setModalState(() => onlyBoughtBefore = val);
                    },
                  ),
                  const SizedBox(height: 10),

                  // Toggle Card 2: Best rate available
                  _buildToggleCard(
                    title: 'Best rate available',
                    value: bestRateAvailable,
                    onChanged: (val) {
                      setModalState(() => bestRateAvailable = val);
                    },
                  ),
                  const SizedBox(height: 22),

                  // Show 48 items CTA Button
                  InkWell(
                    onTap: () => Navigator.pop(ctx),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCB2F30),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'Show 48 items',
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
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

  Widget _buildModalChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFCB2F30) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFCB2F30)
                : const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Montserrat',
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  Widget _buildToggleCard({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1E293B),
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: const Color(0xFFCB2F30),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFE2E8F0),
            trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // 2. HORIZONTAL FILTER CHIPS
  // ==========================================================================
  Widget _buildFilterChipsRow(int activeIndex) {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filterChips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = activeIndex == index;
          return InkWell(
            onTap: () {
              ref.read(categoryFilterChipProvider.notifier).select(index);
            },
            borderRadius: BorderRadius.circular(18),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFCB2F30) : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFFCB2F30)
                      : const Color(0xFFE2E8F0),
                  width: 1,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                _filterChips[index],
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? Colors.white : const Color(0xFF475569),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ==========================================================================
  // 3A. LEFT SUBCATEGORY SIDEBAR
  // ==========================================================================
  Widget _buildLeftSidebar(String selectedSubcategory) {
    return SizedBox(
      width: 82,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        itemCount: _subcategories.length,
        itemBuilder: (context, index) {
          final label = _subcategories[index];
          final isSelected = label == selectedSubcategory;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () {
                ref.read(selectedSubcategoryProvider.notifier).select(label);
              },
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFFDF0EE)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? const Color(0xFFCB2F30)
                        : const Color(0xFF475569),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ==========================================================================
  // 3B. RIGHT PRODUCT CARD
  // ==========================================================================
  Widget _buildProductCard(BuildContext context, CategoryProductItem item) {
    final notifier = ref.read(categoryProductsProvider.notifier);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(
              item: SearchProductItem(
                id: item.id,
                name: '${item.name}, ${item.packSizes[item.selectedPackIndex]}',
                subtitle: item.ratingAndTier,
                price: item.pricePerKg,
                quantity: item.quantity,
                bgColor: item.bgColor,
              ),
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pastel Produce Icon Box
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: item.bgColor,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.eco_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 12),

            // Product Details Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.ratingAndTier,
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Pack Size Selector Pills
                  Row(
                    children: List.generate(item.packSizes.length, (pIndex) {
                      final isPackSelected = item.selectedPackIndex == pIndex;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          onTap: () => notifier.selectPack(item.id, pIndex),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isPackSelected
                                  ? const Color(0xFFCB2F30)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isPackSelected
                                    ? const Color(0xFFCB2F30)
                                    : const Color(0xFFE2E8F0),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              item.packSizes[pIndex],
                              style: TextStyle(
                                fontFamily: 'Montserrat',
                                fontSize: 11,
                                fontWeight: isPackSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isPackSelected
                                    ? Colors.white
                                    : const Color(0xFF475569),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),

                  // Bottom Price & Stepper/ADD Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        '₹${item.pricePerKg}/kg',
                        style: const TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      if (item.quantity > 0)
                        Container(
                          height: 32,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFCB2F30),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InkWell(
                                onTap: () => notifier.decrement(item.id),
                                borderRadius: BorderRadius.circular(12),
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 4,
                                  ),
                                  child: Icon(
                                    Icons.remove_rounded,
                                    color: Colors.white,
                                    size: 15,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                child: Text(
                                  '${item.quantity}',
                                  style: const TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () => notifier.increment(item.id),
                                borderRadius: BorderRadius.circular(12),
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 4,
                                  ),
                                  child: Icon(
                                    Icons.add_rounded,
                                    color: Colors.white,
                                    size: 15,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        InkWell(
                          onTap: () => notifier.increment(item.id),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFCB2F30),
                                width: 1.3,
                              ),
                            ),
                            child: const Text(
                              'ADD',
                              style: TextStyle(
                                fontFamily: 'Montserrat',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFCB2F30),
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // 4. STICKY FLOATING CART PILL ("3 items · ₹412  View cart")
  // ==========================================================================
  Widget _buildFloatingCartPill(
    BuildContext context,
    List<CategoryProductItem> allProducts,
  ) {
    final totalQty = allProducts.fold<int>(0, (sum, p) => sum + p.quantity);
    final count = totalQty > 0 ? totalQty : 3;
    final total = count == 3 ? 412 : (count * 138);

    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Opening Cart: $count items (₹$total)'),
            duration: const Duration(seconds: 1),
          ),
        );
      },
      borderRadius: BorderRadius.circular(25),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: const Color(0xFFCB2F30),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFCB2F30).withOpacity(0.22),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Image.asset(
                    AppAssets.cartBag,
                    width: 14,
                    height: 15,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.shopping_bag_outlined,
                      color: Colors.white,
                      size: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$count items · ₹$total',
                  style: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const Text(
              'View cart',
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

