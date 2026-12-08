import 'package:admin_app/models/item_model.dart';
import 'package:admin_app/service/auth_service.dart';
import 'package:admin_app/service/item_service.dart';
import 'package:admin_app/utils/widget_manager.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WarehouseStockModel {
  final String warehouseName;
  final bool isPrimary;

  // Accounting Stock
  final String accountingStockOnHand;
  final String accountingCommittedStock;
  final String accountingAvailableForSale;

  // Physical (Actual) Stock
  final String physicalStockOnHand;
  final String physicalCommittedStock;
  final String physicalAvailableForSale;

  WarehouseStockModel({
    required this.warehouseName,
    this.isPrimary = false,
    this.accountingStockOnHand = '0.00',
    this.accountingCommittedStock = '0.00',
    this.accountingAvailableForSale = '0.00',
    this.physicalStockOnHand = '0.00',
    this.physicalCommittedStock = '0.00',
    this.physicalAvailableForSale = '0.00',
  });

  static String _formatStockNum(dynamic val) {
    if (val == null) return '0.00';
    if (val is num) return val.toDouble().toStringAsFixed(2);
    final parsed = double.tryParse(val.toString().trim());
    return parsed != null ? parsed.toStringAsFixed(2) : '0.00';
  }

  factory WarehouseStockModel.fromJson(Map<String, dynamic> json) {
    final nameRaw =
        json['warehousename'] ??
        json['warehouse_name'] ??
        json['name'] ??
        json['locationname'] ??
        json['location_name'] ??
        '-';

    final bool isPrimary =
        json['isprimary'] == true ||
        json['isPrimary'] == true ||
        json['is_primary'] == true ||
        json['primary'] == true ||
        json['isprimary']?.toString().toLowerCase() == 'true' ||
        json['isPrimary']?.toString().toLowerCase() == 'true';

    final dynamic accountingMap =
        json['accountingstock'] ??
        json['accounting_stock'] ??
        json['accounting'];

    final dynamic physicalMap =
        json['actualstock'] ??
        json['actual_stock'] ??
        json['physicalstock'] ??
        json['physical_stock'] ??
        json['physical'];

    String getField(dynamic source, List<String> keys, [dynamic fallback]) {
      if (source is Map) {
        for (final k in keys) {
          if (source.containsKey(k) && source[k] != null) {
            return _formatStockNum(source[k]);
          }
        }
      }
      if (fallback != null) return _formatStockNum(fallback);
      return '0.00';
    }

    return WarehouseStockModel(
      warehouseName: nameRaw.toString().trim().isEmpty
          ? '-'
          : nameRaw.toString().trim(),
      isPrimary: isPrimary,
      accountingStockOnHand: getField(accountingMap, [
        'stockonhand',
        'stock_on_hand',
      ], json['warehouse_stock_on_hand']),
      accountingCommittedStock: getField(accountingMap, [
        'committedstock',
        'committed_stock',
      ], json['warehouse_committed_stock']),
      accountingAvailableForSale: getField(accountingMap, [
        'availableforsale',
        'available_for_sale',
      ], json['warehouse_available_for_sale_stock']),
      physicalStockOnHand: getField(physicalMap, [
        'stockonhand',
        'stock_on_hand',
      ], json['warehouse_actual_stock_on_hand'] ?? json['stockonhand']),
      physicalCommittedStock: getField(physicalMap, [
        'committedstock',
        'committed_stock',
      ], json['warehouse_actual_committed_stock'] ?? json['committedstock']),
      physicalAvailableForSale: getField(
        physicalMap,
        ['availableforsale', 'available_for_sale'],
        json['warehouse_actual_available_for_sale_stock'] ??
            json['availableforsale'],
      ),
    );
  }
}

class ItemDetailsController extends GetxController {
  final ItemService _itemService = Get.put(ItemService());

  final RxBool isLoading = false.obs;
  final RxBool isError = false.obs;
  final RxString errorMessage = ''.obs;

