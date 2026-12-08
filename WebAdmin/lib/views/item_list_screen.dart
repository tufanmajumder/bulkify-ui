import 'package:admin_app/controllers/item_controller.dart';
import 'package:admin_app/utils/color_manager.dart';
import 'package:admin_app/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'widgets/header.dart';
import 'widgets/sidebar.dart';

class ItemListScreen extends StatelessWidget {
  const ItemListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ItemController controller = Get.put(ItemController());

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
          // Main Content Layout
          Padding(
            padding: EdgeInsets.only(left: isMobileOrTablet ? 0.0 : 72.0),
            child: Column(
              children: [
                // Top Navigation Header Bar
                const Header(),

                // Scrollable Body Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(dynamicPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Main Item Table Card (Filter + Table + Pagination)
                        _buildItemTableCard(context, controller),
                        SizedBox(height: spacingHeight * 1.2),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Left Sidebar Overlay (Desktop View)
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

  Widget _buildItemTableCard(
    BuildContext context,
    ItemController controller,
  ) {
    final fontSize = Responsive.sp(context, 13);
    final borderColor = const Color(0xFFE2E8F0);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter Row: Rows per Page + Search Item Input + Refresh
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 16.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Rows Per Page Dropdown Button
                Row(
                  children: [
                    Obx(
                      () => PopupMenuButton<int>(
                        onSelected: (rows) => controller.setRowsPerPage(rows),
                        itemBuilder: (context) => [2, 5, 10, 20, 50].map((r) {
                          return PopupMenuItem<int>(
                            value: r,
                            child: Text('$r'),
                          );
                        }).toList(),
                        child: Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: borderColor),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.white,
                          ),
                          child: Row(
                            children: [
                              Text(
                                '${controller.rowsPerPage.value}',
                                style: TextStyle(
                                  fontSize: fontSize,
                                  color: const Color(0xFF475569),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: Color(0xFF94A3B8),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                ),

                // Search Item Input Field + Refresh Button
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 38,
                      width: 220,
                      child: TextField(
                        controller: controller.searchController,
                        onChanged: (val) => controller.setSearchQuery(val),
                        onSubmitted: (_) => controller.searchItems(),
                        style: TextStyle(
                          fontSize: fontSize,
                          color: const Color(0xFF1E293B),
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'Search Item',
                          hintStyle: TextStyle(
                            fontSize: fontSize,
                            color: const Color(0xFF94A3B8),
                          ),
                          contentPadding: const EdgeInsets.only(
                            left: 12,
                            top: 10,
                            bottom: 10,
                            right: 4,
                          ),
                          suffixIcon: Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                InkWell(
                                  onTap: () => controller.searchItems(),
                                  borderRadius: BorderRadius.circular(12),
                                  child: const Icon(
                                    Icons.search,
                                    size: 18,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: () => controller.clearSearchQuery(),
                                  borderRadius: BorderRadius.circular(12),
                                  child: const Icon(
                                    Icons.close,
                                    size: 18,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          suffixIconConstraints: const BoxConstraints(
                            minWidth: 50,
                            minHeight: 38,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: borderColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: borderColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFFCF4340),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Refresh Button
                    InkWell(
                      onTap: () => controller.refreshItems(),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        height: 38,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Obx(
                              () => controller.isRefreshing.value
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFFCF4340),
                                      ),
                                    )
                                  : const Icon(
                                      Icons.refresh_rounded,
                                      size: 18,
                                      color: Color(0xFF64748B),
                                    ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Refresh',
                              style: TextStyle(
                                fontSize: fontSize,
                                color: const Color(0xFF475569),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Scrollable Table Data Area
          LayoutBuilder(
            builder: (context, constraints) {
              const double minTableWidth = 1000.0;
              final double tableWidth = constraints.maxWidth < minTableWidth
                  ? minTableWidth
                  : constraints.maxWidth;

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: tableWidth,
                  child: Column(
                    children: [
                      // Table Header Row
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAFAFA),
                          border: Border(
                            top: BorderSide(color: borderColor),
                            bottom: BorderSide(color: borderColor),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 12,
                              child: _buildHeaderCell(context, 'SKU', true),
                            ),
                            Expanded(
                              flex: 24,
                              child: _buildHeaderCell(
                                context,
                                'ITEM NAME',
                                true,
                              ),
                            ),
                            Expanded(
                              flex: 14,
                              child: _buildHeaderCell(
                                context,
                                'CATEGORY',
                                true,
                              ),
                            ),
                            Expanded(
                              flex: 8,
                              child: _buildHeaderCell(context, 'UNIT', true),
                            ),
                            Expanded(
                              flex: 12,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 24),
                                child: _buildHeaderCell(
                                  context,
                                  'PRICE',
                                  true,
                                  alignment: Alignment.centerRight,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 8,
                              child: _buildHeaderCell(context, 'STOCK', true),
                            ),
                            Expanded(
                              flex: 8,
                              child: _buildHeaderCell(context, 'QTY', true),
                            ),
                            Expanded(
                              flex: 9,
                              child: _buildHeaderCell(context, 'STATUS', true),
                            ),
                            Expanded(
                              flex: 5,
                              child: _buildHeaderCell(
                                context,
                                'ACTION',
                                false,
                                alignment: Alignment.centerRight,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Table Data Rows (Obx)
                      Obx(() {
                        if (controller.isLoading.value) {
                          return const Padding(
                            padding: EdgeInsets.all(40.0),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFCF4340),
                              ),
                            ),
                          );
                        }

                        final paginated = controller.paginatedItems;

                        if (paginated.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.all(40.0),
                            child: Center(
                              child: Text(
                                controller.errorMessage.value.isNotEmpty
                                    ? controller.errorMessage.value
                                    : 'No items found',
                                style: const TextStyle(
                                  fontFamily: 'Public Sans',
                                  fontSize: 14,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            ),
                          );
                        }

                        return Column(
                          children: paginated.map((item) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(color: Color(0xFFF1F5F9)),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // SKU (12%)
                                  Expanded(
                                    flex: 12,
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 12),
                                      child: Text(
                                        item.sku,
                                        textAlign: TextAlign.start,
                                        style: TextStyle(
                                          fontFamily: 'Public Sans',
                                          fontSize: Responsive.sp(context, 13),
                                          fontWeight: FontWeight.w600,
                                          color: ColorManager.cherryApple,
                                          letterSpacing: 0,
                                        ),
                                      ),
                                    ),
                                  ),

                                  // ITEM NAME (24%)
                                  Expanded(
                                    flex: 24,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          item.name,
                                          textAlign: TextAlign.start,
                                          style: TextStyle(
                                            fontFamily: 'Public Sans',
                                            fontSize: Responsive.sp(
                                              context,
                                              13,
                                            ),
                                            fontWeight: FontWeight.w500,
                                            color: const Color(0xE62F2B3D),
                                            letterSpacing: 0,
                                          ),
                                        ),
                                        if (item.description.isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            item.description,
                                            textAlign: TextAlign.start,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontFamily: 'Public Sans',
                                              fontSize: Responsive.sp(
                                                context,
                                                11.5,
                                              ),
                                              fontWeight: FontWeight.w400,
                                              color: const Color(0xB32F2B3D),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),

                                  // CATEGORY (14%)
                                  Expanded(
                                    flex: 14,
                                    child: Text(
                                      item.category,
                                      textAlign: TextAlign.start,
                                      style: TextStyle(
                                        fontFamily: 'Public Sans',
                                        fontSize: Responsive.sp(context, 13),
                                        fontWeight: FontWeight.w400,
                                        color: const Color(0xB32F2B3D),
                                      ),
                                    ),
                                  ),

                                  // UNIT (8%)
                                  Expanded(
                                    flex: 8,
                                    child: Text(
                                      item.unit,
                                      textAlign: TextAlign.start,
                                      style: TextStyle(
                                        fontFamily: 'Public Sans',
                                        fontSize: Responsive.sp(context, 13),
                                        fontWeight: FontWeight.w400,
                                        color: const Color(0xB32F2B3D),
                                      ),
                                    ),
                                  ),

                                  // PRICE (12%)
                                  Expanded(
                                    flex: 12,
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 24),
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: Text.rich(
                                          TextSpan(
                                            children: [
                                              TextSpan(
                                                text: "₹ ",
                                                style: TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: Responsive.sp(
                                                    context,
                                                    13,
                                                  ),
                                                  fontWeight: FontWeight.w400,
                                                  color: const Color(
                                                    0xB32F2B3D,
                                                  ),
                                                ),
                                              ),
                                              TextSpan(
                                                text: item.price,
                                                style: TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: Responsive.sp(
                                                    context,
                                                    13,
                                                  ),
                                                  fontWeight: FontWeight.w400,
                                                  color: const Color(
                                                    0xB32F2B3D,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // STOCK (8%)
                                  Expanded(
                                    flex: 8,
                                    child: Text(
                                      item.stock,
                                      textAlign: TextAlign.start,
                                      style: TextStyle(
                                        fontFamily: 'Public Sans',
                                        fontSize: Responsive.sp(context, 13),
                                        fontWeight: FontWeight.w400,
                                        color: const Color(0xB32F2B3D),
                                      ),
                                    ),
                                  ),

                                  // QTY (8%) - availableforsale from totalstock
                                  Expanded(
                                    flex: 8,
                                    child: Text(
                                      item.qty,
                                      textAlign: TextAlign.start,
                                      style: TextStyle(
                                        fontFamily: 'Public Sans',
                                        fontSize: Responsive.sp(context, 13),
                                        fontWeight: FontWeight.w400,
                                        color: const Color(0xB32F2B3D),
                                      ),
                                    ),
                                  ),

                                  // STATUS (9%)
                                  Expanded(
                                    flex: 9,
                                    child: _buildStatusCell(
                                      context,
                                      item.status,
                                    ),
                                  ),

                                  // ACTION (5%)
                                  Expanded(
                                    flex: 5,
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: PopupMenuButton<String>(
                                        icon: const Icon(
                                          Icons.more_vert_rounded,
                                          size: 18,
                                          color: Color(0xFF64748B),
                                        ),
                                        onSelected: (val) {
                                          controller.viewItemDetails(item);
                                        },
                                        itemBuilder: (context) => [
                                          const PopupMenuItem(
                                            value: 'view',
                                            child: Text('View Details'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        );
                      }),
                    ],
                  ),
                ),
              );
            },
          ),

          // Pagination Footer
          Obx(() {
            final start = controller.startEntryIndex;
            final end = controller.endEntryIndex;
            final currentPage = controller.currentPage.value;
            final isLoading = controller.isLoading.value;
            final hasMorePage = controller.effectiveHasMorePage;

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: borderColor)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: Responsive.sp(context, 13),
                        color: const Color(0xFF94A3B8),
                      ),
                      children: [
                        const TextSpan(text: 'Showing '),
                        TextSpan(
                          text: '$start',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF475569),
                          ),
                        ),
                        const TextSpan(text: ' to '),
                        TextSpan(
                          text: '$end',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF475569),
                          ),
                        ),
                        TextSpan(text: ' items (Page $currentPage)'),
                      ],
                    ),
                  ),

                  Row(
                    children: [
                      _buildPageNavBtn(
                        context,
                        Icons.keyboard_double_arrow_left_rounded,
                        onTap: currentPage > 1 && !isLoading
                            ? () => controller.goToFirstPage()
                            : null,
                      ),
                      const SizedBox(width: 6),
                      _buildPageNavBtn(
                        context,
                        Icons.keyboard_arrow_left_rounded,
                        onTap: currentPage > 1 && !isLoading
                            ? () => controller.previousPage()
                            : null,
                      ),
                      const SizedBox(width: 6),
                      ...controller.visiblePageNumbers.map((pageNum) {
                        final isSelected = pageNum == currentPage;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6.0),
                          child: _buildPageNumBtn(
                            context,
                            '$pageNum',
                            isSelected,
                            onTap: isLoading || isSelected
                                ? () {}
                                : () => controller.setPage(pageNum),
                          ),
                        );
                      }),
                      _buildPageNavBtn(
                        context,
                        Icons.keyboard_arrow_right_rounded,
                        onTap:
                            (hasMorePage ||
                                    currentPage < controller.totalPages) &&
                                !isLoading
                            ? () => controller.nextPage()
                            : null,
                      ),
                      const SizedBox(width: 6),
                      _buildPageNavBtn(
                        context,
                        Icons.keyboard_double_arrow_right_rounded,
                        onTap:
                            (currentPage < controller.totalPages) && !isLoading
                            ? () => controller.goToLastPage()
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildStatusCell(BuildContext context, String status) {
    final cleanStatus = status.trim();
    if (cleanStatus.isEmpty || cleanStatus == 'null' || cleanStatus == '-') {
      return Text(
        '-',
        textAlign: TextAlign.start,
        style: TextStyle(
          fontFamily: 'Public Sans',
          fontSize: Responsive.sp(context, 13),
          fontWeight: FontWeight.w400,
          color: const Color(0xB32F2B3D),
        ),
      );
    }

    final lower = cleanStatus.toLowerCase();
    final Color color = lower == 'active'
        ? const Color(0xFF10B981)
        : (lower == 'inactive' || lower == 'out of stock')
        ? const Color(0xFFDC2626)
        : const Color(0xB32F2B3D);

    final displayStatus = cleanStatus.length == 1
        ? cleanStatus.toUpperCase()
        : cleanStatus[0].toUpperCase() + cleanStatus.substring(1);

    return Text(
      displayStatus,
      textAlign: TextAlign.start,
      style: TextStyle(
        fontFamily: 'Public Sans',
        fontSize: Responsive.sp(context, 13),
        fontWeight: FontWeight.w400,
        color: color,
      ),
    );
  }

  Widget _buildHeaderCell(
    BuildContext context,
    String text,
    bool hasDivider, {
    Alignment alignment = Alignment.centerLeft,
  }) {
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: alignment,
            child: Text(
              text,
              textAlign: alignment == Alignment.centerRight
                  ? TextAlign.end
                  : TextAlign.start,
              style: TextStyle(
                fontFamily: 'Public Sans',
                fontSize: Responsive.sp(context, 12),
                fontWeight: FontWeight.w500,
                color: const Color(0xE62F2B3D),
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPageNavBtn(
    BuildContext context,
    IconData icon, {
    VoidCallback? onTap,
  }) {
    final bool isEnabled = onTap != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: isEnabled ? const Color(0xFFF1F5F9) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Center(
          child: Icon(
            icon,
            size: 18,
            color: isEnabled
                ? const Color(0xFF475569)
                : const Color(0xFFCBD5E1),
          ),
        ),
      ),
    );
  }

  Widget _buildPageNumBtn(
    BuildContext context,
    String num,
    bool isSelected, {
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFCF4340) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Center(
          child: Text(
            num,
            style: TextStyle(
              fontSize: Responsive.sp(context, 13),
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? Colors.white : const Color(0xFF475569),
            ),
          ),
        ),
      ),
    );
  }
}
