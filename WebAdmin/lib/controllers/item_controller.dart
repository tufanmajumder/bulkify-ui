import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:admin_app/models/item_model.dart';
import 'package:admin_app/service/auth_service.dart';
import 'package:admin_app/service/item_service.dart';
import 'package:admin_app/utils/widget_manager.dart';
import 'package:admin_app/views/item_details_screen.dart';

class ItemController extends GetxController {
  final ItemService _itemService = Get.put(ItemService());

  final RxList<ItemModel> items = <ItemModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool hasMorePage = false.obs;

  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;
  final RxBool isSearchingMode = false.obs;
  final RxInt currentPage = 1.obs;
  final RxInt rowsPerPage = 10.obs;
  final RxInt totalPagesFromApi = 1.obs;
  final RxInt totalRecordsFromApi = 0.obs;

  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchItems();
  }

  Future<void> fetchItems({int? page, int? perPage}) async {
    isLoading.value = true;
    errorMessage.value = '';
    final int targetPage = page ?? currentPage.value;
    final int targetPerPage = perPage ?? rowsPerPage.value;

    try {
      final token = await AuthService.getAuthToken();
      if (token.trim().isEmpty) {
        await _handleTokenExpired();
        return;
      }

      final result = await _itemService.getItemListResult(
        page: targetPage,
        perPage: targetPerPage,
        token: token,
      );

      if (result.isTokenExpired) {
        await _handleTokenExpired();
        return;
      }

      items.assignAll(result.items);
      if (result.items.isEmpty) {
        errorMessage.value = result.message.isNotEmpty
            ? result.message
            : 'No items found';
      } else {
        errorMessage.value = '';
      }

      currentPage.value = targetPage;
      rowsPerPage.value = targetPerPage;
      hasMorePage.value = result.hasMorePage;
      totalPagesFromApi.value = result.totalPages;
      totalRecordsFromApi.value = result.totalRecords;
    } catch (e) {
      errorMessage.value = 'Failed to load items';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _handleTokenExpired() async {
    await AuthService.clearAuthToken();
    WidgetManager.showAlertSnackBar('Session expired. Please log in again.');
    Get.offAllNamed('/login');
  }

  List<ItemModel> get filteredItems {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((item) {
      return item.name.toLowerCase().contains(q) ||
          item.sku.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q) ||
          item.status.toLowerCase().contains(q);
    }).toList();
  }

  List<ItemModel> get paginatedItems => filteredItems;

  bool get effectiveHasMorePage {
    if (searchQuery.value.isNotEmpty) {
      return (currentPage.value * rowsPerPage.value) < filteredItems.length;
    }
    return hasMorePage.value;
  }

  int get totalPages {
    if (isSearchingMode.value || searchQuery.value.isNotEmpty) {
      final count = filteredItems.length;
      if (count == 0) return 1;
      return (count / rowsPerPage.value).ceil();
    }
    if (totalPagesFromApi.value > 0) {
      return totalPagesFromApi.value;
    }
    if (!isLoading.value && hasMorePage.value) {
      return currentPage.value + 1;
    }
    return currentPage.value > 0 ? currentPage.value : 1;
  }

  List<int> get visiblePageNumbers {
    final maxPage = totalPages;
    if (maxPage <= 3) {
      return List.generate(maxPage > 0 ? maxPage : 1, (i) => i + 1);
    }
    final current = currentPage.value;
    int start = current - 1;
    int end = current + 1;
    if (start < 1) {
      start = 1;
      end = 3;
    } else if (end > maxPage) {
      end = maxPage;
      start = maxPage - 2;
    }
    final List<int> pages = [];
    for (int i = start; i <= end; i++) {
      pages.add(i);
    }
    return pages;
  }

  int get startEntryIndex => filteredItems.isEmpty
      ? 0
      : (currentPage.value - 1) * rowsPerPage.value + 1;

  int get endEntryIndex => filteredItems.isEmpty
      ? 0
      : (currentPage.value - 1) * rowsPerPage.value + filteredItems.length;

  void setSearchQuery(String query) {
    searchQuery.value = query;
    if (searchController.text != query) {
      searchController.text = query;
      searchController.selection = TextSelection.fromPosition(
        TextPosition(offset: searchController.text.length),
      );
    }
  }

  Future<void> refreshItems() async {
    if (isLoading.value || isRefreshing.value) return;
    isRefreshing.value = true;
    try {
      await fetchItems(page: currentPage.value);
    } finally {
      isRefreshing.value = false;
    }
  }

  void searchItems() {
    if (isLoading.value) return;
    final query = searchController.text.trim();
    searchQuery.value = query;
    isSearchingMode.value = query.isNotEmpty;
    currentPage.value = 1;
  }

  void clearSearchQuery() {
    searchController.clear();
    searchQuery.value = '';
    isSearchingMode.value = false;
    currentPage.value = 1;
    fetchItems(page: 1);
  }

  void setRowsPerPage(int rows) {
    if (rowsPerPage.value == rows) return;
    rowsPerPage.value = rows;
    currentPage.value = 1;
    fetchItems(page: 1, perPage: rows);
  }

  void setPage(int page) {
    if (isLoading.value || page == currentPage.value || page < 1) return;
    fetchItems(page: page);
  }

  void nextPage() {
    if (isLoading.value) return;
    if (effectiveHasMorePage || currentPage.value < totalPages) {
      fetchItems(page: currentPage.value + 1);
    }
  }

  void previousPage() {
    if (isLoading.value || currentPage.value <= 1) return;
    fetchItems(page: currentPage.value - 1);
  }

  void goToFirstPage() {
    if (isLoading.value || currentPage.value <= 1) return;
    fetchItems(page: 1);
  }

  void goToLastPage() {
    if (isLoading.value || currentPage.value >= totalPages) return;
    fetchItems(page: totalPages);
  }

  Future<void> viewItemDetails(ItemModel item) async {
    await Get.to(
      () => const ItemDetailsScreen(),
      arguments: item,
      routeName: '/item-details',
    );
  }
}
