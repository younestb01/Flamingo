
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/database/app_database.dart';

class ClientsController extends GetxController {
  final TextEditingController searchController =
      TextEditingController();

  final RxList<Map<String, dynamic>> clients =
      <Map<String, dynamic>>[].obs;

  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadClients();
  }

  Future<void> loadClients() async {
    try {
      isLoading.value = true;

      final db = await AppDatabase.instance.database;

      final result = await db.query(
        'clients_table',
        orderBy: 'name COLLATE NOCASE ASC',
      );

      clients.assignAll(result);
    } catch (e) {
      debugPrint('Load Clients Error: $e');

      Get.snackbar(
        'خطأ',
        'تعذر تحميل قائمة الزبائن',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> searchClients(String value) async {
    searchQuery.value = value.trim();

    try {
      final db = await AppDatabase.instance.database;

      final query = value.trim();

      final result = await db.query(
        'clients_table',
        where: query.isEmpty
            ? null
            : 'name LIKE ? OR number LIKE ?',
        whereArgs: query.isEmpty
            ? null
            : ['%$query%', '%$query%'],
        orderBy: 'name COLLATE NOCASE ASC',
      );

      clients.assignAll(result);
    } catch (e) {
      debugPrint('Search Clients Error: $e');
    }
  }

  void clearSearch() {
    searchController.clear();
    searchClients('');
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
