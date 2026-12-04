import 'dart:typed_data';
import 'package:admin_app/utils/color_manager.dart';
import 'package:admin_app/utils/coordinate_validator.dart';
import 'package:admin_app/utils/receipt_picker.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:admin_app/controllers/order_controller.dart';
import 'package:admin_app/controllers/order_details_controller.dart';
import 'package:admin_app/utils/responsive.dart';
import 'widgets/sidebar.dart';

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key});

  static String _formatTitleCase(String input) {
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

  void _handleBack(OrderDetailsController controller) {
    if (Get.isRegistered<OrderController>()) {
      final orderCtrl = Get.find<OrderController>();
      orderCtrl.syncOrderUpdates(
        orderKey: controller.orderKey.value,
        orderId: controller.orderId.value,
        orderStatus: controller.orderStatus.value,
        shippingStatus: controller.shipmentStatus.value,
        paymentStatus: controller.paymentMethod.value,
      );
    }
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final OrderDetailsController controller = Get.put(OrderDetailsController());

    final isMobileOrTablet =
        Responsive.isMobile(context) || Responsive.isTablet(context);
    final dynamicPadding = Responsive.dynamicPadding(context);
    final spacingHeight = Responsive.h(context, 2.5).clamp(16.0, 24.0);

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop && Get.isRegistered<OrderController>()) {
          final orderCtrl = Get.find<OrderController>();
          orderCtrl.syncOrderUpdates(
            orderKey: controller.orderKey.value,
            orderId: controller.orderId.value,
            orderStatus: controller.orderStatus.value,
            shippingStatus: controller.shipmentStatus.value,
            paymentStatus: controller.paymentMethod.value,
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F7FB),
        drawer: isMobileOrTablet
            ? const Drawer(
                backgroundColor: Colors.white,
                child: Sidebar(isDrawer: true, activeRoute: '/orders'),
              )
            : null,
        body: Stack(
          children: [
            // Main Scrollable Area
            Padding(
              padding: EdgeInsets.only(left: isMobileOrTablet ? 0.0 : 72.0),
              child: Column(
                children: [
                  // Order Details Top Header Bar
                  Obx(
                    () => _buildOrderHeaderBar(
                      context,
                      controller,
                      isMobileOrTablet,
                    ),
                  ),

                  // Top Action Bar with Go Back (Fixed / Non-scrolling)
                  Container(
                    width: double.infinity,
                    color: const Color(0xFFF6F7FB),
                    padding: EdgeInsets.fromLTRB(
                      dynamicPadding,
                      14,
                      dynamicPadding,
                      12,
                    ),
                    // child: Align(
                    //   alignment: Alignment.centerLeft,
                    //   child: _buildGoBackButton(context),
                    // ),
                  ),

                  // Main Content
                  Expanded(
                    child: Obx(() {
                      if (controller.isLoading.value &&
                          controller.orderNo.value.isEmpty) {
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
                              return ScrollConfiguration(
                                behavior: ScrollConfiguration.of(
                                  context,
                                ).copyWith(scrollbars: false),
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: ScrollbarTheme(
                                        data: ScrollbarThemeData(
                                          thickness: WidgetStateProperty.all(3),
                                        ),
                                        child: Scrollbar(
                                          controller:
                                              controller.leftScrollController,
                                          thumbVisibility: true,
                                          thickness: 3,
                                          radius: const Radius.circular(4),
                                          child: SingleChildScrollView(
                                            controller:
                                                controller.leftScrollController,
                                            padding: EdgeInsets.only(
                                              right: 6,
                                              bottom: spacingHeight,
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
                                    SizedBox(height: spacingHeight),
                                    Expanded(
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
                                            controller: controller
                                                .rightScrollController,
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
                                  // Left Column (Order Details, Shipping/Billing, Price, Docs)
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
                                  // Right Column (Payments, Order Items, Shipping Activity)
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
                                            controller: controller
                                                .rightScrollController,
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
                child: Sidebar(activeRoute: '/orders'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderHeaderBar(
    BuildContext context,
    OrderDetailsController controller,
    bool isMobileOrTablet,
  ) {
    final horizontalPadding = Responsive.dynamicPadding(context);
    final rawOrderNo = controller.orderNo.value.trim();
    final displayOrderNo = (rawOrderNo.isEmpty || rawOrderNo == '-')
        ? '-'
        : (rawOrderNo.startsWith('#') ? rawOrderNo : '#$rawOrderNo');

    final paymentText = controller.paymentDueDisplay;
    final isDue = paymentText.contains('₹');
    final paymentStatus = controller.paymentMethod.value.trim().toLowerCase();
    final isPaymentPaid =
        paymentStatus == 'paid' ||
        paymentText.trim().toLowerCase() == 'paid' ||
        controller.orderStatus.value.trim().toLowerCase() == 'paid';

    final rawOrderStatus = controller.orderStatus.value.trim();
    final isVoidStatus =
        rawOrderStatus.toLowerCase() == 'void' ||
        rawOrderStatus.toLowerCase() == 'rejected' ||
        rawOrderStatus.toLowerCase() == 'cancelled';
    final orderStatusText =
        (rawOrderStatus.isEmpty ||
            rawOrderStatus == 'null' ||
            rawOrderStatus == '-')
        ? '-'
        : (rawOrderStatus.length == 1
              ? rawOrderStatus.toUpperCase()
              : rawOrderStatus[0].toUpperCase() + rawOrderStatus.substring(1));

    final channelPrefix = controller.channel.value.trim().isNotEmpty
        ? controller.channel.value.trim().toUpperCase()
        : 'ZOHO BOOKS';

    final List<String> metaParts = [
      channelPrefix,
      if (controller.date.value.trim().isNotEmpty &&
          controller.date.value.trim() != '-')
        controller.date.value.trim(),
      if (controller.customer.value.trim().isNotEmpty &&
          controller.customer.value.trim() != '-')
        _formatTitleCase(controller.customer.value.trim()),
      if (controller.company.value.trim().isNotEmpty &&
          controller.company.value.trim() != '-')
        controller.company.value.trim(),
    ];

    final dueVal = controller.dueAmountValue > 0
        ? controller.dueAmountValue
        : 0.0;

    final totalDisplay = controller.grandTotal.value.trim().isEmpty
        ? '₹0.00'
        : controller.grandTotal.value.replaceAll('₹ ', '₹');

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
          // Left Section: Back button + Order Title, Badges & Metadata
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (isMobileOrTablet) ...[
                  IconButton(
                    icon: const Icon(
                      Icons.menu_rounded,
                      color: Color(0xFF1E293B),
                      size: 22,
                    ),
                    onPressed: () {
                      Scaffold.of(context).openDrawer();
                    },
                  ),
                  const SizedBox(width: 6),
                ],
                InkWell(
                  onTap: () => _handleBack(controller),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.chevron_left_rounded,
                        size: 20,
                        color: Color(0xFF64748B),
                      ),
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
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            'Order $displayOrderNo',
                            style: const TextStyle(
                              fontFamily: 'Public Sans',
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              final textToCopy =
                                  controller.orderNo.value.trim().isNotEmpty &&
                                      controller.orderNo.value.trim() != '-'
                                  ? controller.orderNo.value.trim()
                                  : displayOrderNo;
                              Clipboard.setData(
                                ClipboardData(text: textToCopy),
                              );
                              Get.snackbar(
                                'Copied',
                                'Order No copied to clipboard',
                                snackPosition: SnackPosition.BOTTOM,
                                duration: const Duration(seconds: 2),
                                backgroundColor: const Color(0xFF1E293B),
                                colorText: Colors.white,
                                margin: const EdgeInsets.all(16),
                                maxWidth: 320,
                              );
                            },
                            borderRadius: BorderRadius.circular(4),
                            child: const Padding(
                              padding: EdgeInsets.all(2.0),
                              child: Icon(
                                Icons.copy_rounded,
                                size: 16,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                          // Payment Pill
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isDue
                                  ? const Color(0xFFFFEDD5)
                                  : const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: _buildRupeeText(
                              paymentText,
                              style: TextStyle(
                                fontFamily: 'Public Sans',
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isDue
                                    ? const Color(0xFFEA580C)
                                    : const Color(0xFF15803D),
                              ),
                            ),
                          ),
                          // Order Status Pill
                          if (orderStatusText != '-')
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isVoidStatus
                                    ? const Color(0xFFFEE2E2)
                                    : const Color(0xFFDBEAFE),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                orderStatusText,
                                style: TextStyle(
                                  fontFamily: 'Public Sans',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isVoidStatus
                                      ? const Color(0xFFDC2626)
                                      : const Color(0xFF1D4ED8),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        metaParts.join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Public Sans',
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // Right Section: ORDER TOTAL + Generate Invoice + Collect Button
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'ORDER TOTAL',
                    style: TextStyle(
                      fontFamily: 'Public Sans',
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF94A3B8),
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  _buildRupeeText(
                    totalDisplay,
                    style: const TextStyle(
                      fontFamily: 'Public Sans',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              // Generate Invoice / Invoice Download Button + Collect Button
              Obx(() {
                final isLoading = controller.isDownloadingInvoice.value;
                final hasInvoiceId =
                    controller.invoiceId.value.trim().isNotEmpty &&
                    controller.invoiceId.value.trim() != 'null';
                final displayCode =
                    (controller.invoiceNumber.value.trim().isNotEmpty &&
                        controller.invoiceNumber.value.trim() != 'null')
                    ? controller.invoiceNumber.value.trim()
                    : (hasInvoiceId ? controller.invoiceId.value.trim() : '-');
                final hasValidInvoice =
                    (hasInvoiceId &&
                        displayCode.isNotEmpty &&
                        displayCode != '-') ||
                    controller.orderStatus.value.trim().toLowerCase() ==
                        'invoiced';

                final bool showCollect =
                    !isVoidStatus && !isPaymentPaid && dueVal > 0;

                if (!hasValidInvoice && !showCollect) {
                  return const SizedBox.shrink();
                }

                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(width: 16),
                    if (hasValidInvoice)
                      InkWell(
                        onTap: isLoading
                            ? null
                            : () => controller.downloadInvoiceById(
                                controller.invoiceId.value,
                              ),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          height: 36,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              isLoading
                                  ? const SizedBox(
                                      width: 15,
                                      height: 15,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFF475569),
                                      ),
                                    )
                                  : const Icon(
                                      Icons.file_download_outlined,
                                      size: 16,
                                      color: Color(0xFF475569),
                                    ),
                              const SizedBox(width: 6),
                              const Text(
                                'Download Invoice',
                                style: TextStyle(
                                  fontFamily: 'Public Sans',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF475569),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (hasValidInvoice && showCollect)
                      const SizedBox(width: 10),
                    if (showCollect)
                      Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFCF4340),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Center(
                          widthFactor: 1.0,
                          child: _buildRupeeText(
                            'Collect ₹${dueVal.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontFamily: 'Public Sans',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGoBackButton(BuildContext context) {
    return InkWell(
      onTap: () => Get.back(),
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.chevron_left_rounded,
              color: ColorManager.cherryApple,
              size: 22,
            ),
            const SizedBox(width: 2),
            Text(
              'Go Back',
              style: TextStyle(
                fontFamily: 'Public Sans',
                fontSize: Responsive.sp(context, 12),
                fontWeight: FontWeight.w600,
                color: const Color(0xFFCF4340),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddNewPaymentButton(
    BuildContext context,
    OrderDetailsController controller,
  ) {
    return Obx(() {
      final status = controller.orderStatus.value.trim().toLowerCase();
      if (status == 'void' || status == 'rejected' || status == 'cancelled') {
        return const SizedBox.shrink();
      }
      return InkWell(
        onTap: () => _showAddPaymentDrawer(context, controller),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFCF4340),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.add_rounded, color: Colors.white, size: 16),
              const SizedBox(width: 4),
              Text(
                'Add Payment',
                style: TextStyle(
                  fontFamily: 'Public Sans',
                  fontSize: Responsive.sp(context, 11),
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildAcceptAllButton(
    BuildContext context,
    OrderDetailsController controller,
  ) {
    return Obx(() {
      if (controller.isOrderAccepted.value ||
          controller.isRejectingOrder.value ||
          !controller.isDraftOrPending) {
        return const SizedBox.shrink();
      }
      final allRejected =
          controller.orderItems.isNotEmpty &&
          controller.orderItems.every((item) => item.isRejected.value);
      if (allRejected) {
        return const SizedBox.shrink();
      }
      final isSelected = !allRejected;
      final isAccepting = controller.isAcceptingOrder.value;
      // Read Rx values so Obx rebuilds whenever coordinates change
      final _ = controller.hasValidCoordinates.value;
      final latErr = CoordinateValidator.validateLatitude(
        controller.latitudeController.text,
      );
      final lngErr = CoordinateValidator.validateLongitude(
        controller.longitudeController.text,
      );
      final canAccept = latErr == null && lngErr == null;

      return Tooltip(
        message: canAccept
            ? ''
            : (latErr ?? lngErr ?? 'Enter latitude and longitude to accept'),
        child: MouseRegion(
          cursor: canAccept
              ? SystemMouseCursors.click
              : SystemMouseCursors.forbidden,
          child: Opacity(
            opacity: canAccept ? 1.0 : 0.45,
            child: InkWell(
              onTap: (isAccepting || !canAccept)
                  ? null
                  : () => controller.acceptAllItems(),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF16A34A) : Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: const Color(0xFF16A34A),
                    width: 1.0,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (isAccepting) ...[
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Accepting...',
                        style: TextStyle(
                          fontFamily: 'Public Sans',
                          fontSize: Responsive.sp(context, 11),
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ] else ...[
                      Icon(
                        Icons.check_rounded,
                        color: isSelected
                            ? Colors.white
                            : ColorManager.simpleGreen,
                        size: 15,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Accept',
                        style: TextStyle(
                          fontFamily: 'Public Sans',
                          fontSize: Responsive.sp(context, 11),
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : ColorManager.simpleGreen,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildRejectAllButton(
    BuildContext context,
    OrderDetailsController controller,
  ) {
    return Obx(() {
      if (controller.isOrderAccepted.value ||
          controller.isAcceptingOrder.value ||
          !controller.isDraftOrPending) {
        return const SizedBox.shrink();
      }
      final isSelected =
          controller.orderItems.isNotEmpty &&
          controller.orderItems.every((item) => item.isRejected.value);
      final isRejecting = controller.isRejectingOrder.value;

      return InkWell(
        onTap: isRejecting ? null : () => controller.rejectAllItems(),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFCF4340) : Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFCF4340), width: 1.0),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (isRejecting) ...[
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFFCF4340),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Rejecting...',
                  style: TextStyle(
                    fontFamily: 'Public Sans',
                    fontSize: Responsive.sp(context, 11),
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFCF4340),
                  ),
                ),
              ] else ...[
                Icon(
                  Icons.close,
                  color: isSelected ? Colors.white : const Color(0xFFCF4340),
                  size: 15,
                ),
                const SizedBox(width: 6),
                Text(
                  'Reject',
                  style: TextStyle(
                    fontFamily: 'Public Sans',
                    fontSize: Responsive.sp(context, 11),
                    fontWeight: FontWeight.w500,
                    color: isSelected ? Colors.white : const Color(0xFFCF4340),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    });
  }

  void _showAddPaymentDrawer(
    BuildContext context,
    OrderDetailsController controller,
  ) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss Add Payment Drawer',
      barrierColor: const Color(0x73000000),
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (context, anim1, anim2) {
        return const SizedBox.shrink();
      },
      transitionBuilder: (context, anim1, anim2, child) {
        final curvedValue = CurvedAnimation(
          parent: anim1,
          curve: Curves.easeOutCubic,
        ).value;
        return Transform.translate(
          offset: Offset((1.0 - curvedValue) * 380, 0),
          child: AddPaymentDrawer(controller: controller),
        );
      },
    );
  }

  // ===========================================================================
  // LEFT COLUMN SECTION
  // ===========================================================================
  Widget _buildLeftSection(
    BuildContext context,
    OrderDetailsController controller,
    double spacingHeight,
  ) {
    return Column(
      children: [
        _buildOrderDetailsCard(context, controller),
        SizedBox(height: spacingHeight),
        _buildShippingAndBillingAddressCard(context, controller),
        SizedBox(height: spacingHeight),
        _buildPriceDetailsCard(context, controller),
        SizedBox(height: spacingHeight),
        _buildDocumentsCard(context, controller),
      ],
    );
  }

  // 1. Order Details Card
  Widget _buildOrderDetailsCard(
    BuildContext context,
    OrderDetailsController controller,
  ) {
    final borderColor = const Color(0xFFE2E8F0);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFE5E5E6),
            blurRadius: 6.0,
            spreadRadius: 2.2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Details',
            style: TextStyle(
              fontFamily: 'Public-Sans',
              fontSize: Responsive.sp(context, 15),
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          // Obx(
          //   () =>
          Column(
            children: [
              Obx(
                () => _buildKeyValueRow(
                  'Order No',
                  controller.orderNo.value,
                  isBoldValue: true,
                ),
              ),
              const SizedBox(height: 10),
              DottedLine(
                direction: Axis.horizontal,
                alignment: WrapAlignment.center,
                lineLength: double.infinity,
                lineThickness: 1.0,
                dashLength: 4.0,
                dashColor: Colors.grey.shade300,
                dashGapLength: 2.0,
                dashGapColor: Colors.transparent,
              ),
              const SizedBox(height: 10),
              Obx(() {
                final raw = controller.channel.value.trim();
                final channelVal = raw.isNotEmpty
                    ? raw.toUpperCase()
                    : 'ZOHO BOOKS';
                return _buildKeyValueRow(
                  'Channel',
                  channelVal,
                  isBoldValue: true,
                );
              }),
              const SizedBox(height: 10),
              DottedLine(
                direction: Axis.horizontal,
                alignment: WrapAlignment.center,
                lineLength: double.infinity,
                lineThickness: 1.0,
                dashLength: 4.0,
                dashColor: Colors.grey.shade300,
                dashGapLength: 2.0,
                dashGapColor: Colors.transparent,
              ),
              const SizedBox(height: 10),
              _buildKeyValueRow(
                'Date & Time',
                controller.date.value,
                isBoldValue: true,
              ),
              const SizedBox(height: 10),
              DottedLine(
                direction: Axis.horizontal,
                alignment: WrapAlignment.center,
                lineLength: double.infinity,
                lineThickness: 1.0,
                dashLength: 4.0,
                dashColor: Colors.grey.shade300,
                dashGapLength: 2.0,
                dashGapColor: Colors.transparent,
              ),
              const SizedBox(height: 10),
              _buildKeyValueRow(
                'Customer',
                _formatTitleCase(controller.customer.value),
                isBoldValue: false,
              ),
              const SizedBox(height: 10),
              DottedLine(
                direction: Axis.horizontal,
                alignment: WrapAlignment.center,
                lineLength: double.infinity,
                lineThickness: 1.0,
                dashLength: 4.0,
                dashColor: Colors.grey.shade300,
                dashGapLength: 2.0,
                dashGapColor: Colors.transparent,
              ),
              const SizedBox(height: 10),
              // _buildKeyValueRow(
              //   'Company',
              //   controller.company.value,
              //   isBoldValue: true,
              // ),
              _buildKeyValueRow(
                'Status',
                controller.orderStatus.value.isNotEmpty
                    ? '${controller.orderStatus.value[0].toUpperCase()}${controller.orderStatus.value.substring(1)}'
                    : '',
                isBoldValue: true,
              ),
              const SizedBox(height: 10),
              DottedLine(
                direction: Axis.horizontal,
                alignment: WrapAlignment.center,
                lineLength: double.infinity,
                lineThickness: 1.0,
                dashLength: 4.0,
                dashColor: Colors.grey.shade300,
                dashGapLength: 2.0,
                dashGapColor: Colors.transparent,
              ),
              const SizedBox(height: 10),
              _buildKeyValueRow(
                'Payment',
                controller.paymentDueDisplay,
                customValueWidget: _buildRupeeText(
                  controller.paymentDueDisplay,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: 'Public Sans',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: controller.paymentDueDisplay.contains('₹')
                        ? const Color(0xFFF97316)
                        : const Color(0xFF10B981),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              DottedLine(
                direction: Axis.horizontal,
                alignment: WrapAlignment.center,
                lineLength: double.infinity,
                lineThickness: 1.0,
                dashLength: 4.0,
                dashColor: Colors.grey.shade300,
                dashGapLength: 2.0,
                dashGapColor: Colors.transparent,
              ),
              const SizedBox(height: 10),
              _buildKeyValueRow(
                'Shipment',
                controller.shipmentStatus.value,
                customValueWidget: Obx(() {
                  final raw = controller.shipmentStatus.value.trim();
                  if (raw.isEmpty || raw == 'null' || raw == '-') {
                    return const Text(
                      '-',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFF97316),
                      ),
                    );
                  }
                  final display = controller.formatTitleCase(raw);
                  return Text(
                    display,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFF97316),
                    ),
                  );
                }),
              ),
            ],
          ),
          //),
        ],
      ),
    );
  }

  // 2. Shipping & Billing Address Card
  Widget _buildShippingAndBillingAddressCard(
    BuildContext context,
    OrderDetailsController controller,
  ) {
    final borderColor = const Color(0xFFE2E8F0);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFE5E5E6),
            blurRadius: 6.0,
            spreadRadius: 2.2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Shipping Address ---
            Text(
              'Shipping Address',
              style: TextStyle(
                fontFamily: 'Public-Sans',
                fontSize: Responsive.sp(context, 15),
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              (controller.shippingName.value.trim().isEmpty ||
                      controller.shippingName.value.trim() == 'null')
                  ? '-'
                  : _formatTitleCase(controller.shippingName.value),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              (controller.shippingPhone.value.trim().isEmpty ||
                      controller.shippingPhone.value.trim() == 'null')
                  ? '-'
                  : controller.shippingPhone.value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              (controller.shippingAddress.value.trim().isEmpty ||
                      controller.shippingAddress.value.trim() == 'null')
                  ? '-'
                  : controller.shippingAddress.value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Color(0xFF1E293B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF1E293B),
                ),
                children: [
                  const TextSpan(text: 'Pincode: '),
                  TextSpan(
                    text:
                        (controller.shippingPincode.value.trim().isEmpty ||
                            controller.shippingPincode.value.trim() == 'null')
                        ? '-'
                        : controller.shippingPincode.value,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            DottedLine(
              direction: Axis.horizontal,
              alignment: WrapAlignment.center,
              lineLength: double.infinity,
              lineThickness: 1.0,
              dashLength: 4.0,
              dashColor: Colors.grey.shade300,
              dashGapLength: 2.0,
              dashGapColor: Colors.transparent,
            ),
            const SizedBox(height: 16),

            // --- Billing Address ---
            Text(
              'Billing Address',
              style: TextStyle(
                fontFamily: 'Public-Sans',
                fontSize: Responsive.sp(context, 15),
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              (controller.billingName.value.trim().isEmpty ||
                      controller.billingName.value.trim() == 'null')
                  ? '-'
                  : _formatTitleCase(controller.billingName.value),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              (controller.billingPhone.value.trim().isEmpty ||
                      controller.billingPhone.value.trim() == 'null')
                  ? '-'
                  : controller.billingPhone.value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              (controller.billingAddress.value.trim().isEmpty ||
                      controller.billingAddress.value.trim() == 'null')
                  ? '-'
                  : controller.billingAddress.value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Color(0xFF64748B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF64748B),
                ),
                children: [
                  const TextSpan(text: 'Pincode: '),
                  TextSpan(
                    text:
                        (controller.billingPincode.value.trim().isEmpty ||
                            controller.billingPincode.value.trim() == 'null')
                        ? '-'
                        : controller.billingPincode.value,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 4. Price Details Card
  Widget _buildPriceDetailsCard(
    BuildContext context,
    OrderDetailsController controller,
  ) {
    final borderColor = const Color(0xFFE2E8F0);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFE5E5E6),
            blurRadius: 6.0,
            spreadRadius: 2.2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Invoice Summary',
            style: TextStyle(
              fontFamily: 'Public-Sans',
              fontSize: Responsive.sp(context, 15),
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          Obx(
            () => Column(
              children: [
                _buildKeyValueRow(
                  'Subtotal',
                  controller.subtotal.value,
                  isBoldValue: false,
                ),
                //const SizedBox(height: 10),
                // DottedLine(
                //   direction: Axis.horizontal,
                //   alignment: WrapAlignment.center,
                //   lineLength: double.infinity,
                //   lineThickness: 1.0,
                //   dashLength: 4.0,
                //   dashColor: Colors.grey.shade300,
                //   dashGapLength: 2.0,
                //   dashGapColor: Colors.transparent,
                // ),
                // const SizedBox(height: 10),
                // _buildKeyValueRow(
                //   'Shipping Fee',
                //   controller.shippingFee.value,
                //   isBoldValue: false,
                // ),
                //const SizedBox(height: 10),
                // DottedLine(
                //   direction: Axis.horizontal,
                //   alignment: WrapAlignment.center,
                //   lineLength: double.infinity,
                //   lineThickness: 1.0,
                //   dashLength: 4.0,
                //   dashColor: Colors.grey.shade300,
                //   dashGapLength: 2.0,
                //   dashGapColor: Colors.transparent,
                // ),
                // const SizedBox(height: 10),
                // _buildKeyValueRow(
                //   'Platform Fee',
                //   controller.platformFee.value,
                //   isBoldValue: false,
                // ),
                // const SizedBox(height: 10),
                // DottedLine(
                //   direction: Axis.horizontal,
                //   alignment: WrapAlignment.center,
                //   lineLength: double.infinity,
                //   lineThickness: 1.0,
                //   dashLength: 4.0,
                //   dashColor: Colors.grey.shade300,
                //   dashGapLength: 2.0,
                //   dashGapColor: Colors.transparent,
                // ),
                //const SizedBox(height: 10),
                // _buildKeyValueRow(
                //   'Bank Fee',
                //   controller.bankFee.value,
                //   isBoldValue: false,
                // ),
                // const SizedBox(height: 10),
                // DottedLine(
                //   direction: Axis.horizontal,
                //   alignment: WrapAlignment.center,
                //   lineLength: double.infinity,
                //   lineThickness: 1.0,
                //   dashLength: 4.0,
                //   dashColor: Colors.grey.shade300,
                //   dashGapLength: 2.0,
                //   dashGapColor: Colors.transparent,
                // ),
                // const SizedBox(height: 10),
                // _buildKeyValueRow(
                //   'Discount 10%',
                //   controller.discountPercent.value,
                //   isBoldValue: false,
                // ),
                //const SizedBox(height: 10),
                // DottedLine(
                //   direction: Axis.horizontal,
                //   alignment: WrapAlignment.center,
                //   lineLength: double.infinity,
                //   lineThickness: 1.0,
                //   dashLength: 4.0,
                //   dashColor: Colors.grey.shade300,
                //   dashGapLength: 2.0,
                //   dashGapColor: Colors.transparent,
                // ),
                // const SizedBox(height: 10),
                // _buildKeyValueRow(
                //   controller.couponCode.value.isNotEmpty
                //       ? (controller.couponCode.value.startsWith('#')
                //             ? 'Coupon ${controller.couponCode.value}'
                //             : 'Coupon #${controller.couponCode.value}')
                //       : 'Coupon #WELCOME10',
                //   controller.couponDiscount.value,
                //   isBoldValue: false,
                // ),
                const SizedBox(height: 10),
                DottedLine(
                  direction: Axis.horizontal,
                  alignment: WrapAlignment.center,
                  lineLength: double.infinity,
                  lineThickness: 1.0,
                  dashLength: 4.0,
                  dashColor: Colors.grey.shade300,
                  dashGapLength: 2.0,
                  dashGapColor: Colors.transparent,
                ),
                const SizedBox(height: 10),
                if (controller.cgst.value.trim().isNotEmpty &&
                    controller.cgst.value.trim() != 'null' &&
                    controller.cgst.value.trim() != '-') ...[
                  _buildKeyValueRow(
                    'CGST',
                    controller.cgst.value,
                    isBoldValue: false,
                  ),
                  const SizedBox(height: 10),
                  DottedLine(
                    direction: Axis.horizontal,
                    alignment: WrapAlignment.center,
                    lineLength: double.infinity,
                    lineThickness: 1.0,
                    dashLength: 4.0,
                    dashColor: Colors.grey.shade300,
                    dashGapLength: 2.0,
                    dashGapColor: Colors.transparent,
                  ),
                  const SizedBox(height: 10),
                ],
                if (controller.sgst.value.trim().isNotEmpty &&
                    controller.sgst.value.trim() != 'null' &&
                    controller.sgst.value.trim() != '-') ...[
                  _buildKeyValueRow(
                    'SGST',
                    controller.sgst.value,
                    isBoldValue: false,
                  ),
                  const SizedBox(height: 10),
                  DottedLine(
                    direction: Axis.horizontal,
                    alignment: WrapAlignment.center,
                    lineLength: double.infinity,
                    lineThickness: 1.0,
                    dashLength: 4.0,
                    dashColor: Colors.grey.shade300,
                    dashGapLength: 2.0,
                    dashGapColor: Colors.transparent,
                  ),
                  const SizedBox(height: 10),
                ],
                if (controller.igst.value.trim().isNotEmpty &&
                    controller.igst.value.trim() != 'null' &&
                    controller.igst.value.trim() != '-') ...[
                  _buildKeyValueRow(
                    'IGST',
                    controller.igst.value,
                    isBoldValue: false,
                  ),
                  const SizedBox(height: 10),
                  DottedLine(
                    direction: Axis.horizontal,
                    alignment: WrapAlignment.center,
                    lineLength: double.infinity,
                    lineThickness: 1.0,
                    dashLength: 4.0,
                    dashColor: Colors.grey.shade300,
                    dashGapLength: 2.0,
                    dashGapColor: Colors.transparent,
                  ),
                  const SizedBox(height: 10),
                ],

                _buildKeyValueRow(
                  'TotalTax',
                  controller.tax.value,
                  isBoldValue: false,
                ),
                const SizedBox(height: 10),
                DottedLine(
                  direction: Axis.horizontal,
                  alignment: WrapAlignment.center,
                  lineLength: double.infinity,
                  lineThickness: 1.0,
                  dashLength: 4.0,
                  dashColor: Colors.grey.shade300,
                  dashGapLength: 2.0,
                  dashGapColor: Colors.transparent,
                ),
                const SizedBox(height: 10),
                _buildKeyValueRow(
                  'Total',
                  controller.grandTotal.value,
                  isBoldLabel: true,
                  isBoldValue: true,
                  valueFontSize: 15,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 5. Documents Card
  Widget _buildDocumentsCard(
    BuildContext context,
    OrderDetailsController controller,
  ) {
    final borderColor = const Color(0xFFE2E8F0);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFE5E5E6),
            blurRadius: 6.0,
            spreadRadius: 2.2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Documents',
            style: TextStyle(
              fontFamily: 'Public-Sans',
              fontSize: Responsive.sp(context, 15),
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          Obx(() {
            final List<Widget> docRows = [];
            final standardTypes = [
              'Invoice',
              // 'Way Bill',
              // 'Credit Note',
              // 'Debit Note',
              // 'Delivery Challan',
              // 'Quotation',
            ];

            final processedTitles = <String>{};

            for (int i = 0; i < standardTypes.length; i++) {
              final typeTitle = standardTypes[i];
              processedTitles.add(typeTitle.toLowerCase().replaceAll(' ', ''));

              DocumentModel? matchedDoc;
              for (final doc in controller.documents) {
                final normTitle = doc.title.toLowerCase().replaceAll(' ', '');
                if (normTitle == typeTitle.toLowerCase().replaceAll(' ', '')) {
                  matchedDoc = doc;
                  break;
                }
              }

              final docToUse = matchedDoc;
              final isInvoiceRow =
                  typeTitle.toLowerCase().replaceAll(' ', '') == 'invoice';
              final hasInvoiceId =
                  controller.invoiceId.value.trim().isNotEmpty &&
                  controller.invoiceId.value.trim() != 'null';

              final hasFile = isInvoiceRow
                  ? hasInvoiceId
                  : (docToUse != null &&
                        docToUse.code.trim().isNotEmpty &&
                        docToUse.code.trim() != 'null' &&
                        docToUse.code.trim() != '-');

              final String displayCode = isInvoiceRow
                  ? (controller.invoiceNumber.value.trim().isNotEmpty &&
                            controller.invoiceNumber.value.trim() != 'null'
                        ? controller.invoiceNumber.value.trim()
                        : (docToUse?.code.trim().isNotEmpty == true &&
                                  docToUse!.code.trim() != 'null' &&
                                  docToUse.code != '-'
                              ? docToUse.code.trim()
                              : (controller.invoiceId.value.trim().isNotEmpty &&
                                        controller.invoiceId.value.trim() !=
                                            'null'
                                    ? controller.invoiceId.value.trim()
                                    : '-')))
                  : (docToUse?.code ?? '');

              if (i > 0) {
                docRows.add(const SizedBox(height: 10));
                docRows.add(
                  DottedLine(
                    direction: Axis.horizontal,
                    alignment: WrapAlignment.center,
                    lineLength: double.infinity,
                    lineThickness: 1.0,
                    dashLength: 4.0,
                    dashColor: Colors.grey.shade300,
                    dashGapLength: 2.0,
                    dashGapColor: Colors.transparent,
                  ),
                );
                docRows.add(const SizedBox(height: 10));
              }

              Widget actionWidget;
              if (isInvoiceRow) {
                final isLoading = controller.isDownloadingInvoice.value;
                final isVoidStatus =
                    controller.orderStatus.value.trim().toLowerCase() ==
                        'void' ||
                    controller.orderStatus.value.trim().toLowerCase() ==
                        'rejected' ||
                    controller.orderStatus.value.trim().toLowerCase() ==
                        'cancelled';
                final hasValidInvoice =
                    (hasInvoiceId &&
                        displayCode.isNotEmpty &&
                        displayCode != '-') ||
                    controller.orderStatus.value.trim().toLowerCase() ==
                        'invoiced';

                if (!hasValidInvoice) {
                  // Step 1: "Refresh Invoice" button (always visible when no valid invoice is found)
                  actionWidget = InkWell(
                    onTap: (isLoading || isVoidStatus)
                        ? null
                        : () {
                            controller.generateInvoice();
                          },
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isVoidStatus
                            ? const Color(0xFFF1F5F9)
                            : const Color(0xFFF8FAFC),
                        border: Border.all(
                          color: isVoidStatus
                              ? const Color(0xFFCBD5E1)
                              : const Color(0xFFE2E8F0),
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          isLoading
                              ? const SizedBox(
                                  width: 13,
                                  height: 13,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF1E293B),
                                  ),
                                )
                              : Icon(
                                  Icons.sync_rounded,
                                  size: 14,
                                  color: isVoidStatus
                                      ? const Color(0xFF94A3B8)
                                      : const Color(0xFF1E293B),
                                ),
                          const SizedBox(width: 4),
                          Text(
                            'Refresh Invoice',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isVoidStatus
                                  ? const Color(0xFF94A3B8)
                                  : const Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                } else {
                  actionWidget = InkWell(
                    onTap: () {
                      if (isLoading) return;
                      controller.downloadInvoiceById(
                        controller.invoiceId.value,
                      );
                    },
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          isLoading
                              ? const SizedBox(
                                  width: 15,
                                  height: 15,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF475569),
                                  ),
                                )
                              : const Icon(
                                  Icons.file_download_outlined,
                                  size: 16,
                                  color: Color(0xFF475569),
                                ),
                          const SizedBox(width: 6),
                          const Text(
                            'Download Invoice',
                            style: TextStyle(
                              fontFamily: 'Public Sans',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
              } else if (hasFile) {
                actionWidget = InkWell(
                  onTap: () {
                    if (docToUse != null) {
                      controller.downloadDocument(docToUse);
                    }
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.download_outlined,
                          size: 14,
                          color: Color(0xFF1E293B),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          displayCode,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              } else {
                actionWidget = const Text(
                  '-',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF64748B),
                  ),
                );
              }

              docRows.add(
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      typeTitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    actionWidget,
                  ],
                ),
              );
            }

            // Append any additional documents from controller.documents not in standard types
            for (final doc in controller.documents) {
              final normTitle = doc.title.toLowerCase().replaceAll(' ', '');
              if (!processedTitles.contains(normTitle)) {
                docRows.add(const SizedBox(height: 10));
                // docRows.add(
                //   DottedLine(
                //     direction: Axis.horizontal,
                //     alignment: WrapAlignment.center,
                //     lineLength: double.infinity,
                //     lineThickness: 1.0,
                //     dashLength: 4.0,
                //     dashColor: Colors.grey.shade300,
                //     dashGapLength: 2.0,
                //     dashGapColor: Colors.transparent,
                //   ),
                // );
                // docRows.add(const SizedBox(height: 10));

                // docRows.add(
                //   Row(
                //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //     children: [
                //       Text(
                //         doc.title,
                //         style: const TextStyle(
                //           fontSize: 13,
                //           color: Color(0xFF64748B),
                //         ),
                //       ),
                //       hasFile
                //           ? InkWell(
                //               onTap: () => controller.downloadDocument(doc),
                //               borderRadius: BorderRadius.circular(6),
                //               child: Container(
                //                 padding: const EdgeInsets.symmetric(
                //                   horizontal: 10,
                //                   vertical: 6,
                //                 ),
                //                 decoration: BoxDecoration(
                //                   color: const Color(0xFFF8FAFC),
                //                   border: Border.all(
                //                     color: const Color(0xFFE2E8F0),
                //                   ),
                //                   borderRadius: BorderRadius.circular(6),
                //                 ),
                //                 child: Row(
                //                   mainAxisSize: MainAxisSize.min,
                //                   children: [
                //                     const Icon(
                //                       Icons.download_outlined,
                //                       size: 14,
                //                       color: Color(0xFF1E293B),
                //                     ),
                //                     const SizedBox(width: 4),
                //                     Text(
                //                       doc.code,
                //                       style: const TextStyle(
                //                         fontSize: 11,
                //                         fontWeight: FontWeight.w700,
                //                         color: Color(0xFF1E293B),
                //                       ),
                //                     ),
                //                   ],
                //                 ),
                //               ),
                //             )
                //           : const Text(
                //               '-',
                //               style: TextStyle(
                //                 fontSize: 13,
                //                 fontWeight: FontWeight.w500,
                //                 color: Color(0xFF64748B),
                //               ),
                //             ),
                //     ],
                //   ),
                // );
              }
            }

            return Column(children: docRows);
          }),
        ],
      ),
    );
  }

  // ===========================================================================
  // RIGHT COLUMN SECTION
  // ===========================================================================
  Widget _buildRightSection(
    BuildContext context,
    OrderDetailsController controller,
    double spacingHeight,
  ) {
    return Column(
      children: [
        _buildPaymentsTransactionsCard(context, controller),
        SizedBox(height: spacingHeight),
        _buildOrderItemsCard(context, controller),
        SizedBox(height: spacingHeight),
        _buildShippingActivityCard(context, controller),
      ],
    );
  }

  // 1. Payments Transactions Card
  Widget _buildPaymentsTransactionsCard(
    BuildContext context,
    OrderDetailsController controller,
  ) {
    final borderColor = const Color(0xFFE2E8F0);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFE5E5E6),
            blurRadius: 6.0,
            spreadRadius: 2.2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'Payments Transactions',
                    style: TextStyle(
                      fontFamily: 'Public-Sans',
                      fontSize: Responsive.sp(context, 15),
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                _buildAddNewPaymentButton(context, controller),
              ],
            ),
          ),
          DottedLine(
            direction: Axis.horizontal,
            alignment: WrapAlignment.center,
            lineLength: double.infinity,
            lineThickness: 1.0,
            dashLength: 4.0,
            dashColor: Colors.grey.shade300,
            dashGapLength: 2.0,
            dashGapColor: Colors.transparent,
          ),
          // Payment Progress Line Bar
          Obx(() {
            final total = controller.orderTotalValue;
            final paid = controller.paidAmountValue;
            final due = controller.dueAmountValue > 0
                ? controller.dueAmountValue
                : 0.0;
            final progress = total > 0 ? (paid / total).clamp(0.0, 1.0) : 0.0;

            final paymentStatus = controller.paymentMethod.value
                .trim()
                .toLowerCase();
            final orderStatus = controller.orderStatus.value
                .trim()
                .toLowerCase();
            final paymentText = controller.paymentDueDisplay
                .trim()
                .toLowerCase();
            final isVoid =
                orderStatus == 'void' ||
                orderStatus == 'rejected' ||
                orderStatus == 'cancelled';
            final isPaid =
                paymentStatus == 'paid' ||
                orderStatus == 'paid' ||
                paymentText == 'paid' ||
                (due <= 0 && (total > 0 || paid > 0));

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildRupeeText(
                        '₹${paid.toStringAsFixed(2)}  of  ₹${total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontFamily: 'Public Sans',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      if (isVoid)
                        const SizedBox.shrink()
                      else if (isPaid)
                        const Text(
                          'Paid',
                          style: TextStyle(
                            fontFamily: 'Public Sans',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF16A34A),
                          ),
                        )
                      else
                        _buildRupeeText(
                          'Due ₹${due.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontFamily: 'Public Sans',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFEA580C),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: const Color(0xFFEDF2F7),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF16A34A),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          LayoutBuilder(
            builder: (context, constraints) {
              final double tableWidth = constraints.maxWidth < 450
                  ? 450.0
                  : constraints.maxWidth;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: tableWidth,
                  child: Column(
                    children: [
                      // Table Header
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        color: Colors.white,
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Text(
                                'PLATFORM',
                                style: TextStyle(
                                  fontFamily: 'Public Sans',
                                  fontSize: Responsive.sp(context, 10.8),
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF2F2B3D),
                                  letterSpacing: 0,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'CREATED ON',
                                style: TextStyle(
                                  fontFamily: 'Public Sans',
                                  fontSize: Responsive.sp(context, 10.8),
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF2F2B3D),
                                  letterSpacing: 0,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                'PAYMENT ID',
                                style: TextStyle(
                                  fontFamily: 'Public Sans',
                                  fontSize: Responsive.sp(context, 10.8),
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF2F2B3D),
                                  letterSpacing: 0,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'RRN/UTR',
                                style: TextStyle(
                                  fontFamily: 'Public Sans',
                                  fontSize: Responsive.sp(context, 10.8),
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF2F2B3D),
                                  letterSpacing: 0,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'STATUS',
                                style: TextStyle(
                                  fontFamily: 'Public Sans',
                                  fontSize: Responsive.sp(context, 10.8),
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF2F2B3D),
                                  letterSpacing: 0,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'AMOUNT',
                                style: TextStyle(
                                  fontFamily: 'Public Sans',
                                  fontSize: Responsive.sp(context, 10.8),
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF2F2B3D),
                                  letterSpacing: 0,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                'RECEIPT',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Public Sans',
                                  fontSize: Responsive.sp(context, 10.8),
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF2F2B3D),
                                  letterSpacing: 0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      DottedLine(
                        direction: Axis.horizontal,
                        alignment: WrapAlignment.center,
                        lineLength: double.infinity,
                        lineThickness: 1.0,
                        dashLength: 4.0,
                        dashColor: Colors.grey.shade300,
                        dashGapLength: 2.0,
                        dashGapColor: Colors.transparent,
                      ),
                      // Table Rows
                      Obx(
                        () => controller.transactions.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text("No Transaction found!"),
                                ),
                              )
                            : Column(
                                children: controller.transactions.asMap().entries.map((
                                  entry,
                                ) {
                                  final index = entry.key;
                                  final tx = entry.value;
                                  final isLast =
                                      index ==
                                      controller.transactions.length - 1;

                                  return Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 14,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              flex: 2,
                                              child: Text(
                                                tx.issuedBy,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  color: Color(0xFF64748B),
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    (tx.createdOn
                                                                .trim()
                                                                .isEmpty ||
                                                            tx.createdOn
                                                                    .trim() ==
                                                                'null')
                                                        ? '-'
                                                        : controller.extractDateOnly(
                                                            controller
                                                                .formatDateOnly(
                                                                  tx.createdOn,
                                                                ),
                                                          ),
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      color: Color(0xFF64748B),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    (tx.createdOn
                                                                .trim()
                                                                .isEmpty ||
                                                            tx.createdOn
                                                                    .trim() ==
                                                                'null')
                                                        ? '-'
                                                        : controller.extractTimeOnly(
                                                            controller
                                                                .formatDateOnly(
                                                                  tx.createdOn,
                                                                ),
                                                          ),
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      color: Color(0xFF94A3B8),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Expanded(
                                              flex: 3,
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    tx.paymentId,
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      color: Color(0xFF64748B),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    tx.paymentMethod,
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      color: Color(0xFF94A3B8),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: Text(
                                                (tx.rrnUtr.trim().isEmpty ||
                                                        tx.rrnUtr.trim() ==
                                                            'null')
                                                    ? '-'
                                                    : tx.rrnUtr.trim(),
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  color: Color(0xFF64748B),
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: Align(
                                                alignment: Alignment.centerLeft,
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 4,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: const Color(
                                                      0xFFECFDF5,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          4,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    tx.status
                                                                .trim()
                                                                .toLowerCase() ==
                                                            'paid'
                                                        ? 'Paid'
                                                        : (tx.status
                                                                      .trim()
                                                                      .isEmpty ||
                                                                  tx.status
                                                                          .trim() ==
                                                                      'null'
                                                              ? '-'
                                                              : (tx.status
                                                                            .trim()
                                                                            .length ==
                                                                        1
                                                                    ? tx.status
                                                                          .trim()
                                                                          .toUpperCase()
                                                                    : tx.status
                                                                              .trim()[0]
                                                                              .toUpperCase() +
                                                                          tx.status.trim().substring(
                                                                            1,
                                                                          ))),
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Color(0xFF10B981),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: _buildRupeeText(
                                                tx.amount,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  color: Color(0xFF64748B),
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 1,
                                              child: Center(
                                                child: IconButton(
                                                  icon: const Icon(
                                                    Icons.download_outlined,
                                                    size: 18,
                                                    color: Color(0xFF64748B),
                                                  ),
                                                  onPressed: () => controller
                                                      .downloadReceipt(tx),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (!isLast)
                                        DottedLine(
                                          direction: Axis.horizontal,
                                          alignment: WrapAlignment.center,
                                          lineLength: double.infinity,
                                          lineThickness: 1.0,
                                          dashLength: 4.0,
                                          dashColor: Colors.grey.shade300,
                                          dashGapLength: 2.0,
                                          dashGapColor: Colors.transparent,
                                        ),
                                    ],
                                  );
                                }).toList(),
                              ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCoordinateTextField(
    BuildContext context, {
    required TextEditingController controller,
    required String hintText,
    ValueChanged<String>? onChanged,
    String? errorText,
  }) {
    final bool hasError = errorText != null && errorText.isNotEmpty;
    return SizedBox(
      width: 145,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 36,
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              maxLines: 1,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*')),
              ],
              textAlignVertical: TextAlignVertical.center,
              style: const TextStyle(
                fontFamily: 'Public Sans',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF64748B),
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: const TextStyle(
                  fontFamily: 'Public Sans',
                  fontSize: 12,
                  color: Color(0xFF94A3B8),
                ),
                filled: true,
                fillColor: Colors.white,
                constraints: const BoxConstraints.tightFor(height: 36),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 0,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide(
                    color: hasError
                        ? const Color(0xFFCF4340)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide(
                    color: hasError
                        ? const Color(0xFFCF4340)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(
                    color: Color(0xFFCF4340),
                    width: 1.2,
                  ),
                ),
              ),
            ),
          ),
          if (hasError) ...[
            const SizedBox(height: 4),
            Text(
              errorText,
              style: const TextStyle(
                fontFamily: 'Public Sans',
                fontSize: 10.5,
                color: Color(0xFFCF4340),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // 2. Order Items Card
  Widget _buildOrderItemsCard(
    BuildContext context,
    OrderDetailsController controller,
  ) {
    final borderColor = const Color(0xFFE2E8F0);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFE5E5E6),
            blurRadius: 6.0,
            spreadRadius: 2.2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  Text(
                    'Order Items',
                    style: TextStyle(
                      fontFamily: 'Public-Sans',
                      fontSize: Responsive.sp(context, 15),
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Obx(() {
                    if (controller.isLoading.value ||
                        controller.orderItems.isEmpty ||
                        !controller.isDraftOrPending ||
                        controller.isOrderAccepted.value) {
                      return const SizedBox.shrink();
                    }
                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.start,
                      children: [
                        _buildCoordinateTextField(
                          context,
                          controller: controller.latitudeController,
                          hintText: 'Latitude',
                          errorText: controller.latitudeError.value,
                          onChanged: (_) =>
                              controller.updateCoordinateValidity(),
                        ),
                        _buildCoordinateTextField(
                          context,
                          controller: controller.longitudeController,
                          hintText: 'Longitude',
                          errorText: controller.longitudeError.value,
                          onChanged: (_) =>
                              controller.updateCoordinateValidity(),
                        ),
                        _buildRejectAllButton(context, controller),
                        _buildAcceptAllButton(context, controller),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),
          LayoutBuilder(
            builder: (context, constraints) {
              final double tableWidth = constraints.maxWidth < 650
                  ? 650.0
                  : constraints.maxWidth;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: tableWidth,
                  child: Column(
                    children: [
                      // Header Row
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        color: Colors.white,
                        child: Row(
                          children: [
                            Expanded(
                              flex: 1,
                              child: Text(
                                'SL',
                                style: TextStyle(
                                  fontFamily: 'Public Sans',
                                  fontSize: Responsive.sp(context, 10.8),
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF64748B),
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'SKU',
                                style: TextStyle(
                                  fontFamily: 'Public Sans',
                                  fontSize: Responsive.sp(context, 10.8),
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF64748B),
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 5,
                              child: Text(
                                'PRODUCT',
                                style: TextStyle(
                                  fontFamily: 'Public Sans',
                                  fontSize: Responsive.sp(context, 10.8),
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF64748B),
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'PRICE',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Public Sans',
                                  fontSize: Responsive.sp(context, 10.8),
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF64748B),
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'QTY',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Public Sans',
                                  fontSize: Responsive.sp(context, 10.8),
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF64748B),
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'TOTAL',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Public Sans',
                                  fontSize: Responsive.sp(context, 10.8),
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF64748B),
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'ACTION',
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  fontFamily: 'Public Sans',
                                  fontSize: Responsive.sp(context, 10.8),
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF64748B),
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: Color(0xFFE2E8F0),
                      ),
                      // Product Rows
                      Obx(
                        () => controller.orderItems.isEmpty
                            ? const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text("No orders found!"),
                                ),
                              )
                            : Column(
                                children: [
                                  ...controller.orderItems.asMap().entries.map((
                                    entry,
                                  ) {
                                    final index = entry.key;
                                    final item = entry.value;

                                    return Column(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 20,
                                            vertical: 14,
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                flex: 1,
                                                child: Text(
                                                  '${(index + 1).toString()}.',
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    fontFamily: 'Public Sans',
                                                    fontWeight: FontWeight.w500,
                                                    color: Color(0xFF64748B),
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 2,
                                                child: Text(
                                                  (item.sku.trim().isEmpty ||
                                                          item.sku.trim() ==
                                                              'null')
                                                      ? '-'
                                                      : item.sku,
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    fontFamily: 'Public Sans',
                                                    fontWeight: FontWeight.w500,
                                                    color: Color(0xFF64748B),
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 5,
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    RichText(
                                                      text: TextSpan(
                                                        children: [
                                                          TextSpan(
                                                            text:
                                                                (item.name
                                                                        .trim()
                                                                        .isEmpty ||
                                                                    item.name
                                                                            .trim() ==
                                                                        'null')
                                                                ? '-'
                                                                : item.name,
                                                            style: const TextStyle(
                                                              fontSize: 13,
                                                              fontFamily:
                                                                  'Public Sans',
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              color: Color(
                                                                0xFF475569,
                                                              ),
                                                            ),
                                                          ),
                                                          if (item.itemType
                                                                  .trim()
                                                                  .isNotEmpty &&
                                                              item.itemType
                                                                      .trim() !=
                                                                  'null' &&
                                                              item.itemType
                                                                      .trim() !=
                                                                  '-')
                                                            TextSpan(
                                                              text:
                                                                  '  ${item.itemType}',
                                                              style: const TextStyle(
                                                                fontSize: 12,
                                                                fontFamily:
                                                                    'Public Sans',
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                color: ColorManager
                                                                    .secondary,
                                                              ),
                                                            ),
                                                          if (item.description
                                                                  .trim()
                                                                  .isNotEmpty &&
                                                              item.description
                                                                      .trim() !=
                                                                  'null' &&
                                                              item.description
                                                                      .trim() !=
                                                                  '-') ...[
                                                            const TextSpan(
                                                              text: ' ',
                                                            ),
                                                            TextSpan(
                                                              text: item
                                                                  .description,
                                                              style: const TextStyle(
                                                                fontFamily:
                                                                    'Public Sans',
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                                color: Color(
                                                                  0xFF94A3B8,
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Expanded(
                                                flex: 2,
                                                child: _buildRupeeText(
                                                  item.price.replaceAll(
                                                    '₹ ',
                                                    '₹',
                                                  ),
                                                  textAlign: TextAlign.center,
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w500,
                                                    color: Color(0xFF64748B),
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 2,
                                                child: Center(
                                                  child: Container(
                                                    width: 68,
                                                    height: 30,
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 8,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                      border: Border.all(
                                                        color: const Color(
                                                          0xFFCBD5E1,
                                                        ),
                                                      ),
                                                    ),
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Expanded(
                                                          child: TextField(
                                                            controller: item
                                                                .qtyController,
                                                            keyboardType:
                                                                TextInputType
                                                                    .number,
                                                            inputFormatters: [
                                                              FilteringTextInputFormatter
                                                                  .digitsOnly,
                                                            ],
                                                            onChanged: (val) {
                                                              // controller
                                                              //     .updateItemQty(
                                                              //       index,
                                                              //       val,
                                                              //     );
                                                            },
                                                            style: const TextStyle(
                                                              fontFamily:
                                                                  'Public Sans',
                                                              fontSize: 13,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              color: Color(
                                                                0xFF64748B,
                                                              ),
                                                            ),
                                                            decoration:
                                                                const InputDecoration(
                                                                  isDense: true,
                                                                  contentPadding:
                                                                      EdgeInsets
                                                                          .zero,
                                                                  border:
                                                                      InputBorder
                                                                          .none,
                                                                ),
                                                            readOnly: true,
                                                          ),
                                                        ),
                                                        Column(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          children: [
                                                            InkWell(
                                                              onTap: () {
                                                                // controller
                                                                //     .incrementItemQty(
                                                                //       index,
                                                                //     );
                                                              },
                                                              child: const Icon(
                                                                Icons
                                                                    .keyboard_arrow_up_rounded,
                                                                size: 13,
                                                                color: Color(
                                                                  0xFF64748B,
                                                                ),
                                                              ),
                                                            ),
                                                            InkWell(
                                                              onTap: () {
                                                                // controller
                                                                //     .decrementItemQty(
                                                                //       index,
                                                                //     );
                                                              },
                                                              child: const Icon(
                                                                Icons
                                                                    .keyboard_arrow_down_rounded,
                                                                size: 13,
                                                                color: Color(
                                                                  0xFF64748B,
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 2,
                                                child: Obx(
                                                  () => _buildRupeeText(
                                                    (item.total.value.contains(
                                                              '₹',
                                                            )
                                                            ? item.total.value
                                                            : '₹${item.total.value}')
                                                        .replaceAll('₹ ', '₹'),
                                                    textAlign: TextAlign.center,
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: Color(0xFF64748B),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 2,
                                                child: Obx(() {
                                                  final currentStatus =
                                                      controller
                                                          .orderStatus
                                                          .value
                                                          .trim()
                                                          .toLowerCase();
                                                  final isVoidOrRejected =
                                                      currentStatus == 'void' ||
                                                      currentStatus ==
                                                          'rejected' ||
                                                      currentStatus ==
                                                          'cancelled';

                                                  final isAccepted =
                                                      !isVoidOrRejected &&
                                                      (item.isAccepted.value ||
                                                          controller
                                                              .isOrderAccepted
                                                              .value ||
                                                          controller
                                                              .isAcceptingOrder
                                                              .value);
                                                  final isRejected =
                                                      isVoidOrRejected ||
                                                      item.isRejected.value ||
                                                      controller
                                                          .isRejectingOrder
                                                          .value;

                                                  if (isAccepted) {
                                                    return Align(
                                                      alignment:
                                                          Alignment.centerRight,
                                                      child: Tooltip(
                                                        message: 'Accepted',
                                                        child: Container(
                                                          width: 22,
                                                          height: 22,
                                                          decoration: BoxDecoration(
                                                            shape:
                                                                BoxShape.circle,
                                                            color: Colors
                                                                .transparent,
                                                            border: Border.all(
                                                              color:
                                                                  const Color(
                                                                    0xFF16A34A,
                                                                  ),
                                                              width: 1.3,
                                                            ),
                                                          ),
                                                          child: const Center(
                                                            child: Icon(
                                                              Icons
                                                                  .check_rounded,
                                                              size: 14,
                                                              color: Color(
                                                                0xFF16A34A,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  }

                                                  if (isRejected) {
                                                    return Align(
                                                      alignment:
                                                          Alignment.centerRight,
                                                      child: Tooltip(
                                                        message: 'Rejected',
                                                        child: Container(
                                                          width: 22,
                                                          height: 22,
                                                          decoration: BoxDecoration(
                                                            shape:
                                                                BoxShape.circle,
                                                            color: Colors
                                                                .transparent,
                                                            border: Border.all(
                                                              color:
                                                                  const Color(
                                                                    0xFFEF4444,
                                                                  ),
                                                              width: 1.3,
                                                            ),
                                                          ),
                                                          child: const Center(
                                                            child: Icon(
                                                              Icons
                                                                  .close_rounded,
                                                              size: 14,
                                                              color: Color(
                                                                0xFFEF4444,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  }

                                                  return Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.end,
                                                    children: [
                                                      // Accept Action Button (Disabled look)
                                                      Tooltip(
                                                        message: 'Accept Item',
                                                        child: Container(
                                                          width: 22,
                                                          height: 22,
                                                          decoration: BoxDecoration(
                                                            shape:
                                                                BoxShape.circle,
                                                            color: Colors
                                                                .transparent,
                                                            border: Border.all(
                                                              color:
                                                                  const Color(
                                                                    0xFF94A3B8,
                                                                  ),
                                                              width: 1.3,
                                                            ),
                                                          ),
                                                          child: Center(
                                                            child: Icon(
                                                              Icons
                                                                  .check_rounded,
                                                              size: 14,
                                                              color:
                                                                  const Color(
                                                                    0xFF94A3B8,
                                                                  ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(width: 12),
                                                      // Reject Action Button
                                                      Tooltip(
                                                        message: 'Reject Item',
                                                        child: InkWell(
                                                          onTap: () {
                                                            // controller
                                                            //     .toggleRejectItem(
                                                            //       index,
                                                            //     );
                                                          },
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                20,
                                                              ),
                                                          child: Container(
                                                            width: 22,
                                                            height: 22,
                                                            decoration: BoxDecoration(
                                                              shape: BoxShape
                                                                  .circle,
                                                              color: Colors
                                                                  .transparent,
                                                              border: Border.all(
                                                                color:
                                                                    const Color(
                                                                      0xFF94A3B8,
                                                                    ),
                                                                width: 1.3,
                                                              ),
                                                            ),
                                                            child: Center(
                                                              child: Icon(
                                                                Icons
                                                                    .close_rounded,
                                                                size: 14,
                                                                color:
                                                                    const Color(
                                                                      0xFF94A3B8,
                                                                    ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  );
                                                }),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Divider(
                                          height: 1,
                                          thickness: 1,
                                          color: Color(0xFFE2E8F0),
                                        ),
                                      ],
                                    );
                                  }),
                                  // Summary Footer Row
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 14,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        RichText(
                                          text: TextSpan(
                                            style: const TextStyle(
                                              fontFamily: 'Public Sans',
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: Color(0xFF1E293B),
                                            ),
                                            children: [
                                              const TextSpan(
                                                text: 'Accepted ',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF0F172A),
                                                ),
                                              ),
                                              TextSpan(
                                                text:
                                                    '${controller.totalAcceptedItems} · ',
                                              ),
                                              const TextSpan(
                                                text: '₹',
                                                style: TextStyle(
                                                  fontFamily: 'Inter',
                                                ),
                                              ),
                                              TextSpan(
                                                text: controller
                                                    .acceptedOrderAmount
                                                    .replaceAll('₹', ''),
                                              ),
                                            ],
                                          ),
                                        ),
                                        RichText(
                                          text: TextSpan(
                                            style: const TextStyle(
                                              fontFamily: 'Public Sans',
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: Color(0xFF1E293B),
                                            ),
                                            children: [
                                              const TextSpan(
                                                text: 'Rejected ',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF0F172A),
                                                ),
                                              ),
                                              TextSpan(
                                                text:
                                                    '${controller.totalRejectedItems} · ',
                                              ),
                                              const TextSpan(
                                                text: '₹',
                                                style: TextStyle(
                                                  fontFamily: 'Inter',
                                                ),
                                              ),
                                              TextSpan(
                                                text: controller
                                                    .totalDeclinedAmount
                                                    .replaceAll('₹', ''),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // 3. Shipping Activity Card
  Widget _buildShippingActivityCard(
    BuildContext context,
    OrderDetailsController controller,
  ) {
    final borderColor = const Color(0xFFE2E8F0);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFE5E5E6),
            blurRadius: 6.0,
            spreadRadius: 2.2,
          ),
        ],
      ),
      child: Obx(() {
        if (!controller.shouldShowShippingActivity) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                child: Text(
                  'Shipping Activity',
                  style: TextStyle(
                    fontFamily: 'Public-Sans',
                    fontSize: Responsive.sp(context, 15),
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ),
              const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 40,
                  horizontal: 20,
                ),
                alignment: Alignment.center,
                child: Text(
                  'No shipping activity found',
                  style: TextStyle(
                    fontFamily: 'Public-Sans',
                    fontSize: Responsive.sp(context, 13),
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Header & Shipment Row
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
              child: Obx(() {
                final step = controller.currentShippingStep.value;
                final assigned = controller.assignedDriverName.value.isNotEmpty;

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Shipment',
                          style: TextStyle(
                            fontFamily: 'Public-Sans',
                            fontSize: Responsive.sp(context, 15),
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: step == 5
                                ? const Color(0xFFE6F4EA)
                                : (step > 0
                                      ? const Color(0xFFDBEAFE)
                                      : const Color(0xFFEDF2F7)),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            step > 0
                                ? controller.shippingSteps[step]
                                : 'Not Assigned',
                            style: TextStyle(
                              fontFamily: 'Public-Sans',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: step == 5
                                  ? const Color(0xFF15803D)
                                  : (step > 0
                                        ? const Color(0xFF1D4ED8)
                                        : const Color(0xFF475569)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (step == 5) ...[
                          InkWell(
                            onTap: () {},
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              height: 34,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: const Text(
                                'Download POD',
                                style: TextStyle(
                                  fontFamily: 'Public-Sans',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () {},
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              height: 34,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: const Text(
                                'Print Delivery Challan',
                                style: TextStyle(
                                  fontFamily: 'Public-Sans',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ),
                          ),
                        ] else ...[
                          // Refresh Button (on left side)
                          Tooltip(
                            message: 'Refresh Order Details',
                            child: InkWell(
                              onTap: controller.isRefreshingPage.value
                                  ? null
                                  : () => controller.refreshOrderDetails(),
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                height: 34,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    controller.isRefreshingPage.value
                                        ? const SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    Color(0xFFCF4340),
                                                  ),
                                            ),
                                          )
                                        : const Icon(
                                            Icons.refresh_rounded,
                                            size: 16,
                                            color: Color(0xFF475569),
                                          ),
                                    const SizedBox(width: 6),
                                    const Text(
                                      'Refresh',
                                      style: TextStyle(
                                        fontFamily: 'Public-Sans',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF475569),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (step >= 1 && step <= 4) ...[
                            const SizedBox(width: 8),
                            InkWell(
                              onTap:
                                  (controller.isMarkingInTransit.value ||
                                      controller
                                          .isMarkingOutForDelivery
                                          .value ||
                                      controller.isMarkingDelivered.value)
                                  ? null
                                  : () {
                                      if (step == 2) {
                                        controller.markAsInTransit();
                                      } else if (step == 3) {
                                        controller.markAsOutForDelivery();
                                      } else if (step == 4) {
                                        controller.markAsDelivered();
                                      } else {
                                        controller.setShippingStep(step + 1);
                                      }
                                    },
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                height: 34,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color:
                                      (controller.isMarkingDelivered.value &&
                                              step == 4) ||
                                          (controller
                                                  .isMarkingOutForDelivery
                                                  .value &&
                                              step == 3) ||
                                          (controller
                                                  .isMarkingInTransit
                                                  .value &&
                                              step == 2)
                                      ? const Color(0xFFCF4340).withOpacity(0.7)
                                      : const Color(0xFFCF4340),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child:
                                    (controller.isMarkingDelivered.value &&
                                        step == 4)
                                    ? const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Delivering...',
                                            style: TextStyle(
                                              fontFamily: 'Public-Sans',
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      )
                                    : ((controller
                                                  .isMarkingOutForDelivery
                                                  .value &&
                                              step == 3) ||
                                          (controller
                                                  .isMarkingInTransit
                                                  .value &&
                                              step == 2))
                                    ? const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Updating...',
                                            style: TextStyle(
                                              fontFamily: 'Public-Sans',
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      )
                                    : Text(
                                        step == 1
                                            ? 'Mark as Picked Up'
                                            : step == 2
                                            ? 'Mark as In Transit'
                                            : step == 3
                                            ? 'Mark as Out for Delivery'
                                            : 'Mark as Delivered',
                                        style: const TextStyle(
                                          fontFamily: 'Public-Sans',
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ],
                );
              }),
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),

            // 7-Step Horizontal Stepper
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 20, 12, 22),
              child: Obx(() {
                final activeStep = controller.currentShippingStep.value;
                final steps = controller.shippingSteps;
                final isAllDelivered = activeStep == steps.length - 1;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(steps.length, (index) {
                    final isCompleted = isAllDelivered || index < activeStep;
                    final isActive = !isAllDelivered && index == activeStep;
                    final isFirst = index == 0;
                    final isLast = index == steps.length - 1;

                    return Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: 20,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 2,
                                    color: isFirst
                                        ? Colors.transparent
                                        : (index <= activeStep
                                              ? const Color(0xFF16A34A)
                                              : const Color(0xFFE2E8F0)),
                                  ),
                                ),
                                isActive
                                    ? Container(
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white,
                                          border: Border.all(
                                            color: const Color(0xFF16A34A),
                                            width: 4.5,
                                          ),
                                        ),
                                      )
                                    : Container(
                                        width: 14,
                                        height: 14,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: isCompleted
                                              ? const Color(0xFF16A34A)
                                              : const Color(0xFFCBD5E1),
                                        ),
                                      ),
                                Expanded(
                                  child: Container(
                                    height: 2,
                                    color: isLast
                                        ? Colors.transparent
                                        : (index < activeStep
                                              ? const Color(0xFF16A34A)
                                              : const Color(0xFFE2E8F0)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Text(
                              steps[index],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Public-Sans',
                                fontSize: 12,
                                fontWeight: isActive
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isActive
                                    ? const Color(0xFF1E293B)
                                    : const Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                );
              }),
            ),

            // Body Section: Accepted vs Driver Assigned/In Transit/Delivered Mode
            Obx(() {
              if (controller.currentShippingStep.value >= 1) {
                return _buildInTransitShippingContent(context, controller);
              }
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontFamily: 'Public-Sans',
                          fontSize: 13,
                          color: Color(0xFF1E293B),
                        ),
                        children: [
                          TextSpan(
                            text: 'Assign a driver',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(
                            text:
                                ' · The order is sent to the Driver App instantly',
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Search & Filter Bar
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Container(
                            height: 38,
                            alignment: Alignment.centerLeft,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: TextField(
                              onChanged: (value) =>
                                  controller.driverSearchQuery.value = value,
                              style: const TextStyle(
                                fontFamily: 'Public-Sans',
                                fontSize: 12.5,
                                color: Color(0xFF1E293B),
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Search driver by name or phone',
                                hintStyle: TextStyle(
                                  fontFamily: 'Public-Sans',
                                  fontSize: 12.5,
                                  color: Color(0xFFCBD5E1),
                                ),
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 9,
                                ),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Obx(() {
                          final statuses = controller.availableDriverStatuses;
                          if (statuses.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          final currentValue =
                              statuses.contains(
                                controller.selectedDriverAvailability.value,
                              )
                              ? controller.selectedDriverAvailability.value
                              : statuses.first;

                          return Container(
                            height: 38,
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: currentValue,
                                isDense: true,
                                dropdownColor: Colors.white,
                                icon: const Padding(
                                  padding: EdgeInsets.only(left: 4),
                                  child: Icon(
                                    Icons.arrow_drop_down,
                                    size: 18,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                                style: const TextStyle(
                                  fontFamily: 'Public-Sans',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF1E293B),
                                ),
                                items: statuses
                                    .map(
                                      (s) => DropdownMenuItem<String>(
                                        value: s,
                                        child: Text(s),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    controller
                                            .selectedDriverAvailability
                                            .value =
                                        val;
                                  }
                                },
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Driver List (Scrollable)
                    Obx(() {
                      final driverList = controller.filteredDrivers;
                      final assignedName = controller.assignedDriverName.value;

                      if (driverList.isEmpty) {
                        if (controller.isLoadingDrivers.value) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Color(0xFFCF4340),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: Text(
                              'No matching drivers found',
                              style: TextStyle(
                                fontFamily: 'Public-Sans',
                                fontSize: 12.5,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                          ),
                        );
                      }

                      return ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 195),
                        child: ScrollbarTheme(
                          data: ScrollbarThemeData(
                            thickness: WidgetStateProperty.all(3),
                          ),
                          child: Scrollbar(
                            controller: controller.driverScrollController,
                            thumbVisibility: true,
                            thickness: 3,
                            radius: const Radius.circular(4),
                            child: SingleChildScrollView(
                              controller: controller.driverScrollController,
                              padding: const EdgeInsets.only(right: 12),
                              child: Column(
                                children: List.generate(driverList.length, (
                                  index,
                                ) {
                                  final driver = driverList[index];
                                  final isOnline = driver.status == 'Online';
                                  final isLast = index == driverList.length - 1;

                                  return Column(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 38,
                                              height: 38,
                                              alignment: Alignment.center,
                                              decoration: const BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Color(0xFFEDF2F7),
                                              ),
                                              child: Text(
                                                driver.initials,
                                                style: const TextStyle(
                                                  fontFamily: 'Public-Sans',
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF1E293B),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    _formatTitleCase(
                                                      driver.name,
                                                    ),
                                                    style: const TextStyle(
                                                      fontFamily: 'Public-Sans',
                                                      fontSize: 13.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Color(0xFF1E293B),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    driver.vehicle.isNotEmpty
                                                        ? '${driver.vehicle} · ${driver.activeOrders} ${driver.activeOrders == 1 ? "Active Order" : "Active Orders"}'
                                                        : '${driver.activeOrders} ${driver.activeOrders == 1 ? "Active Order" : "Active Orders"}',
                                                    style: const TextStyle(
                                                      fontFamily: 'Public-Sans',
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      color: Color(0xFF64748B),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: isOnline
                                                    ? const Color(0xFFE6F4EA)
                                                    : const Color(0xFFFEF3C7),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                driver.status,
                                                style: TextStyle(
                                                  fontFamily: 'Public-Sans',
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w500,
                                                  color: isOnline
                                                      ? const Color(0xFF15803D)
                                                      : const Color(0xFFB45309),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Obx(() {
                                              final driverId = controller
                                                  .getDriverIdentifier(driver);
                                              final isAnyAssigning = controller
                                                  .isAssigningDriver
                                                  .value;
                                              final isAssigningThis =
                                                  isAnyAssigning &&
                                                  controller
                                                          .assigningDriverUserKey
                                                          .value ==
                                                      (driver.driverUserKey ??
                                                          driver.driverKey ??
                                                          driver.name);
                                              final isOtherAssigning =
                                                  isAnyAssigning &&
                                                  !isAssigningThis;
                                              final isCheckingThis =
                                                  controller
                                                      .driverIsCheckingStatus[driverId] ==
                                                  true;
                                              final hasAcceptedThis =
                                                  controller
                                                      .driverHasAccepted[driverId] ==
                                                  true;
                                              final clickCount =
                                                  controller
                                                      .driverAssignClickCount[driverId] ??
                                                  0;
                                              final cooldown =
                                                  controller
                                                      .driverAssignCooldown[driverId] ??
                                                  0;
                                              final isMaxReached =
                                                  clickCount >= 3;

                                              Color bgColor;
                                              Color borderColor;
                                              Color textColor;
                                              Widget content;

                                              if (isAssigningThis) {
                                                bgColor = const Color(
                                                  0xFFFEE2E2,
                                                );
                                                borderColor = const Color(
                                                  0xFFCF4340,
                                                );
                                                content = const Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  children: [
                                                    SizedBox(
                                                      width: 13,
                                                      height: 13,
                                                      child: CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        valueColor:
                                                            AlwaysStoppedAnimation<
                                                              Color
                                                            >(
                                                              Color(0xFFCF4340),
                                                            ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 6),
                                                    Text(
                                                      'Assigning...',
                                                      style: TextStyle(
                                                        fontFamily:
                                                            'Public-Sans',
                                                        fontSize: 11.5,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: Color(
                                                          0xFFCF4340,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              } else if (isCheckingThis) {
                                                bgColor = const Color(
                                                  0xFFFEF3C7,
                                                );
                                                borderColor = const Color(
                                                  0xFFFCD34D,
                                                );
                                                content = const Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  children: [
                                                    SizedBox(
                                                      width: 13,
                                                      height: 13,
                                                      child: CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        valueColor:
                                                            AlwaysStoppedAnimation<
                                                              Color
                                                            >(
                                                              Color(0xFFD97706),
                                                            ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 6),
                                                    Text(
                                                      'Checking...',
                                                      style: TextStyle(
                                                        fontFamily:
                                                            'Public-Sans',
                                                        fontSize: 11.5,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: Color(
                                                          0xFFB45309,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              } else if (hasAcceptedThis) {
                                                bgColor = const Color(
                                                  0xFFDCFCE7,
                                                );
                                                borderColor = const Color(
                                                  0xFF86EFAC,
                                                );
                                                textColor = const Color(
                                                  0xFF15803D,
                                                );
                                                content = Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  children: [
                                                    const Icon(
                                                      Icons
                                                          .check_circle_rounded,
                                                      size: 13,
                                                      color: Color(0xFF15803D),
                                                    ),
                                                    const SizedBox(width: 5),
                                                    Text(
                                                      'Accepted',
                                                      style: TextStyle(
                                                        fontFamily:
                                                            'Public-Sans',
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: textColor,
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              } else if (isOtherAssigning) {
                                                bgColor = const Color(
                                                  0xFFF1F5F9,
                                                );
                                                borderColor = const Color(
                                                  0xFFE2E8F0,
                                                );
                                                textColor = const Color(
                                                  0xFF94A3B8,
                                                );
                                                content = Text(
                                                  'Assign',
                                                  style: TextStyle(
                                                    fontFamily: 'Public-Sans',
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w500,
                                                    color: textColor,
                                                  ),
                                                );
                                              } else if (cooldown > 0) {
                                                bgColor = const Color(
                                                  0xFFF8FAFC,
                                                );
                                                borderColor = const Color(
                                                  0xFFCBD5E1,
                                                );
                                                textColor = const Color(
                                                  0xFF64748B,
                                                );
                                                content = Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  children: [
                                                    const Icon(
                                                      Icons.access_time_rounded,
                                                      size: 13,
                                                      color: Color(0xFF64748B),
                                                    ),
                                                    const SizedBox(width: 5),
                                                    Text(
                                                      'Wait ${cooldown}s',
                                                      style: TextStyle(
                                                        fontFamily:
                                                            'Public-Sans',
                                                        fontSize: 11.5,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: textColor,
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              } else if (isMaxReached) {
                                                bgColor = const Color(
                                                  0xFFFEF2F2,
                                                );
                                                borderColor = const Color(
                                                  0xFFFECACA,
                                                );
                                                textColor = const Color(
                                                  0xFFDC2626,
                                                );
                                                content = Text(
                                                  'Assign',
                                                  style: TextStyle(
                                                    fontFamily: 'Public-Sans',
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w500,
                                                    color: textColor,
                                                  ),
                                                );
                                              } else {
                                                bgColor = Colors.white;
                                                borderColor = const Color(
                                                  0xFFE2E8F0,
                                                );
                                                textColor = const Color(
                                                  0xFF1E293B,
                                                );
                                                content = Text(
                                                  'Assign',
                                                  style: TextStyle(
                                                    fontFamily: 'Public-Sans',
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w500,
                                                    color: textColor,
                                                  ),
                                                );
                                              }

                                              final bool isActionDisabled =
                                                  isOtherAssigning ||
                                                  controller
                                                      .isAssigningDriver
                                                      .value ||
                                                  isCheckingThis ||
                                                  cooldown > 0 ||
                                                  hasAcceptedThis;

                                              final String tooltipMessage =
                                                  isOtherAssigning
                                                  ? 'Assignment in progress for another driver'
                                                  : (isMaxReached
                                                        ? 'Please choose another driver'
                                                        : (hasAcceptedThis
                                                              ? 'Driver accepted order'
                                                              : (isCheckingThis
                                                                    ? 'Checking driver acceptance...'
                                                                    : (cooldown >
                                                                              0
                                                                          ? 'Please wait ${cooldown}s before assigning again'
                                                                          : ''))));

                                              return Tooltip(
                                                message: tooltipMessage,
                                                child: InkWell(
                                                  mouseCursor: isActionDisabled
                                                      ? (isOtherAssigning
                                                            ? SystemMouseCursors
                                                                  .forbidden
                                                            : SystemMouseCursors
                                                                  .basic)
                                                      : SystemMouseCursors
                                                            .click,
                                                  onTap: isActionDisabled
                                                      ? null
                                                      : () => controller
                                                            .assignDriver(
                                                              driver,
                                                            ),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                  child: Container(
                                                    height: 32,
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 14,
                                                        ),
                                                    alignment: Alignment.center,
                                                    decoration: BoxDecoration(
                                                      color: bgColor,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                      border: Border.all(
                                                        color: borderColor,
                                                      ),
                                                    ),
                                                    child: content,
                                                  ),
                                                ),
                                              );
                                            }),
                                          ],
                                        ),
                                      ),
                                      if (!isLast)
                                        const Divider(
                                          height: 1,
                                          thickness: 1,
                                          color: Color(0xFFF1F5F9),
                                        ),
                                    ],
                                  );
                                }),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 12),
                  ],
                ),
              );
            }),
          ],
        );
      }),
    );
  }

  Widget _buildDeliveredShippingContent(
    BuildContext context,
    OrderDetailsController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Proof of delivery header
              Row(
                children: [
                  const Text(
                    'Proof of delivery',
                    style: TextStyle(
                      fontFamily: 'Public-Sans',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6F4EA),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Verified',
                      style: TextStyle(
                        fontFamily: 'Public-Sans',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF15803D),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Photo, Signature & Details Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 116,
                    height: 88,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDF2F7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Delivery photo',
                      style: TextStyle(
                        fontFamily: 'Public-Sans',
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 116,
                    height: 88,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDF2F7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Signature',
                      style: TextStyle(
                        fontFamily: 'Public-Sans',
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              fontFamily: 'Public-Sans',
                              fontSize: 12.5,
                            ),
                            children: [
                              const TextSpan(
                                text: 'Received by  ',
                                style: TextStyle(color: Color(0xFF64748B)),
                              ),
                              TextSpan(
                                text: controller.customer.value.isNotEmpty
                                    ? controller.customer.value
                                    : (controller.shippingName.value.isNotEmpty
                                          ? controller.shippingName.value
                                          : 'Christian Teigland'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              fontFamily: 'Public-Sans',
                              fontSize: 12.5,
                            ),
                            children: [
                              const TextSpan(
                                text: 'Delivered  ',
                                style: TextStyle(color: Color(0xFF64748B)),
                              ),
                              TextSpan(
                                text: controller.deliveredTime.value.isNotEmpty
                                    ? controller.deliveredTime.value
                                    : 'Tue, 11:29 AM',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        RichText(
                          text: const TextSpan(
                            style: TextStyle(
                              fontFamily: 'Public-Sans',
                              fontSize: 12.5,
                            ),
                            children: [
                              TextSpan(
                                text: 'OTP  ',
                                style: TextStyle(color: Color(0xFF64748B)),
                              ),
                              TextSpan(
                                text: 'Verified',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              TextSpan(
                                text: '  · Location  ',
                                style: TextStyle(color: Color(0xFF64748B)),
                              ),
                              TextSpan(
                                text: 'Matched to address',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              fontFamily: 'Public-Sans',
                              fontSize: 12.5,
                            ),
                            children: [
                              const TextSpan(
                                text: 'Driver  ',
                                style: TextStyle(color: Color(0xFF64748B)),
                              ),
                              TextSpan(
                                text:
                                    controller
                                        .assignedDriverName
                                        .value
                                        .isNotEmpty
                                    ? controller.assignedDriverName.value
                                    : 'Jhon Doe',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              TextSpan(
                                text: '  · Duration  ',
                                style: TextStyle(color: Color(0xFF64748B)),
                              ),
                              TextSpan(
                                text: '2 h 49 min',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Customer note: [Driver remarks from app]',
                style: TextStyle(
                  fontFamily: 'Public-Sans',
                  fontSize: 12.5,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
        const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 16, 0, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Status reference (Driver App sync)',
                style: TextStyle(
                  fontFamily: 'Public-Sans',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildStatusRefPill(
                    'Accepted · Admin',
                    const Color(0xFFEDF2F7),
                    const Color(0xFF475569),
                  ),
                  _buildStatusRefPill(
                    'Driver assigned · Admin',
                    const Color(0xFFDBEAFE),
                    const Color(0xFF1D4ED8),
                  ),
                  _buildStatusRefPill(
                    'Picked up · Driver',
                    const Color(0xFFDBEAFE),
                    const Color(0xFF1D4ED8),
                  ),
                  _buildStatusRefPill(
                    'In transit · Driver',
                    const Color(0xFFDBEAFE),
                    const Color(0xFF1D4ED8),
                  ),
                  _buildStatusRefPill(
                    'Out for delivery · Driver',
                    const Color(0xFFDBEAFE),
                    const Color(0xFF1D4ED8),
                  ),
                  _buildStatusRefPill(
                    'Delivered · Driver (POD)',
                    const Color(0xFFE6F4EA),
                    const Color(0xFF15803D),
                  ),
                  _buildStatusRefPill(
                    'Rescheduled · Admin / Driver',
                    const Color(0xFFFEF3C7),
                    const Color(0xFFB45309),
                  ),
                  _buildStatusRefPill(
                    'Delivery failed · Driver (reason)',
                    const Color(0xFFFEE2E2),
                    const Color(0xFFB91C1C),
                  ),
                  _buildStatusRefPill(
                    'Returned · Admin',
                    const Color(0xFFFEE2E2),
                    const Color(0xFFB91C1C),
                  ),
                  _buildStatusRefPill(
                    'Cancelled · Admin',
                    const Color(0xFFFEE2E2),
                    const Color(0xFFB91C1C),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusRefPill(String label, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Public-Sans',
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildInTransitShippingContent(
    BuildContext context,
    OrderDetailsController controller,
  ) {
    return Obx(() {
      final driverName = controller.assignedDriverName.value.isNotEmpty
          ? controller.assignedDriverName.value
          : 'Driver';
      final driverPhone = controller.assignedDriverPhone.value.isNotEmpty
          ? controller.assignedDriverPhone.value
          : '';
      final driverVehicle = controller.assignedDriverVehicle.value.isNotEmpty
          ? controller.assignedDriverVehicle.value
          : '';
      final initials = driverName.trim().isNotEmpty
          ? driverName
                .trim()
                .split(' ')
                .where((w) => w.isNotEmpty)
                .map((w) => w[0].toUpperCase())
                .take(2)
                .join()
          : 'D';
      final deliverToName = controller.shippingName.value.isNotEmpty
          ? controller.shippingName.value
          : (controller.customer.value.isNotEmpty
                ? controller.customer.value
                : 'Customer');
      final receiverName = controller.customer.value.isNotEmpty
          ? controller.customer.value
          : (controller.shippingName.value.isNotEmpty
                ? controller.shippingName.value
                : 'Customer');
      final step = controller.currentShippingStep.value;

      final activities = <Map<String, String>>[];

      if (controller.shippingActivities.isNotEmpty) {
        for (final act in controller.shippingActivities) {
          String time = act.timestamp;
          String title = act.title;
          final titleLower = act.title.toLowerCase();
          final isDeliveredAct =
              (titleLower == 'delivered' ||
                  (titleLower.contains('deliver') &&
                      !titleLower.contains('out'))) ||
              titleLower.contains('received');

          // If this is a delivered activity and step < 5 (not marked as delivered yet), do NOT display it
          if (isDeliveredAct && step < 5) {
            continue;
          }

          if (titleLower.contains('out') &&
              controller.outForDeliveryTime.value.isNotEmpty) {
            time = controller.outForDeliveryTime.value;
          } else if (titleLower.contains('transit') &&
              controller.inTransitTime.value.isNotEmpty) {
            time = controller.inTransitTime.value;
          } else if (titleLower.contains('pick') &&
              controller.pickedUpTime.value.isNotEmpty) {
            time = controller.pickedUpTime.value;
          } else if (isDeliveredAct &&
              controller.deliveredTime.value.isNotEmpty) {
            time = controller.deliveredTime.value;
          }

          if (isDeliveredAct && step >= 5) {
            title = 'Received by $receiverName';
          }

          activities.add({
            'time': time,
            'title': title,
            'subtitle': act.description.isNotEmpty
                ? act.description
                : (isDeliveredAct ? 'Driver App · Delivered' : ''),
          });
        }
      } else {
        if (step >= 1) {
          activities.add({
            'time': 'Today',
            'title': 'Driver assigned: $driverName',
            'subtitle': 'Assigned by Admin · Admin',
          });
        }
      }

      final hasPickup = activities.any((a) {
        final t = (a['title'] ?? '').toLowerCase();
        final s = (a['subtitle'] ?? '').toLowerCase();
        return t.contains('pick') || s.contains('pick');
      });

      // When green dot in picked up track (step >= 2), display driver pickup in delivery activity
      if (step >= 2 && !hasPickup) {
        final pickupTimeStr = controller.pickedUpTime.value.isNotEmpty
            ? controller.pickedUpTime.value
            : (activities.isNotEmpty
                  ? (activities.first['time'] ?? 'Today')
                  : 'Today');
        activities.insert(0, {
          'time': pickupTimeStr,
          'title': 'Driver picked up: $driverName',
          'subtitle': 'Driver App · Picked up',
        });
      }

      final hasInTransit = activities.any((a) {
        final t = (a['title'] ?? '').toLowerCase();
        return t.contains('transit');
      });
      if (step >= 3 && !hasInTransit) {
        final inTransitTimeStr = controller.inTransitTime.value.isNotEmpty
            ? controller.inTransitTime.value
            : (activities.isNotEmpty
                  ? (activities.first['time'] ?? 'Today')
                  : 'Today');
        activities.insert(0, {
          'time': inTransitTimeStr,
          'title': 'In Transit',
          'subtitle': 'On the way to delivery location · Driver App',
        });
      }

      final hasOutForDelivery = activities.any((a) {
        final t = (a['title'] ?? '').toLowerCase();
        return t.contains('out for delivery') || t.contains('out');
      });
      if (step >= 4 && !hasOutForDelivery) {
        final outTimeStr = controller.outForDeliveryTime.value.isNotEmpty
            ? controller.outForDeliveryTime.value
            : (activities.isNotEmpty
                  ? (activities.first['time'] ?? 'Today')
                  : 'Today');
        activities.insert(0, {
          'time': outTimeStr,
          'title': 'Out for Delivery',
          'subtitle': 'Reaching customer location · Driver App',
        });
      }

      final hasDelivered = activities.any((a) {
        final t = (a['title'] ?? '').toLowerCase();
        return (t.contains('deliver') && !t.contains('out')) ||
            t.contains('received');
      });

      // ONLY display "Received by $receiverName" if step >= 5 (i.e. after pressing "Mark as Delivered")
      if (step >= 5 && !hasDelivered) {
        final delTimeStr = controller.deliveredTime.value.isNotEmpty
            ? controller.deliveredTime.value
            : (activities.isNotEmpty
                  ? (activities.first['time'] ?? 'Today')
                  : 'Today');
        activities.insert(0, {
          'time': delTimeStr,
          'title': 'Received by $receiverName',
          'subtitle': 'Driver App · Delivered',
        });
      }

      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 3 Info Cards Row (DRIVER, TRACKING, DELIVER TO)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. DRIVER Card
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFFE2E8F0),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'DRIVER',
                            style: TextStyle(
                              fontFamily: 'Public-Sans',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.4,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                alignment: Alignment.center,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFFEDF2F7),
                                ),
                                child: Text(
                                  initials,
                                  style: const TextStyle(
                                    fontFamily: 'Public-Sans',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      driverName,
                                      style: const TextStyle(
                                        fontFamily: 'Public-Sans',
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                    if (driverPhone.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        driverPhone,
                                        style: const TextStyle(
                                          fontFamily: 'Public-Sans',
                                          fontSize: 12,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE6F4EA),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Accepted in Driver App',
                              style: TextStyle(
                                fontFamily: 'Public-Sans',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF15803D),
                              ),
                            ),
                          ),
                          if (driverVehicle.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              driverVehicle,
                              style: const TextStyle(
                                fontFamily: 'Public-Sans',
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          InkWell(
                            onTap: () {},
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              height: 30,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Call driver',
                                    style: TextStyle(
                                      fontFamily: 'Public-Sans',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // 2. TRACKING Card
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFFE2E8F0),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'TRACKING',
                            style: TextStyle(
                              fontFamily: 'Public-Sans',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.4,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text(
                                'Tracking ID',
                                style: TextStyle(
                                  fontFamily: 'Public-Sans',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              Text(
                                controller.salesOrderId.value.isNotEmpty
                                    ? controller.salesOrderId.value
                                    : (controller.orderNo.value.isNotEmpty
                                          ? controller.orderNo.value
                                          : (controller
                                                    .orderKey
                                                    .value
                                                    .isNotEmpty
                                                ? controller.orderKey.value
                                                : '[TRK-ID]')),
                                style: const TextStyle(
                                  fontFamily: 'Public-Sans',
                                  fontSize: 12.5,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              InkWell(
                                onTap: () {},
                                child: const Text(
                                  'Copy',
                                  style: TextStyle(
                                    fontFamily: 'Public-Sans',
                                    fontSize: 12,
                                    color: Color(0xFFCF4340),
                                    decoration: TextDecoration.underline,
                                    decorationColor: Color(0xFFCF4340),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                fontFamily: 'Public-Sans',
                                fontSize: 12.5,
                              ),
                              children: [
                                TextSpan(
                                  text: 'ETA  ',
                                  style: TextStyle(color: Color(0xFF64748B)),
                                ),
                                TextSpan(
                                  text: 'Today, 4:30 PM',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                fontFamily: 'Public-Sans',
                                fontSize: 12.5,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Distance left  ',
                                  style: TextStyle(color: Color(0xFF64748B)),
                                ),
                                TextSpan(
                                  text: '12.4 km',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                fontFamily: 'Public-Sans',
                                fontSize: 12.5,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Last location  ',
                                  style: TextStyle(color: Color(0xFF64748B)),
                                ),
                                TextSpan(
                                  text: '2 min ago',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          InkWell(
                            onTap: () {},
                            child: const Text(
                              'Open live map',
                              style: TextStyle(
                                fontFamily: 'Public-Sans',
                                fontSize: 12.5,
                                color: Color(0xFFCF4340),
                                decoration: TextDecoration.underline,
                                decorationColor: Color(0xFFCF4340),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // 3. DELIVER TO Card
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFFE2E8F0),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'DELIVER TO',
                            style: TextStyle(
                              fontFamily: 'Public-Sans',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.4,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            deliverToName,
                            style: const TextStyle(
                              fontFamily: 'Public-Sans',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            controller.shippingAddress.value.isNotEmpty
                                ? [
                                    controller.shippingAddress.value,
                                    if (controller
                                            .shippingPincode
                                            .value
                                            .isNotEmpty &&
                                        !controller.shippingAddress.value
                                            .contains(
                                              controller.shippingPincode.value,
                                            ))
                                      controller.shippingPincode.value,
                                  ].join(' · ')
                                : 'Address not available',
                            style: const TextStyle(
                              fontFamily: 'Public-Sans',
                              fontSize: 12,
                              height: 1.4,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 8),
                          RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                fontFamily: 'Public-Sans',
                                fontSize: 12.5,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Slot  ',
                                  style: TextStyle(color: Color(0xFF64748B)),
                                ),
                                TextSpan(
                                  text: '2 PM – 6 PM',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Note: [Delivery instructions]',
                            style: TextStyle(
                              fontFamily: 'Public-Sans',
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Delivery activity header
            RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontFamily: 'Public-Sans',
                  fontSize: 13,
                  color: Color(0xFF1E293B),
                ),
                children: [
                  TextSpan(
                    text: 'Delivery activity',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: ' · synced live from Driver App',
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),

            // Activity timeline rows
            ...List.generate(activities.length, (index) {
              final item = activities[index];
              final isLast = index == activities.length - 1;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 100,
                          child: Text(
                            item['time']!,
                            style: const TextStyle(
                              fontFamily: 'Public-Sans',
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['title']!,
                                style: const TextStyle(
                                  fontFamily: 'Public-Sans',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item['subtitle']!,
                                style: const TextStyle(
                                  fontFamily: 'Public-Sans',
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: Color(0xFFF1F5F9),
                    ),
                ],
              );
            }),

            if (step < 5) ...[
              const SizedBox(height: 14),

              // Proof of delivery container
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Proof of delivery',
                            style: TextStyle(
                              fontFamily: 'Public-Sans',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Photo, signature and OTP will appear here once the driver completes delivery',
                            style: TextStyle(
                              fontFamily: 'Public-Sans',
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDF2F7),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Awaiting',
                        style: TextStyle(
                          fontFamily: 'Public-Sans',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Bottom Problem? Row
              Row(
                children: [
                  const Text(
                    'Problem?',
                    style: TextStyle(
                      fontFamily: 'Public-Sans',
                      fontSize: 12.5,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(width: 12),
                  _buildShippingActionBtn('Mark delivery failed', onTap: () {}),
                  const SizedBox(width: 8),
                  _buildShippingActionBtn('Reschedule', onTap: () {}),
                  const SizedBox(width: 8),
                  _buildShippingActionBtn('Cancel shipment', onTap: () {}),
                ],
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildShippingActionBtn(String label, {required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: 'Public-Sans',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1E293B),
          ),
        ),
      ),
    );
  }

  Widget _buildShippingCheckbox({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 16,
            height: 16,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(3.5),
              border: Border.all(
                color: value
                    ? const Color(0xFF0EA5E9)
                    : const Color(0xFFCBD5E1),
                width: 1.5,
              ),
            ),
            child: value
                ? const Icon(Icons.check, size: 12, color: Color(0xFF0EA5E9))
                : null,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Public-Sans',
              fontSize: 12.5,
              fontWeight: FontWeight.w400,
              color: Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRupeeText(
    String text, {
    TextStyle? style,
    TextAlign textAlign = TextAlign.start,
  }) {
    if (!text.contains('₹')) {
      return Text(text, style: style, textAlign: textAlign);
    }

    final baseStyle = style ?? const TextStyle();
    final List<InlineSpan> spans = [];
    final parts = text.split('₹');

    for (int i = 0; i < parts.length; i++) {
      if (parts[i].isNotEmpty) {
        spans.add(TextSpan(text: parts[i]));
      }
      if (i < parts.length - 1) {
        spans.add(
          TextSpan(
            text: '₹',
            style: baseStyle.copyWith(fontFamily: 'Inter'),
          ),
        );
      }
    }

    return Text.rich(
      TextSpan(style: baseStyle, children: spans),
      textAlign: textAlign,
    );
  }

  Widget _buildKeyValueRow(
    String label,
    String value, {
    bool isBoldLabel = false,
    bool isBoldValue = false,
    double valueFontSize = 13,
    Widget? customValueWidget,
    Widget? customLabelWidget,
  }) {
    final cleanValue = value.trim();
    final displayValue = (cleanValue.isEmpty || cleanValue == 'null')
        ? '-'
        : value;

    Widget labelWidget;
    // print("dsdsdsa...$customLabelWidget");
    // print("dsdsdsa...$label");
    if (customLabelWidget != null) {
      labelWidget = customLabelWidget;
    } else if (label.contains('#')) {
      final hashIndex = label.indexOf('#');
      final prefix = label.substring(0, hashIndex);
      final code = label.substring(hashIndex);

      labelWidget = Text.rich(
        TextSpan(
          style: TextStyle(
            fontFamily: 'Public-Sans',
            fontSize: isBoldLabel ? 14 : 13,
            fontWeight: isBoldLabel ? FontWeight.bold : FontWeight.w400,
            color: isBoldLabel
                ? const Color(0xFF1E293B)
                : const Color(0xFF64748B),
          ),
          children: [
            TextSpan(text: prefix),
            TextSpan(
              text: code,
              style: const TextStyle(
                fontFamily: 'Public Sans',
                fontWeight: FontWeight.bold,
                color: Color(0xFF6D6B77),
              ),
            ),
          ],
        ),
      );
    } else {
      labelWidget = Text(
        label,
        style: TextStyle(
          fontFamily: 'Public-Sans',
          fontSize: isBoldLabel ? 14 : 13,
          fontWeight: isBoldLabel ? FontWeight.bold : FontWeight.w400,
          color: isBoldLabel
              ? const Color(0xFF1E293B)
              : const Color(0xFF64748B),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.only(right: 8.0), child: labelWidget),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child:
                customValueWidget ??
                _buildRupeeText(
                  displayValue,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: 'Public Sans',
                    fontSize: valueFontSize,
                    fontWeight: (isBoldValue && label.startsWith("Total"))
                        ? FontWeight.w800
                        : (isBoldValue && !label.startsWith("Total"))
                        ? FontWeight.w600
                        : FontWeight.w500,
                    color: label == "Customer"
                        ? ColorManager.azure
                        : const Color(0xFF444050),
                  ),
                ),
          ),
        ),
      ],
    );
  }
}

class DottedLinePainter extends CustomPainter {
  final Color color;
  final double dashLength;
  final double dashGap;
  final double strokeWidth;

  DottedLinePainter({
    this.color = Colors.black,
    this.dashLength = 5.0,
    this.dashGap = 3.0,
    this.strokeWidth = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    double startX = 0;
    while (startX < size.width) {
      // Draw a single dash segment
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset(startX + dashLength, size.height / 2),
        paint,
      );
      // Move forward by the length of the dash + the gap space
      startX += dashLength + dashGap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// =============================================================================
// ADD PAYMENT DRAWER (SLIDE-OVER PANEL)
// =============================================================================
class AddPaymentDrawer extends StatefulWidget {
  final OrderDetailsController controller;

  const AddPaymentDrawer({super.key, required this.controller});

  @override
  State<AddPaymentDrawer> createState() => _AddPaymentDrawerState();
}

class _AddPaymentDrawerState extends State<AddPaymentDrawer> {
  final _orderNoController = TextEditingController();
  final _dueAmountController = TextEditingController();
  final _rrnUtrController = TextEditingController();
  final _amountController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();

  String _selectedIssuedBy = 'GPay';
  final List<String> _issuedByOptions = ['GPay', 'PhonePe', 'DTSPay'];

  String _selectedStatus = 'Success';
  final List<String> _statusOptions = ['Success', 'Pending', 'Failed'];

  String? _receiptFileName;
  Uint8List? _receiptBytes;

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  Future<void> _pickReceipt() async {
    final picked = await pickReceiptImage();
    if (picked != null && mounted) {
      setState(() {
        _receiptFileName = picked.name;
        _receiptBytes = picked.bytes;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    final initialOrderNo = widget.controller.orderNo.value.trim();
    if (initialOrderNo.isNotEmpty && initialOrderNo != '-') {
      _orderNoController.text = initialOrderNo;
    }
    final dueVal = widget.controller.dueAmountValue > 0
        ? widget.controller.dueAmountValue
        : 0.0;
    _dueAmountController.text = dueVal.toStringAsFixed(2);
    _initDateTime();
  }

  void _initDateTime() {
    final now = DateTime.now();
    _selectedDate = now;
    _selectedTime = TimeOfDay.fromDateTime(now);
    _updateDateTimeText();
  }

  void _updateDateTimeText() {
    final dateStr =
        '${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}';
    final hour12 = _selectedTime.hourOfPeriod == 0
        ? 12
        : _selectedTime.hourOfPeriod;
    final hour = hour12.toString().padLeft(2, '0');
    final minute = _selectedTime.minute.toString().padLeft(2, '0');
    final period = _selectedTime.period == DayPeriod.pm ? 'PM' : 'AM';
    final timeStr = '$hour:$minute $period';

    _dateController.text = '$dateStr  $timeStr';
    _timeController.text = timeStr;
  }

  Widget _buildPickerTheme(BuildContext context, Widget? child) {
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: const ColorScheme.light(
          primary: Color(0xFFCF4340),
          onPrimary: Colors.white,
          surface: Colors.white,
          onSurface: Color(0xFF1E293B),
          secondary: Color(0xFFCF4340),
          onSecondary: Colors.white,
        ),
        dialogBackgroundColor: Colors.white,
        datePickerTheme: DatePickerThemeData(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          headerBackgroundColor: const Color(0xFFCF4340),
          headerForegroundColor: Colors.white,
          headerHeadlineStyle: const TextStyle(
            fontFamily: 'Public Sans',
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
          headerHelpStyle: const TextStyle(
            fontFamily: 'Public Sans',
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          weekdayStyle: const TextStyle(
            fontFamily: 'Public Sans',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
          dayStyle: const TextStyle(
            fontFamily: 'Public Sans',
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          todayBorder: const BorderSide(color: Color(0xFFCF4340), width: 1.2),
          dividerColor: const Color(0xFFE2E8F0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          cancelButtonStyle: TextButton.styleFrom(
            foregroundColor: const Color(0xFF64748B),
            textStyle: const TextStyle(
              fontFamily: 'Public Sans',
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          confirmButtonStyle: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFCF4340),
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            textStyle: const TextStyle(
              fontFamily: 'Public Sans',
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        timePickerTheme: TimePickerThemeData(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          helpTextStyle: const TextStyle(
            fontFamily: 'Public Sans',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
          hourMinuteShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          hourMinuteColor: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? const Color(0xFFCF4340)
                : const Color(0xFFF8FAFC),
          ),
          hourMinuteTextColor: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? Colors.white
                : const Color(0xFF1E293B),
          ),
          hourMinuteTextStyle: const TextStyle(
            fontFamily: 'Public Sans',
            fontSize: 28,
            fontWeight: FontWeight.w600,
          ),
          dayPeriodShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          dayPeriodBorderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          dayPeriodColor: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? const Color(0xFFCF4340)
                : const Color(0xFFF8FAFC),
          ),
          dayPeriodTextColor: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? Colors.white
                : const Color(0xFF64748B),
          ),
          dayPeriodTextStyle: const TextStyle(
            fontFamily: 'Public Sans',
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          dialBackgroundColor: const Color(0xFFF8FAFC),
          dialHandColor: const Color(0xFFCF4340),
          dialTextColor: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? Colors.white
                : const Color(0xFF1E293B),
          ),
          dialTextStyle: const TextStyle(
            fontFamily: 'Public Sans',
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          entryModeIconColor: const Color(0xFF64748B),
          cancelButtonStyle: TextButton.styleFrom(
            foregroundColor: const Color(0xFF64748B),
            textStyle: const TextStyle(
              fontFamily: 'Public Sans',
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          confirmButtonStyle: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFCF4340),
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            textStyle: const TextStyle(
              fontFamily: 'Public Sans',
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      child: child!,
    );
  }

  Future<void> _pickDateOnly(BuildContext context) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: _buildPickerTheme,
    );
    if (pickedDate != null && mounted) {
      setState(() {
        _selectedDate = pickedDate;
        _updateDateTimeText();
      });
    }
  }

  Future<void> _pickTimeOnly(BuildContext context) async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: _buildPickerTheme,
    );
    if (pickedTime != null && mounted) {
      setState(() {
        _selectedTime = pickedTime;
        _updateDateTimeText();
      });
    }
  }

  Future<void> _pickDateTime(BuildContext context) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: _buildPickerTheme,
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: _buildPickerTheme,
    );

    if (!mounted) return;
    setState(() {
      _selectedDate = pickedDate;
      if (pickedTime != null) {
        _selectedTime = pickedTime;
      }
      _updateDateTimeText();
    });
  }

  Future<void> _submit() async {
    if (widget.controller.isSubmittingPayment.value) return;

    final orderNoText = _orderNoController.text.trim();
    final dueAmountText = _dueAmountController.text.trim();
    final issuedByText = _selectedIssuedBy.trim();
    final dateText = _dateController.text.trim();
    final timeText = _timeController.text.trim();
    final rrnUtrText = _rrnUtrController.text.trim();
    final amountText = _amountController.text.trim();
    final statusText = _selectedStatus.trim();
    final hasReceipt =
        _receiptBytes != null &&
        _receiptFileName != null &&
        _receiptFileName!.trim().isNotEmpty;

    if (orderNoText.isEmpty ||
        orderNoText == '-' ||
        dueAmountText.isEmpty ||
        issuedByText.isEmpty ||
        dateText.isEmpty ||
        timeText.isEmpty ||
        rrnUtrText.isEmpty ||
        amountText.isEmpty ||
        statusText.isEmpty) {
      Get.snackbar(
        'Error',
        'Please fill all fields',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    final parsedAmount = double.tryParse(
      amountText
          .replaceAll('₹', '')
          .replaceAll('\$', '')
          .replaceAll(',', '')
          .trim(),
    );
    final parsedDueAmount =
        double.tryParse(
          dueAmountText
              .replaceAll('₹', '')
              .replaceAll('\$', '')
              .replaceAll(',', '')
              .trim(),
        ) ??
        0.0;

    if (parsedAmount == null || parsedAmount < 0.01) {
      Get.snackbar(
        'Error',
        'Amount should not be less than 0.01',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    if (parsedAmount > parsedDueAmount) {
      Get.snackbar(
        'Error',
        'Amount should not exceed Due Amount',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    final formattedDateOnly =
        '${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}';

    final success = await widget.controller.submitPayment(
      orderNumber: orderNoText,
      dueAmount: dueAmountText,
      issuedBy: issuedByText,
      selectedDate: _selectedDate,
      selectedTime: _selectedTime,
      createdDateText: formattedDateOnly,
      createdTimeText: timeText,
      rrnUtr: rrnUtrText,
      amount: amountText,
      status: statusText,
      receiptFileName: _receiptFileName,
    );

    if (success && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _orderNoController.dispose();
    _dueAmountController.dispose();
    _rrnUtrController.dispose();
    _amountController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  Widget _buildLabel(String text, {bool isRequired = false}) {
    return RichText(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontFamily: 'Public Sans',
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: Color(0xFF64748B),
        ),
        children: isRequired
            ? const [
                TextSpan(
                  text: '*',
                  style: TextStyle(
                    fontFamily: 'Public Sans',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFEF4444),
                  ),
                ),
              ]
            : null,
      ),
    );
  }

  InputDecoration _inputDecoration({String? hintText, Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(
        fontFamily: 'Public Sans',
        fontSize: 13,
        color: Color(0xFFCBD5E1),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFCF4340), width: 1.5),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'success':
        return const Color(0xFF22C55E);
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'failed':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF1E293B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final drawerWidth = Responsive.isMobile(context)
        ? MediaQuery.of(context).size.width * 0.88
        : 380.0;

    return Align(
      alignment: Alignment.centerRight,
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: drawerWidth,
          height: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 16,
                spreadRadius: 2,
                offset: Offset(-4, 0),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 18.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'Add Payment',
                      style: TextStyle(
                        fontFamily: 'Public Sans',
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF2F2B3D),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close,
                        color: Color(0xFF64748B),
                        size: 20,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      splashRadius: 18,
                    ),
                  ],
                ),
              ),

              const Divider(height: 1, color: Color(0xFFE2E8F0)),

              // Scrollable Form Body
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Order No.
                      _buildLabel('Order No.'),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 40,
                        child: TextField(
                          controller: _orderNoController,
                          readOnly: true,
                          style: const TextStyle(
                            fontFamily: 'Public Sans',
                            fontSize: 13,
                            color: Color(0xFF1E293B),
                          ),
                          decoration: _inputDecoration(hintText: 'Order No.'),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 2. Due Amount
                      _buildLabel('Due Amount'),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 40,
                        child: TextField(
                          controller: _dueAmountController,
                          readOnly: true,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: const TextStyle(
                            fontFamily: 'Public Sans',
                            fontSize: 13,
                            color: Color(0xFF1E293B),
                          ),
                          decoration: _inputDecoration(hintText: 'Due Amount'),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 3. Issued By
                      _buildLabel('Platform'),
                      const SizedBox(height: 6),
                      Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: _selectedIssuedBy,
                            icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: Color(0xFF64748B),
                              size: 20,
                            ),
                            items: _issuedByOptions.map((opt) {
                              return DropdownMenuItem(
                                value: opt,
                                child: Text(
                                  opt,
                                  style: const TextStyle(
                                    fontFamily: 'Public Sans',
                                    fontSize: 13,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedIssuedBy = val);
                              }
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 4. Payment date & time
                      _buildLabel('Payment Date & Time', isRequired: true),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 40,
                        child: TextField(
                          controller: _dateController,
                          readOnly: true,
                          onTap: () => _pickDateTime(context),
                          style: const TextStyle(
                            fontFamily: 'Public Sans',
                            fontSize: 13,
                            color: Color(0xFF1E293B),
                          ),
                          decoration: _inputDecoration(
                            suffixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  onTap: () => _pickDateOnly(context),
                                  borderRadius: BorderRadius.circular(4),
                                  child: const Padding(
                                    padding: EdgeInsets.all(6.0),
                                    child: Icon(
                                      Icons.calendar_today_outlined,
                                      size: 15,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 16,
                                  color: const Color(0xFFE2E8F0),
                                ),
                                InkWell(
                                  onTap: () => _pickTimeOnly(context),
                                  borderRadius: BorderRadius.circular(4),
                                  child: const Padding(
                                    padding: EdgeInsets.all(6.0),
                                    child: Icon(
                                      Icons.access_time_rounded,
                                      size: 16,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 5. RRN/UTR
                      _buildLabel('RRN/UTR', isRequired: true),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 40,
                        child: TextField(
                          controller: _rrnUtrController,
                          style: const TextStyle(
                            fontFamily: 'Public Sans',
                            fontSize: 13,
                            color: Color(0xFF1E293B),
                          ),
                          decoration: _inputDecoration(
                            hintText: 'Enter RRN/UTR number',
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 7. Amount
                      _buildLabel('Amount', isRequired: true),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 40,
                        child: TextField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: const TextStyle(
                            fontFamily: 'Public Sans',
                            fontSize: 13,
                            color: Color(0xFF1E293B),
                          ),
                          decoration: _inputDecoration(
                            hintText: 'Enter the amount',
                          ),
                        ),
                      ),

                      //const SizedBox(height: 14),

                      // // 8. Receipt
                      // _buildLabel('Receipt'),
                      // const SizedBox(height: 6),
                      // InkWell(
                      //   onTap: _pickReceipt,
                      //   borderRadius: BorderRadius.circular(6),
                      //   child: CustomPaint(
                      //     painter: _DashedRectPainter(
                      //       color: const Color(0xFFCBD5E1),
                      //       strokeWidth: 1.0,
                      //       dashWidth: 4.0,
                      //       dashSpace: 3.0,
                      //       radius: 6.0,
                      //     ),
                      //     child: Container(
                      //       width: double.infinity,
                      //       constraints: const BoxConstraints(minHeight: 46),
                      //       padding: _receiptBytes != null
                      //           ? const EdgeInsets.symmetric(
                      //               horizontal: 12,
                      //               vertical: 8,
                      //             )
                      //           : EdgeInsets.zero,
                      //       alignment: Alignment.center,
                      //       child: _receiptBytes != null
                      //           ? Row(
                      //               children: [
                      //                 ClipRRect(
                      //                   borderRadius: BorderRadius.circular(4),
                      //                   child: Image.memory(
                      //                     _receiptBytes!,
                      //                     width: 36,
                      //                     height: 36,
                      //                     fit: BoxFit.cover,
                      //                   ),
                      //                 ),
                      //                 const SizedBox(width: 10),
                      //                 Expanded(
                      //                   child: Text(
                      //                     _receiptFileName ?? 'Receipt image',
                      //                     maxLines: 1,
                      //                     overflow: TextOverflow.ellipsis,
                      //                     style: const TextStyle(
                      //                       fontFamily: 'Public Sans',
                      //                       fontSize: 12,
                      //                       fontWeight: FontWeight.w500,
                      //                       color: Color(0xFF1E293B),
                      //                     ),
                      //                   ),
                      //                 ),
                      //                 IconButton(
                      //                   onPressed: () {
                      //                     setState(() {
                      //                       _receiptBytes = null;
                      //                       _receiptFileName = null;
                      //                     });
                      //                   },
                      //                   icon: const Icon(
                      //                     Icons.close_rounded,
                      //                     size: 16,
                      //                     color: Color(0xFF64748B),
                      //                   ),
                      //                   padding: EdgeInsets.zero,
                      //                   constraints: const BoxConstraints(),
                      //                   splashRadius: 14,
                      //                 ),
                      //               ],
                      //             )
                      //           : const Text(
                      //               '+ Add receipt here',
                      //               style: TextStyle(
                      //                 fontFamily: 'Public Sans',
                      //                 fontSize: 12,
                      //                 fontWeight: FontWeight.w400,
                      //                 color: Color(0xFF94A3B8),
                      //               ),
                      //             ),
                      //     ),
                      //   ),
                      // ),

                      // const SizedBox(height: 14),

                      // // 9. Status
                      // _buildLabel('Status'),
                      // const SizedBox(height: 6),
                      // Container(
                      //   height: 40,
                      //   padding: const EdgeInsets.symmetric(horizontal: 12),
                      //   decoration: BoxDecoration(
                      //     borderRadius: BorderRadius.circular(6),
                      //     border: Border.all(color: const Color(0xFFE2E8F0)),
                      //   ),
                      //   child: DropdownButtonHideUnderline(
                      //     child: DropdownButton<String>(
                      //       isExpanded: true,
                      //       value: _selectedStatus,
                      //       icon: const Icon(
                      //         Icons.keyboard_arrow_down_rounded,
                      //         color: Color(0xFF64748B),
                      //         size: 20,
                      //       ),
                      //       items: _statusOptions.map((status) {
                      //         return DropdownMenuItem(
                      //           value: status,
                      //           child: Text(
                      //             status,
                      //             style: TextStyle(
                      //               fontFamily: 'Public Sans',
                      //               fontSize: 13,
                      //               fontWeight: FontWeight.w500,
                      //               color: _getStatusColor(status),
                      //             ),
                      //           ),
                      //         );
                      //       }).toList(),
                      //       onChanged: (val) {
                      //         if (val != null) {
                      //           setState(() => _selectedStatus = val);
                      //         }
                      //       },
                      //     ),
                      //   ),
                      // ),
                      const SizedBox(height: 22),

                      // Buttons: Submit & Cancel
                      Row(
                        children: [
                          Obx(() {
                            final isSubmitting =
                                widget.controller.isSubmittingPayment.value;
                            return ElevatedButton(
                              onPressed: isSubmitting ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFCF4340),
                                disabledBackgroundColor: const Color(
                                  0xFFCF4340,
                                ).withOpacity(0.6),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 12,
                                ),
                              ),
                              child: Text(
                                isSubmitting ? 'Submitting...' : 'Submit',
                                style: const TextStyle(
                                  fontFamily: 'Public Sans',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            );
                          }),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF1F5F9),
                              foregroundColor: const Color(0xFF64748B),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 12,
                              ),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                fontFamily: 'Public Sans',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashSpace;
  final double radius;

  _DashedRectPainter({
    required this.color,
    this.strokeWidth = 1.0,
    this.dashWidth = 4.0,
    this.dashSpace = 3.0,
    this.radius = 6.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.dashWidth != dashWidth ||
      oldDelegate.dashSpace != dashSpace ||
      oldDelegate.radius != radius;
}
