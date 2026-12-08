import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import 'package:admin_app/models/item_model.dart';
import 'package:admin_app/service/auth_service.dart';
import 'package:admin_app/utils/api_manager.dart';

class ItemService extends GetxService {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiManager.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      validateStatus: (status) =>
          (status != null && status < 400) ||
          (status != null && status >= 500 && status < 600),
    ),
  );

  bool _extractHasMorePage(
    dynamic responseData, {
    int fetchedCount = 0,
    int perPage = 10,
  }) {
    if (responseData != null) {
      bool? toBool(dynamic val) {
        if (val == null) return null;
        if (val is bool) return val;
        if (val is int || val is double) return val == 1;
        if (val is String) {
          final s = val.trim().toLowerCase();
          if (s == 'true' || s == '1' || s == 'yes') return true;
          if (s == 'false' || s == '0' || s == 'no') return false;
        }
        return null;
      }

      bool? searchMap(dynamic node) {
        if (node is Map) {
          for (final key in [
            'has_more_page',
            'has_more_pages',
            'has_more',
            'has_next_page',
            'has_next',
            'hasmorepage',
            'hasmore',
            'hasMorePage',
          ]) {
            if (node.containsKey(key)) {
              final b = toBool(node[key]);
              if (b != null) return b;
            }
          }
          for (final entry in node.entries) {
            if (entry.key == 'items' ||
                entry.key == 'item' ||
                entry.key == 'products') {
              continue;
            }
            final res = searchMap(entry.value);
            if (res != null) return res;
          }
        } else if (node is List) {
          for (final item in node) {
            final res = searchMap(item);
            if (res != null) return res;
          }
        }
        return null;
      }

      final explicitValue = searchMap(responseData);
      if (explicitValue != null) return explicitValue;
    }

    return fetchedCount > 0 && fetchedCount >= perPage;
  }

  int _extractTotalPages(dynamic responseData) {
    if (responseData is Map) {
      final pageContext =
          responseData['pagecontext'] ??
          (responseData['data'] is Map
              ? responseData['data']['pagecontext']
              : null) ??
          responseData['page_context'] ??
          (responseData['data'] is Map
              ? responseData['data']['page_context']
              : null) ??
          responseData['pagination'] ??
          (responseData['data'] is Map
              ? responseData['data']['pagination']
              : null);
      if (pageContext is Map) {
        final tp =
            pageContext['totalpages'] ??
            pageContext['total_pages'] ??
            pageContext['totalPages'];
        if (tp != null) {
          final parsed = int.tryParse(tp.toString());
          if (parsed != null && parsed > 0) return parsed;
        }
      }
      final tpDirect =
          responseData['totalpages'] ??
          responseData['total_pages'] ??
          responseData['totalPages'] ??
          (responseData['data'] is Map
              ? (responseData['data']['totalpages'] ??
                    responseData['data']['total_pages'] ??
                    responseData['data']['totalPages'])
              : null);
      if (tpDirect != null) {
        final parsed = int.tryParse(tpDirect.toString());
        if (parsed != null && parsed > 0) return parsed;
      }
    }
    return 1;
  }

  int _extractTotalRecords(dynamic responseData) {
    if (responseData is Map) {
      final pageContext =
          responseData['pagecontext'] ??
          (responseData['data'] is Map
              ? responseData['data']['pagecontext']
              : null) ??
          responseData['page_context'] ??
          (responseData['data'] is Map
              ? responseData['data']['page_context']
              : null) ??
          responseData['pagination'] ??
          (responseData['data'] is Map
              ? responseData['data']['pagination']
              : null);
      if (pageContext is Map) {
        final tr =
            pageContext['totalrecords'] ??
            pageContext['total_records'] ??
            pageContext['totalRecords'] ??
            pageContext['total'];
        if (tr != null) {
          final parsed = int.tryParse(tr.toString());
          if (parsed != null && parsed >= 0) return parsed;
        }
      }
      final trDirect =
          responseData['totalrecords'] ??
          responseData['total_records'] ??
          responseData['totalRecords'] ??
          responseData['total'] ??
          (responseData['data'] is Map
              ? (responseData['data']['totalrecords'] ??
                    responseData['data']['total_records'] ??
                    responseData['data']['totalRecords'] ??
                    responseData['data']['total'])
              : null);
      if (trDirect != null) {
        final parsed = int.tryParse(trDirect.toString());
        if (parsed != null && parsed >= 0) return parsed;
      }
    }
    return 0;
  }

  List<ItemModel> _parseItems(dynamic responseData) {
    List rawItems = [];

    if (responseData is List) {
      rawItems = responseData;
    } else if (responseData is Map) {
      final map = Map<String, dynamic>.from(responseData);
      final dynamic dataField = map['data'];
      if (dataField is List) {
        rawItems = dataField;
      } else if (dataField is Map) {
        final dataMap = Map<String, dynamic>.from(dataField);
        if (dataMap['items'] is List) {
          rawItems = dataMap['items'] as List;
        } else if (dataMap['item'] is List) {
          rawItems = dataMap['item'] as List;
        } else if (dataMap['products'] is List) {
          rawItems = dataMap['products'] as List;
        } else if (dataMap['list'] is List) {
          rawItems = dataMap['list'] as List;
        } else if (dataMap['records'] is List) {
          rawItems = dataMap['records'] as List;
        } else if (dataMap['data'] is List) {
          rawItems = dataMap['data'] as List;
        } else {
          // Fallback: find any List of Maps inside data
          for (final val in dataMap.values) {
            if (val is List && val.isNotEmpty && val.first is Map) {
              rawItems = val;
              break;
            }
          }
        }
      } else if (map['items'] is List) {
        rawItems = map['items'] as List;
      } else if (map['item'] is List) {
        rawItems = map['item'] as List;
      } else if (map['products'] is List) {
        rawItems = map['products'] as List;
      } else if (map['list'] is List) {
        rawItems = map['list'] as List;
      }
    }

    final List<ItemModel> parsed = [];
    for (final entry in rawItems) {
      if (entry is Map) {
        try {
          parsed.add(ItemModel.fromJson(Map<String, dynamic>.from(entry)));
        } catch (_) {}
      }
    }
    return parsed;
  }

  /// Calls POST items/v1/list (ApiManager.itemList) with {"page": page, "perpage": perPage}.
  Future<ItemListResult> getItemListResult({
    int page = 1,
    int perPage = 10,
    String? token,
  }) async {
    final String activeToken = (token != null && token.trim().isNotEmpty)
        ? token.trim()
        : await AuthService.getAuthToken();

    if (activeToken.isEmpty) {
      return ItemListResult(
        items: [],
        hasMorePage: false,
        isTokenExpired: true,
      );
    }

    final String base = ApiManager.baseUrl.trim();
    final String endpoint = ApiManager.itemList.trim();
    final String targetUrl =
        base.endsWith('/') ? '$base$endpoint' : '$base/$endpoint';

    final Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $activeToken',
    };

    final Map<String, dynamic> payload = {
      "page": page,
      "perpage": perPage,
    };

    print(
      '[ItemService.getItemListResult] Calling $targetUrl with payload: ${jsonEncode(payload)}',
    );

    dynamic responseData;
    int? statusCode;

    if (kIsWeb) {
      try {
        final httpResponse = await http.post(
          Uri.parse(targetUrl),
          headers: requestHeaders,
          body: jsonEncode(payload),
        );
        statusCode = httpResponse.statusCode;

        print(
          '[ItemService.getItemListResult] http.post statusCode: $statusCode',
        );

        if (statusCode == 401 || statusCode == 403) {
          return ItemListResult(
            items: [],
            hasMorePage: false,
            isTokenExpired: true,
          );
        }

        if (statusCode >= 200 &&
            statusCode < 500 &&
            httpResponse.body.isNotEmpty) {
          responseData = jsonDecode(httpResponse.body);
        }
      } catch (e) {
        print('[ItemService.getItemListResult] http.post error: $e');
      }
    }

    if (responseData == null) {
      try {
        final response = await dio.post(
          endpoint,
          data: jsonEncode(payload),
          options: Options(
            contentType: Headers.jsonContentType,
            headers: requestHeaders,
          ),
        );
        statusCode = response.statusCode;
        if (response.data != null) {
          if (response.data is Map<String, dynamic> || response.data is List) {
            responseData = response.data;
          } else if (response.data is String) {
            responseData = jsonDecode(response.data);
          }
        }
      } on DioException catch (e) {
        statusCode = e.response?.statusCode;
        if (statusCode == 401 || statusCode == 403) {
          return ItemListResult(
            items: [],
            hasMorePage: false,
            isTokenExpired: true,
          );
        }
        if (e.response?.data != null) {
          if (e.response!.data is Map<String, dynamic> ||
              e.response!.data is List) {
            responseData = e.response!.data;
          } else if (e.response!.data is String) {
            try {
              responseData = jsonDecode(e.response!.data);
            } catch (_) {}
          }
        }
      } catch (e) {
        print('[ItemService.getItemListResult] dio.post error: $e');
      }
    }

    if (statusCode == 401 || statusCode == 403) {
      return ItemListResult(
        items: [],
        hasMorePage: false,
        isTokenExpired: true,
      );
    }

    if (responseData == null) {
      return ItemListResult(
        items: [],
        hasMorePage: false,
        message: 'No items found',
      );
    }

    String message = '';
    if (responseData is Map) {
      message = (responseData['message'] ?? responseData['msg'] ?? '')
          .toString();
      final msgLower = message.toLowerCase();
      if (msgLower.contains('token expired') ||
          msgLower.contains('unauthorized') ||
          msgLower.contains('invalid token')) {
        return ItemListResult(
          items: [],
          hasMorePage: false,
          isTokenExpired: true,
        );
      }
    }

    final parsedItems = _parseItems(responseData);
    final hasMore = _extractHasMorePage(
      responseData,
      fetchedCount: parsedItems.length,
      perPage: perPage,
    );
    int totalPages = _extractTotalPages(responseData);
    final totalRecords = _extractTotalRecords(responseData);

    if (totalRecords > 0 && totalPages <= 1 && perPage > 0) {
      totalPages = (totalRecords / perPage).ceil();
    }

    return ItemListResult(
      items: parsedItems,
      hasMorePage: hasMore,
      totalPages: totalPages > 0 ? totalPages : 1,
      totalRecords: totalRecords,
      message: message,
    );
  }

  /// Calls POST items/v1/get-by-key (ApiManager.itemDetails) with {"itemkey": itemKey}.
  Future<Map<String, dynamic>?> getItemDetails({
    required String itemKey,
    String? token,
  }) async {
    final cleanKey = itemKey.trim();
    if (cleanKey.isEmpty) return null;

    final String activeToken = (token != null && token.trim().isNotEmpty)
        ? token.trim()
        : await AuthService.getAuthToken();

    final String base = ApiManager.baseUrl.trim();
    final String endpoint = ApiManager.itemDetails.trim();
    final String targetUrl =
        base.endsWith('/') ? '$base$endpoint' : '$base/$endpoint';

    final Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $activeToken',
    };

    final Map<String, dynamic> payload = {"itemkey": cleanKey};

    print(
      '[ItemService.getItemDetails] Calling $targetUrl with payload: ${jsonEncode(payload)}',
    );

    dynamic responseData;

    if (kIsWeb) {
      try {
        final httpResponse = await http.post(
          Uri.parse(targetUrl),
          headers: requestHeaders,
          body: jsonEncode(payload),
        );

        print(
          '[ItemService.getItemDetails] http.post statusCode: ${httpResponse.statusCode}',
        );

        if (httpResponse.statusCode == 401 || httpResponse.statusCode == 403) {
          return {'_tokenExpired': true};
        }

        if (httpResponse.body.isNotEmpty) {
          responseData = jsonDecode(httpResponse.body);
        }
      } catch (e) {
        print('[ItemService.getItemDetails] http.post error: $e');
      }
    }

    if (responseData == null) {
      try {
        final response = await dio.post(
          endpoint,
          data: jsonEncode(payload),
          options: Options(
            contentType: Headers.jsonContentType,
            headers: requestHeaders,
          ),
        );
        if (response.statusCode == 401 || response.statusCode == 403) {
          return {'_tokenExpired': true};
        }
        if (response.data != null) {
          if (response.data is Map<String, dynamic>) {
            responseData = response.data;
          } else if (response.data is String) {
            responseData = jsonDecode(response.data);
          }
        }
      } on DioException catch (e) {
        if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
          return {'_tokenExpired': true};
        }
        if (e.response?.data != null) {
          if (e.response!.data is Map<String, dynamic>) {
            responseData = e.response!.data;
          } else if (e.response!.data is String) {
            try {
              responseData = jsonDecode(e.response!.data);
            } catch (_) {}
          }
        }
      } catch (e) {
        print('[ItemService.getItemDetails] dio.post error: $e');
      }
    }

    if (responseData is Map<String, dynamic>) {
      return responseData;
    } else if (responseData is Map) {
      return Map<String, dynamic>.from(responseData);
    }
    return null;
  }
}

class ItemListResult {
  final List<ItemModel> items;
  final bool hasMorePage;
  final bool isTokenExpired;
  final int totalPages;
  final int totalRecords;
  final String message;

  ItemListResult({
    required this.items,
    required this.hasMorePage,
    this.isTokenExpired = false,
    this.totalPages = 1,
    this.totalRecords = 0,
    this.message = '',
  });
}