  // Core Item Fields
  final RxString itemKey = ''.obs;
  final RxString itemName = ''.obs;
  final RxString sku = '-'.obs;
  final RxString itemCode = '-'.obs;
  final RxString itemType = '-'.obs;
  final RxString brand = '-'.obs;
  final RxString category = '-'.obs;
  final RxString unit = '-'.obs;
  final RxString status = '-'.obs;
  final RxString currency = 'INR'.obs;
  final RxString hsnOrSac = '-'.obs;
  final RxString description = ''.obs;
  final RxString ean = '-'.obs;
  final RxString upc = '-'.obs;
  final RxString isbn = '-'.obs;
  final RxBool hasExpiry = false.obs;
  final RxBool isService = false.obs;

  // Pricing Fields
  final RxString mrp = '0.00'.obs;
  final RxString msp = '0.00'.obs;
  final RxString salesRate = '0.00'.obs;

  // Total Stock Fields
  final RxString totalStockOnHand = '0.00'.obs;
  final RxString totalCommittedStock = '0.00'.obs;
  final RxString totalAvailableForSale = '0.00'.obs;

  // Warehouses & Stock Tab (0 = Accounting Stock, 1 = Physical Stock)
  final RxList<WarehouseStockModel> warehouses = <WarehouseStockModel>[].obs;
  final RxInt selectedStockTab = 1.obs;

  final ScrollController leftScrollController = ScrollController();
  final ScrollController rightScrollController = ScrollController();

  @override
  void onInit() {
    super.onInit();
    String targetKey = '';

    final args = Get.arguments;
    if (args is ItemModel) {
      targetKey = args.itemKey.trim();
      itemKey.value = targetKey;
      itemName.value = args.name;
      sku.value = args.sku;
      category.value = args.category;
      unit.value = args.unit;
      status.value = args.status;
      mrp.value = args.price;
      salesRate.value = args.price;
      if (args.rawJson.isNotEmpty) {
        _populateFromMap(args.rawJson);
      }
    } else if (args is Map) {
      targetKey =
          (args['itemkey'] ?? args['itemKey'] ?? args['key'] ?? '')
              .toString()
              .trim();
    } else if (args is String) {
      targetKey = args.trim();
    } else if (Get.parameters.containsKey('itemkey')) {
      targetKey = (Get.parameters['itemkey'] ?? '').trim();
    }

    if (targetKey.isNotEmpty) {
      itemKey.value = targetKey;
      fetchItemDetails(targetKey);
    } else {
      isError.value = true;
      errorMessage.value = 'Item key not found';
    }
  }

  Future<void> fetchItemDetails(String key) async {
    isLoading.value = true;
    isError.value = false;
    errorMessage.value = '';

    try {
      final token = await AuthService.getAuthToken();
      if (token.trim().isEmpty) {
        await _handleTokenExpired();
        return;
      }

      final res = await _itemService.getItemDetails(
        itemKey: key,
        token: token,
      );

      if (res == null) {
        isError.value = true;
        errorMessage.value = 'Failed to load item details';
        return;
      }

      if (res['_tokenExpired'] == true) {
        await _handleTokenExpired();
        return;
      }

      final dataMap = _extractItemMap(res);
      if (dataMap != null) {
        _populateFromMap(dataMap);
      } else {
        isError.value = true;
        errorMessage.value =
            (res['message'] ?? 'Item details not found').toString();
      }
    } catch (e) {
      isError.value = true;
      errorMessage.value = 'Error loading item details';
    } finally {
      isLoading.value = false;
    }
  }

  Map<String, dynamic>? _extractItemMap(Map<String, dynamic> res) {
    final dynamic data = res['data'];
    if (data is Map) {
      final dataMap = Map<String, dynamic>.from(data);
      if (dataMap['item'] is Map) {
        return Map<String, dynamic>.from(dataMap['item']);
      }
      if (dataMap['items'] is List && (dataMap['items'] as List).isNotEmpty) {
        final first = (dataMap['items'] as List).first;
        if (first is Map) return Map<String, dynamic>.from(first);
      }
      return dataMap;
    }
    if (res['item'] is Map) {
      return Map<String, dynamic>.from(res['item']);
    }
    if (res.containsKey('itemkey') || res.containsKey('itemname')) {
      return res;
    }
    return null;
  }

