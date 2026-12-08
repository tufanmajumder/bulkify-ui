import 'package:admin_app/controllers/item_details_controller.dart';
import 'package:admin_app/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'widgets/sidebar.dart';

class ItemDetailsScreen extends StatelessWidget {
  const ItemDetailsScreen({super.key});

  String _formatTitleCase(String input) {
    final clean = input.trim();
    if (clean.isEmpty || clean == 'null' || clean == '-') return clean;
    return clean
        .split(RegExp(r'\s+'))
        .map(
          (w) => w.isEmpty
              ? ''
              : (w.length == 1
                    ? w.toUpperCase()
                    : w[0].toUpperCase() + w.substring(1).toLowerCase()),
        )
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final ItemDetailsController controller = Get.put(ItemDetailsController());

    final isMobileOrTablet =
        Responsive.isMobile(context) || Responsive.isTablet(context);
    final dynamicPadding = Responsive.dynamicPadding(context);
    final spacingHeight = Responsive.h(context, 2.5).clamp(16.0, 24.0);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      drawer: isMobileOrTablet
          ? const Drawer(
              backgroundColor: Colors.white,
              child: Sidebar(isDrawer: true, activeRoute: '/items'),
            )
          : null,
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(left: isMobileOrTablet ? 0.0 : 72.0),
            child: Column(
              children: [
                // Top Header Bar (matching Order Details header)
                Obx(
                  () => _buildItemHeaderBar(
                    context,
                    controller,
                    isMobileOrTablet,
                  ),
                ),

                SizedBox(height: spacingHeight * 0.8),

                // Main Content Area
                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value &&
                        controller.itemName.value.isEmpty) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFFCF4340),
                        ),
                      );
                    }

                    return Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: dynamicPadding,
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final bool isDesktopView =
                              constraints.maxWidth >= 1024;
                          if (!isDesktopView) {
                            return SingleChildScrollView(
                              padding: EdgeInsets.only(bottom: dynamicPadding),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLeftSection(
                                    context,
                                    controller,
                                    spacingHeight,
                                  ),
                                  SizedBox(height: spacingHeight),
                                  _buildRightSection(
                                    context,
                                    controller,
                                    spacingHeight,
                                  ),
                                ],
                              ),
                            );
                          }

                          return ScrollConfiguration(
                            behavior: ScrollConfiguration.of(
                              context,
                            ).copyWith(scrollbars: false),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Left Column (Item Details, Pricing, Total Stock)
                                SizedBox(
                                  width: 360,
                                  height: double.infinity,
                                  child: ScrollbarTheme(
                                    data: ScrollbarThemeData(
                                      thickness: WidgetStateProperty.all(3),
                                    ),
                                    child: Scrollbar(
                                      controller:
                                          controller.leftScrollController,
                                      thumbVisibility: true,
                                      thickness: 2,
                                      radius: const Radius.circular(4),
                                      child: SingleChildScrollView(
                                        controller:
                                            controller.leftScrollController,
                                        padding: EdgeInsets.only(
                                          right: 6,
                                          bottom: dynamicPadding,
                                        ),
                                        child: _buildLeftSection(
                                          context,
                                          controller,
                                          spacingHeight,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: spacingHeight),
                                // Right Column (Stock Locations / Warehouses Tabbed Table)
                                Expanded(
                                  child: SizedBox(
                                    height: double.infinity,
                                    child: ScrollbarTheme(
                                      data: ScrollbarThemeData(
                                        thickness: WidgetStateProperty.all(3),
                                      ),
                                      child: Scrollbar(
                                        controller:
                                            controller.rightScrollController,
                                        thumbVisibility: true,
                                        thickness: 3,
                                        radius: const Radius.circular(4),
                                        child: SingleChildScrollView(
                                          controller:
                                              controller.rightScrollController,
                                          padding: EdgeInsets.only(
                                            right: 6,
                                            bottom: dynamicPadding,
                                          ),
                                          child: _buildRightSection(
                                            context,
                                            controller,
                                            spacingHeight,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),

          // Permanent Desktop Sidebar Overlay
          if (!isMobileOrTablet)
            const Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Sidebar(activeRoute: '/items'),
            ),
        ],
      ),
    );
  }

  Widget _buildItemHeaderBar(
    BuildContext context,
    ItemDetailsController controller,
    bool isMobileOrTablet,
  ) {
    final horizontalPadding = Responsive.dynamicPadding(context);
    final statusText = _formatTitleCase(controller.status.value);
    final isActive = statusText.toLowerCase() == 'active';

    final List<String> metaParts = [
      if (controller.brand.value != '-' && controller.brand.value.isNotEmpty)
        controller.brand.value,
      if (controller.itemType.value != '-' &&
          controller.itemType.value.isNotEmpty)
        _formatTitleCase(controller.itemType.value),
      if (controller.unit.value != '-' && controller.unit.value.isNotEmpty)
        'Unit: ${controller.unit.value}',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      margin: EdgeInsets.only(
        left: Responsive.w(context, 2),
        top: Responsive.w(context, 2),
        right: Responsive.w(context, 2),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(
          Radius.circular(horizontalPadding * 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.2),
            blurRadius: 5,
            offset: const Offset(0, 0.5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Row(
              children: [
                if (isMobileOrTablet) ...[
                  Builder(
                    builder: (ctx) => IconButton(
                      icon: const Icon(
                        Icons.menu_rounded,
                        color: Color(0xFF475569),
                      ),
                      onPressed: () => Scaffold.of(ctx).openDrawer(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                InkWell(
                  onTap: () => Get.back(),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Icon(
                      Icons.chevron_left_rounded,
                      size: 20,
                      color: Color(0xFF475569),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            controller.itemName.value.isNotEmpty
                                ? controller.itemName.value
                                : 'Item Details',
                            style: TextStyle(
                              fontFamily: 'Public Sans',
                              fontSize: Responsive.sp(context, 16),
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                          if (controller.sku.value != '-' &&
                              controller.sku.value.isNotEmpty)
                            InkWell(
                              onTap: () {
                                Clipboard.setData(
                                  ClipboardData(text: controller.sku.value),
                                );
                                Get.snackbar(
                                  'Copied',
                                  'SKU ${controller.sku.value} copied to clipboard',
                                  snackPosition: SnackPosition.BOTTOM,
                                  backgroundColor: const Color(0xFF1E293B),
                                  colorText: Colors.white,
                                  margin: const EdgeInsets.all(16),
                                  duration: const Duration(seconds: 2),
                                );
                              },
                              borderRadius: BorderRadius.circular(4),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'SKU: ${controller.sku.value}',
                                      style: const TextStyle(
                                        fontFamily: 'Public Sans',
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF475569),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.copy_rounded,
                                      size: 12,
                                      color: Color(0xFF64748B),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? const Color(0xFFECFDF5)
                                  : const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              statusText,
                              style: TextStyle(
                                fontFamily: 'Public Sans',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: isActive
                                    ? const Color(0xFF059669)
                                    : const Color(0xFFDC2626),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (metaParts.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          metaParts.join(' · '),
                          style: const TextStyle(
                            fontFamily: 'Public Sans',
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Right side: Sales Rate / MRP summary
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'SALES RATE',
                style: TextStyle(
                  fontFamily: 'Public Sans',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '₹${controller.salesRate.value}',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: Responsive.sp(context, 16),
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardContainer({required Widget child}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFE5E5E6),
            blurRadius: 6.0,
            spreadRadius: 1.5,
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildLeftSection(
    BuildContext context,
    ItemDetailsController controller,
    double spacingHeight,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Item Details Card
        _buildCardContainer(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Item Details',
                  style: TextStyle(
                    fontFamily: 'Public Sans',
                    fontSize: Responsive.sp(context, 15),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 14),
                _buildDetailRow('SKU', controller.sku.value),
                _buildDetailRow('Item Code', controller.itemCode.value),
                _buildDetailRow('Brand', controller.brand.value),
                _buildDetailRow(
                  'Item Type',
                  _formatTitleCase(controller.itemType.value),
                ),
                _buildDetailRow('Category', controller.category.value),
                _buildDetailRow('Unit', controller.unit.value),
                _buildDetailRow('HSN / SAC', controller.hsnOrSac.value),
                _buildDetailRow('Currency', controller.currency.value),
                _buildDetailRow(
                  'Has Expiry',
                  controller.hasExpiry.value ? 'Yes' : 'No',
                ),
                _buildDetailRow(
                  'Is Service',
                  controller.isService.value ? 'Yes' : 'No',
                ),
                _buildDetailRow(
                  'Status',
                  _formatTitleCase(controller.status.value),
                  valueColor:
                      controller.status.value.toLowerCase() == 'active'
                          ? const Color(0xFF10B981)
                          : const Color(0xFFDC2626),
                  isLast: true,
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: spacingHeight),

        // 2. Pricing Summary Card
        _buildCardContainer(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pricing Summary',
                  style: TextStyle(
                    fontFamily: 'Public Sans',
                    fontSize: Responsive.sp(context, 15),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 14),
                _buildDetailRow('MRP', '₹ ${controller.mrp.value}'),
                _buildDetailRow('MSP', '₹ ${controller.msp.value}'),
                _buildDetailRow(
                  'Sales Rate',
                  '₹ ${controller.salesRate.value}',
                  valueBold: true,
                  isLast: true,
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: spacingHeight),

        // 3. Total Stock Card
        _buildCardContainer(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Stock',
                  style: TextStyle(
                    fontFamily: 'Public Sans',
                    fontSize: Responsive.sp(context, 15),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 14),
                _buildDetailRow(
                  'Stock on Hand',
                  controller.totalStockOnHand.value,
                ),
                _buildDetailRow(
                  'Committed Stock',
                  controller.totalCommittedStock.value,
                ),
                _buildDetailRow(
                  'Available for Sale',
                  controller.totalAvailableForSale.value,
                  valueBold: true,
                  valueColor: const Color(0xFF059669),
                  isLast: true,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    Color? valueColor,
    bool valueBold = false,
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Public Sans',
              fontSize: 13,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: 'Public Sans',
                fontSize: 13,
                color: valueColor ?? const Color(0xFF1E293B),
                fontWeight: valueBold ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRightSection(
    BuildContext context,
    ItemDetailsController controller,
    double spacingHeight,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Stock Locations Card (matching 2nd screenshot with Accounting / Physical Stock tabs)
        _buildStockLocationsCard(context, controller),

        if (controller.description.value.isNotEmpty ||
            controller.ean.value != '-' ||
            controller.upc.value != '-' ||
            controller.isbn.value != '-') ...[
          SizedBox(height: spacingHeight),
          _buildCardContainer(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Additional Information',
                    style: TextStyle(
                      fontFamily: 'Public Sans',
                      fontSize: Responsive.sp(context, 15),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (controller.description.value.isNotEmpty)
                    _buildDetailRow(
                      'Description',
                      controller.description.value,
                    ),
                  if (controller.ean.value != '-')
                    _buildDetailRow('EAN', controller.ean.value),
                  if (controller.upc.value != '-')
                    _buildDetailRow('UPC', controller.upc.value),
                  if (controller.isbn.value != '-')
                    _buildDetailRow(
                      'ISBN',
                      controller.isbn.value,
                      isLast: true,
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStockLocationsCard(
    BuildContext context,
    ItemDetailsController controller,
  ) {
    const borderColor = Color(0xFFE2E8F0);

    return _buildCardContainer(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Obx(() {
          final warehouses = controller.warehouses;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Card Header: Stock Locations
              Text(
                'Stock Locations',
                style: TextStyle(
                  fontFamily: 'Public Sans',
                  fontSize: Responsive.sp(context, 15),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
              ),

              const SizedBox(height: 18),

              // Loading indicator while fetching details
              if (controller.isLoading.value && warehouses.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 36),
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFFCF4340)),
                  ),
                )
              else if (warehouses.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 36),
                  decoration: BoxDecoration(
                    border: Border.all(color: borderColor),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Center(
                    child: Text(
                      'No warehouse stock locations found',
                      style: TextStyle(
                        fontFamily: 'Public Sans',
                        fontSize: 13.5,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    const double minTableWidth = 620.0;
                    final double tableWidth =
                        constraints.maxWidth < minTableWidth
                        ? minTableWidth
                        : constraints.maxWidth;

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: tableWidth,
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: borderColor),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Column(
                            children: [
                              // Single Table Header Row
                              IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    // Left Column: WAREHOUSE NAME
                                    Expanded(
                                      flex: 34,
                                      child: Container(
                                        alignment: Alignment.centerLeft,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 12,
                                        ),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFFAFAFA),
                                          border: Border(
                                            right: BorderSide(
                                              color: borderColor,
                                            ),
                                            bottom: BorderSide(
                                              color: borderColor,
                                            ),
                                          ),
                                        ),
                                        child: const Text(
                                          'WAREHOUSE NAME',
                                          style: TextStyle(
                                            fontFamily: 'Public Sans',
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF64748B),
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Right Columns: STOCK ON HAND | COMMITTED STOCK | AVAILABLE FOR SALE
                                    Expanded(
                                      flex: 66,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 12,
                                        ),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFFAFAFA),
                                          border: Border(
                                            bottom: BorderSide(
                                              color: borderColor,
                                            ),
                                          ),
                                        ),
                                        child: const Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                'STOCK ON HAND',
                                                textAlign: TextAlign.right,
                                                style: TextStyle(
                                                  fontFamily: 'Public Sans',
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFF64748B),
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                'COMMITTED STOCK',
                                                textAlign: TextAlign.right,
                                                style: TextStyle(
                                                  fontFamily: 'Public Sans',
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFF64748B),
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                'AVAILABLE FOR SALE',
                                                textAlign: TextAlign.right,
                                                style: TextStyle(
                                                  fontFamily: 'Public Sans',
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFF64748B),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Warehouse Rows
                              ...List.generate(warehouses.length, (index) {
                                final w = warehouses[index];
                                final isLast = index == warehouses.length - 1;

                                return IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(
                                        flex: 34,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 14,
                                          ),
                                          decoration: BoxDecoration(
                                            border: Border(
                                              right: const BorderSide(
                                                color: borderColor,
                                              ),
                                              bottom: isLast
                                                  ? BorderSide.none
                                                  : const BorderSide(
                                                      color: borderColor,
                                                    ),
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  w.warehouseName,
                                                  style: const TextStyle(
                                                    fontFamily: 'Public Sans',
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w500,
                                                    color: Color(0xFF1E293B),
                                                  ),
                                                ),
                                              ),
                                              if (w.isPrimary) ...[
                                                const SizedBox(width: 6),
                                                const Icon(
                                                  Icons.star_rounded,
                                                  size: 16,
                                                  color: Color(0xFFF59E0B),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 66,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 14,
                                          ),
                                          decoration: BoxDecoration(
                                            border: Border(
                                              bottom: isLast
                                                  ? BorderSide.none
                                                  : const BorderSide(
                                                      color: borderColor,
                                                    ),
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  w.physicalStockOnHand,
                                                  textAlign: TextAlign.right,
                                                  style: const TextStyle(
                                                    fontFamily: 'Inter',
                                                    fontSize: 13,
                                                    color: Color(0xFF334155),
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: Text(
                                                  w.physicalCommittedStock,
                                                  textAlign: TextAlign.right,
                                                  style: const TextStyle(
                                                    fontFamily: 'Inter',
                                                    fontSize: 13,
                                                    color: Color(0xFF334155),
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: Text(
                                                  w.physicalAvailableForSale,
                                                  textAlign: TextAlign.right,
                                                  style: const TextStyle(
                                                    fontFamily: 'Inter',
                                                    fontSize: 13,
                                                    color: Color(0xFF334155),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          );
        }),
      ),
    );
  }
}
