import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../models/product.dart';

class ProductController extends GetxController {
  var bannerUrl = ''.obs;
  var isLoading = false.obs;

  var allSections = <String, List<Product>>{}.obs;
  var additionalProducts = <Product>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadProducts();
  }

  Future<void> loadProducts() async {
    try {
      isLoading.value = true;

      final jsonString =
      await rootBundle.loadString('assets/json_files/use.json');
      final Map<String, dynamic>? data =
      jsonDecode(jsonString) as Map<String, dynamic>?;

      if (data == null || data.isEmpty) return;

      final eccomerceData = data['eccomerceJson'];
      if (eccomerceData is! Map<String, dynamic>) return;

      bannerUrl.value =
          eccomerceData['header']?['bannerImage']?.toString() ?? '';

      final sections = eccomerceData['sections'];
      if (sections is! List) return;

      for (var section in sections) {
        if (section is! Map<String, dynamic>) continue;
        final title = section['title']?.toString() ?? 'Unknown';
        final items = section['items'];
        if (items is! List) continue;

        final parsed = items
            .whereType<Map<String, dynamic>>()
            .map(Product.fromJson)
            .toList();

        allSections[title] = parsed;
      }

      final details = data['details'];
      final related = details?['relatedProducts'];
      if (related is List) {
        additionalProducts.assignAll(
          related
              .whereType<Map<String, dynamic>>()
              .map(Product.fromJson)
              .toList(),
        );
      }
    } catch (e, st) {
      print('Unexpected error: $e\n$st');
    } finally {
      isLoading.value = false;
    }
  }
}
