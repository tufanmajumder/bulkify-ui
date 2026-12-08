class ItemModel {
  final String itemKey;
  final String sku;
  final String name;
  final String description;
  final String category;
  final String unit;
  final String price;
  final String stock;
  final String qty;
  final String status;
  final Map<String, dynamic> rawJson;

  ItemModel({
    this.itemKey = '',
    required this.sku,
    required this.name,
    this.description = '',
    this.category = '-',
    this.unit = '-',
    required this.price,
    this.stock = '-',
    this.qty = '-',
    this.status = 'Active',
    this.rawJson = const {},
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    final keyRaw =
        json['itemkey'] ??
        json['item_key'] ??
        json['key'] ??
        json['itemid'] ??
        json['item_id'] ??
        json['id'] ??
        '';

    final skuRaw = json['sku'];

    final nameRaw =
        json['name'] ??
        json['itemname'] ??
        json['item_name'] ??
        json['title'] ??
        '-';

    final descRaw =
        json['description'] ??
        json['itemdescription'] ??
        json['item_description'] ??
        '';

    final categoryRaw =
        json['category'] ??
        json['categoryname'] ??
        json['category_name'] ??
        json['groupname'] ??
        json['group_name'] ??
        '-';

    final unitRaw =
        json['unit'] ??
        json['uom'] ??
        json['unitname'] ??
        json['unit_name'] ??
        '-';

    final priceRaw =
        json['rate'] ??
        json['price'] ??
        json['sellingprice'] ??
        json['selling_price'] ??
        json['mrp'] ??
        json['amount'] ??
        0;

    String priceStr = '0.00';
    if (priceRaw is num) {
      priceStr = priceRaw.toDouble().toStringAsFixed(2);
    } else {
      final cleaned = priceRaw
          .toString()
          .replaceAll('₹', '')
          .replaceAll(',', '')
          .trim();
      final parsed = double.tryParse(cleaned);
      priceStr = parsed != null ? parsed.toStringAsFixed(2) : '0.00';
    }

    final dynamic totalStock = json['totalstock'] ?? json['total_stock'];
    final dynamic availableForSaleRaw = totalStock is Map
        ? (totalStock['availableforsale'] ?? totalStock['available_for_sale'])
        : null;

    String qtyStr = '-';
    if (availableForSaleRaw != null &&
        availableForSaleRaw.toString().trim().isNotEmpty &&
        availableForSaleRaw.toString().trim() != 'null') {
      qtyStr = availableForSaleRaw.toString().trim();
    }

    final stockRaw =
        (totalStock is Map
            ? (totalStock['stockonhand'] ?? totalStock['stock_on_hand'])
            : null) ??
        json['stock'] ??
        json['stockonhand'] ??
        json['stock_on_hand'] ??
        json['available_stock'] ??
        json['availablestock'] ??
        json['quantity'] ??
        json['qty'];

    String stockStr = '-';
    if (stockRaw != null &&
        stockRaw.toString().trim().isNotEmpty &&
        stockRaw.toString().trim() != 'null') {
      stockStr = stockRaw.toString().trim();
    }

    final statusRaw =
        json['status'] ??
        json['itemstatus'] ??
        json['item_status'] ??
        (json['isactive'] == false || json['is_active'] == false
            ? 'Inactive'
            : 'Active');

    String statusStr = 'Active';
    if (statusRaw != null &&
        statusRaw.toString().trim().isNotEmpty &&
        statusRaw.toString().trim() != 'null') {
      statusStr = statusRaw.toString().trim();
    }

    String cleanStr(dynamic val, [String fallback = '-']) {
      if (val == null) return fallback;
      final s = val.toString().trim();
      if (s.isEmpty || s == 'null') return fallback;
      return s;
    }

    return ItemModel(
      itemKey: cleanStr(keyRaw, ''),
      sku: cleanStr(skuRaw, '-'),
      name: cleanStr(nameRaw, '-'),
      description: cleanStr(descRaw, ''),
      category: cleanStr(categoryRaw, '-'),
      unit: cleanStr(unitRaw, '-'),
      price: priceStr,
      stock: stockStr,
      qty: qtyStr,
      status: statusStr,
      rawJson: json,
    );
  }
}