  String _cleanStr(dynamic val, [String fallback = '-']) {
    if (val == null) return fallback;
    final s = val.toString().trim();
    if (s.isEmpty || s == 'null') return fallback;
    return s;
  }

  String _formatMoney(dynamic val) {
    if (val == null) return '0.00';
    if (val is num) return val.toDouble().toStringAsFixed(2);
    final cleaned = val.toString().replaceAll('₹', '').replaceAll(',', '').trim();
    final parsed = double.tryParse(cleaned);
    return parsed != null ? parsed.toStringAsFixed(2) : '0.00';
  }

  void _populateFromMap(Map<String, dynamic> data) {
    itemKey.value = _cleanStr(
      data['itemkey'] ?? data['item_key'] ?? data['key'],
      itemKey.value,
    );
    itemName.value = _cleanStr(
      data['itemname'] ?? data['item_name'] ?? data['name'],
      itemName.value.isNotEmpty ? itemName.value : '-',
    );
    sku.value = _cleanStr(data['sku'], '-');
    itemCode.value = _cleanStr(data['itemcode'] ?? data['item_code'], '-');
    itemType.value = _cleanStr(data['itemtype'] ?? data['item_type'], '-');
    brand.value = _cleanStr(data['brand'], '-');
    category.value = _cleanStr(
      data['category'] ?? data['categoryname'] ?? data['category_name'],
      '-',
    );
    unit.value = _cleanStr(data['unit'] ?? data['uom'], '-');
    status.value = _cleanStr(data['status'], 'Active');
    currency.value = _cleanStr(data['currency'], 'INR');
    hsnOrSac.value = _cleanStr(data['hsnorsac'] ?? data['hsn_or_sac'], '-');
    description.value = _cleanStr(
      data['description'] ?? data['itemdescription'],
      '',
    );
    ean.value = _cleanStr(data['ean'], '-');
    upc.value = _cleanStr(data['upc'], '-');
    isbn.value = _cleanStr(data['isbn'], '-');
    hasExpiry.value = data['hasexpiry'] == true || data['has_expiry'] == true;
    isService.value = data['isservice'] == true || data['is_service'] == true;

    mrp.value = _formatMoney(data['mrp']);
    msp.value = _formatMoney(data['msp']);
    salesRate.value = _formatMoney(
      data['salesrate'] ?? data['sales_rate'] ?? data['rate'] ?? data['mrp'],
    );

    // Total stock
    final dynamic totalStock = data['totalstock'] ?? data['total_stock'];
    if (totalStock is Map) {
      totalStockOnHand.value = WarehouseStockModel._formatStockNum(
        totalStock['stockonhand'] ?? totalStock['stock_on_hand'],
      );
      totalCommittedStock.value = WarehouseStockModel._formatStockNum(
        totalStock['committedstock'] ?? totalStock['committed_stock'],
      );
      totalAvailableForSale.value = WarehouseStockModel._formatStockNum(
        totalStock['availableforsale'] ?? totalStock['available_for_sale'],
      );
    }

    // Warehouses list
    final dynamic rawWarehouses =
        data['warehouses'] ?? data['stocklocations'] ?? data['stock_locations'];
    if (rawWarehouses is List) {
      final parsedWarehouses = rawWarehouses
          .whereType<Map>()
          .map(
            (w) => WarehouseStockModel.fromJson(Map<String, dynamic>.from(w)),
          )
          .toList();
      warehouses.assignAll(parsedWarehouses);
    }
  }

  Future<void> _handleTokenExpired() async {
    await AuthService.clearAuthToken();
    WidgetManager.showAlertSnackBar('Session expired. Please log in again.');
    Get.offAllNamed('/login');
  }

  @override
  void onClose() {
    leftScrollController.dispose();
    rightScrollController.dispose();
    super.onClose();
  }
}
