import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:bulkify/app/data/models/order/reject_model.dart';
import 'package:bulkify/app/data/service/auth_service.dart';
import 'package:bulkify/app/data/utils/widget_manager.dart';
import 'package:bulkify/app/modules/orders/controllers/orders_controller.dart';
import 'package:bulkify/app/routes/app_pages.dart';

class NavigateToDeliverController extends GetxController {
  final RxString orderId = 'O103490'.obs;
  final RxString orderKey = ''.obs;
  final RxString storeName = ''.obs;
  final RxString shipmentStatus = ''.obs;
  final RxBool paymentStatus = false.obs;
  final RxString customerName = 'Aditya Shah'.obs;
  final RxString deliveryAddress =
      'Flat 402, Oakwood Heights, Main Street, Bengaluru 560038'.obs;
  final RxDouble orderValue = 2049.00.obs;
  final RxString customerPhone = '+91 98123 45670'.obs;
  final RxBool isDelivering = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is Map<String, dynamic>) {
      final data = Get.arguments as Map<String, dynamic>;
      final resolvedId = data['orderId'] ?? data['orderNumber'] ?? data['id'];
      if (resolvedId != null && resolvedId.toString().trim().isNotEmpty) {
        orderId.value = resolvedId.toString().replaceAll('#', '').trim();
      }

      String resolvedKey = (data['orderKey'] ?? data['orderkey'] ?? '')
          .toString()
          .trim();
      if (resolvedKey.isEmpty && data['raw'] != null && data['raw'] is Map) {
        final raw = data['raw'] as Map;
        resolvedKey = (raw['orderkey'] ?? raw['orderKey'] ?? '')
            .toString()
            .trim();
      }
      if (resolvedKey.isNotEmpty) {
        orderKey.value = resolvedKey;
      }

      String resolvedStore = (data['storeName'] ?? data['restaurantName'] ?? '')
          .toString()
          .trim();
      if (resolvedStore.isEmpty && data['raw'] != null && data['raw'] is Map) {
        final raw = data['raw'] as Map;
        resolvedStore = (raw['storeName'] ??
                raw['restaurantName'] ??
                (raw['store'] is Map ? raw['store']['name'] : '') ??
                '')
            .toString()
            .trim();
      }
      if (resolvedStore.isNotEmpty) {
        storeName.value = resolvedStore;
      }

      final resolvedShipment = (data['shipmentstatus'] ??
              data['shipmentStatus'] ??
              (data['raw'] is Map
                  ? (data['raw']['shipmentstatus'] ??
                      data['raw']['shipmentStatus'] ??
                      data['raw']['shipment_status'])
                  : null) ??
              data['orderstatus'] ??
              data['status'] ??
              '')
          .toString()
          .trim();
      if (resolvedShipment.isNotEmpty) {
        shipmentStatus.value = resolvedShipment;
      }

      paymentStatus.value = Item.parsePaymentStatus(
        data['paymentStatus'] ??
            data['paymentstatus'] ??
            (data['raw'] is Map
                ? (data['raw']['paymentstatus'] ??
                    data['raw']['paymentStatus'] ??
                    data['raw']['payment_status'] ??
                    (data['raw']['payment'] is Map
                        ? (data['raw']['payment']['paymentstatus'] ??
                            data['raw']['payment']['paymentStatus'] ??
                            data['raw']['payment']['status'])
                        : null))
                : null),
      );

      String resolvedCustomer = (data['customerName'] ?? '').toString().trim();
      if (resolvedCustomer.isEmpty && data['raw'] != null && data['raw'] is Map) {
        final raw = data['raw'] as Map;
        resolvedCustomer = (raw['customerName'] ??
                raw['customername'] ??
                raw['clientname'] ??
                (raw['customer'] is Map ? (raw['customer']['name'] ?? raw['customer']['fullname']) : '') ??
                (raw['drop'] is Map ? (raw['drop']['name'] ?? raw['drop']['contactname']) : '') ??
                '')
            .toString()
            .trim();
      }
      if (resolvedCustomer.isNotEmpty) {
        customerName.value = resolvedCustomer;
      }

      String resolvedAddress = (data['dropOffAddress'] ??
              data['address'] ??
              data['deliveryAddress'] ??
              '')
          .toString()
          .trim();
      if (resolvedAddress.isEmpty && data['raw'] != null && data['raw'] is Map) {
        final raw = data['raw'] as Map;
        resolvedAddress = (raw['deliveryAddress'] ??
                raw['deliveryaddress'] ??
                raw['address'] ??
                (raw['drop'] is Map ? (raw['drop']['address'] ?? raw['drop']['addressline']) : '') ??
                '')
            .toString()
            .trim();
      }
      if (resolvedAddress.isNotEmpty) {
        deliveryAddress.value = resolvedAddress;
      }

      if (data['orderTotal'] != null && data['orderTotal'] is num) {
        orderValue.value = (data['orderTotal'] as num).toDouble();
      } else if (data['amount'] != null && data['amount'] is num) {
        orderValue.value = (data['amount'] as num).toDouble();
      } else if (data['orderTotal'] != null || data['amount'] != null) {
        final parsedVal = double.tryParse((data['orderTotal'] ?? data['amount'])
            .toString()
            .replaceAll('₹', '')
            .replaceAll(',', '')
            .trim());
        if (parsedVal != null) {
          orderValue.value = parsedVal;
        }
      }

      String resolvedPhone = (data['customerPhone'] ?? '').toString().trim();
      if (resolvedPhone.isEmpty && data['raw'] != null && data['raw'] is Map) {
        final raw = data['raw'] as Map;
        resolvedPhone = (raw['customerPhone'] ??
                raw['customerphone'] ??
                raw['phone'] ??
                (raw['customer'] is Map ? (raw['customer']['phone'] ?? raw['customer']['contactnumber']) : '') ??
                (raw['drop'] is Map ? (raw['drop']['phone'] ?? raw['drop']['contactnumber']) : '') ??
                '')
            .toString()
            .trim();
      }
      if (resolvedPhone.isNotEmpty) {
        customerPhone.value = resolvedPhone;
      }
    }
  }

  void onBackPressed({bool skipPop = false}) {
    if (Get.isRegistered<OrdersController>()) {
      Get.find<OrdersController>().refreshOrders();
    }
    if (!skipPop) {
      Get.back();
    }
  }

  Future<void> onCallCustomer() async {
    final Uri phoneUri = Uri(
      scheme: 'tel',
      path: customerPhone.value.replaceAll(' ', ''),
    );
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        await launchUrl(phoneUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      WidgetManager.showSnackBar(
        message: "Dialing ${customerName.value} (${customerPhone.value})...",
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  Future<void> onOpenGoogleMaps() async {
    final encodedDestination = Uri.encodeComponent(deliveryAddress.value);

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final Uri googleMapsAppUri = Uri.parse(
        'comgooglemaps://?daddr=$encodedDestination&directionsmode=driving',
      );
      final Uri appleMapsUri = Uri.parse(
        'https://maps.apple.com/?daddr=$encodedDestination&dirflg=d',
      );
      final Uri webMapsUri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&origin=My+Location&destination=$encodedDestination&travelmode=driving',
      );

      try {
        if (await canLaunchUrl(googleMapsAppUri)) {
          await launchUrl(
            googleMapsAppUri,
            mode: LaunchMode.externalApplication,
          );
          return;
        }
        if (await canLaunchUrl(appleMapsUri)) {
          await launchUrl(appleMapsUri, mode: LaunchMode.externalApplication);
          return;
        }
        await launchUrl(webMapsUri, mode: LaunchMode.externalApplication);
      } catch (e) {
        WidgetManager.showSnackBar(
          message: "Could Not Open Maps Application: $e",
          snackPosition: SnackPosition.TOP,
        );
      }
    } else {
      final Uri googleMapsUri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&origin=My+Location&destination=$encodedDestination&travelmode=driving',
      );

      try {
        if (await canLaunchUrl(googleMapsUri)) {
          await launchUrl(googleMapsUri, mode: LaunchMode.externalApplication);
        } else {
          await launchUrl(googleMapsUri, mode: LaunchMode.externalApplication);
        }
      } catch (e) {
        WidgetManager.showSnackBar(
          message: "Could Not Open Google Maps: $e",
          snackPosition: SnackPosition.TOP,
        );
      }
    }
  }

  Future<void> onReadyToDeliver() async {
    if (isDelivering.value) return;

    if (orderKey.value.trim().isEmpty) {
      print("Warning: orderKey is empty onReadyToDeliver");
    }

    isDelivering.value = true;
    try {
      final authService = AuthService();

      // Refresh latest shipment & payment status for this order before delivering
      try {
        final RejectedModel? activeResp = await authService.getOrderList(
          page: 1,
          pagesize: 50,
          scope: "active",
        );
        final latestItems = activeResp?.data?.items ?? [];
        for (final item in latestItems) {
          final String itemKey = (item.orderKey ?? '').toString().trim();
          final String itemNum =
              (item.orderNumber ?? '').toString().replaceAll('#', '').trim();
          final bool keyMatches = orderKey.value.trim().isNotEmpty &&
              itemKey == orderKey.value.trim();
          final bool numMatches = orderId.value.trim().isNotEmpty &&
              itemNum == orderId.value.replaceAll('#', '').trim();
          if (keyMatches || numMatches) {
            final latestShipment =
                (item.shipmentStatus ?? item.orderstatus ?? '').toString().trim();
            if (latestShipment.isNotEmpty) {
              shipmentStatus.value = latestShipment;
            }
            paymentStatus.value = item.paymentStatus;
            break;
          }
        }
      } catch (e) {
        print("Warning: failed to refresh order status before deliver: $e");
      }

      final String normalizedShipment = shipmentStatus.value
          .trim()
          .toLowerCase()
          .replaceAll(' ', '_')
          .replaceAll('-', '_');
      final bool isOutForDelivery = normalizedShipment == 'out_for_delivery' ||
          normalizedShipment == 'outfordelivery';
      final bool isPaymentPaid = paymentStatus.value;

      if (!isOutForDelivery || !isPaymentPaid) {
        WidgetManager.showSnackBar(
          message: "need to complete payment first",
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.redAccent,
        );
        return;
      }

      final response = await authService.deliverOrder(
        orderKey: orderKey.value.trim(),
        latitude: null,
        longitude: null,
        otp: "",
        photo: "",
        receivedBy: "",
        remarks: "delivered",
        signature: "",
      );

      final bool isSuccess = response != null &&
          (response['success'] == true ||
              response['code'] == 200 ||
              response['code'] == "200" ||
              (response['message']
                      ?.toString()
                      .toLowerCase()
                      .contains('success') ??
                  false));

      if (isSuccess) {
        if (Get.isRegistered<OrdersController>()) {
          Get.find<OrdersController>().refreshOrders();
        }

        Get.offNamed(
          Routes.DELIVERY_SUCCESS,
          arguments: {
            'storeName': storeName.value.isNotEmpty
                ? storeName.value
                : customerName.value,
            'orderValue': orderValue.value,
            'deliveryOption': 'Handed To Customer',
            'paymentType': 'Cash/UPI collected on delivery',
          },
        );
      } else {
        final String errorMsg = response?['message']?.toString() ??
            "Failed to complete delivery";
        WidgetManager.showSnackBar(
          message: errorMsg,
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.redAccent,
        );
      }
    } catch (e) {
      print("Error in onReadyToDeliver: $e");
      WidgetManager.showSnackBar(
        message: "Something went wrong. Please try again.",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.redAccent,
      );
    } finally {
      isDelivering.value = false;
    }
  }

  void onArrivedAtLocation() {
    Get.toNamed(
      Routes.COLLECT_PAYMENT,
      arguments: {
        'customerName': customerName.value,
        'customerPhone': customerPhone.value,
        'deliveryAddress': deliveryAddress.value,
        'orderValue': orderValue.value,
      },
    );
  }
}
