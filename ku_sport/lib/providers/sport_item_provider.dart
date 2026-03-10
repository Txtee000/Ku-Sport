import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_sport/models/sport_item.dart';
import 'package:ku_sport/providers/sport_category_provider.dart';
import 'package:ku_sport/service/sport_item_service.dart';

class SportItemNotifier extends StreamNotifier<List<SportItem>> {
  final service = SportItemService();
  @override
  Stream<List<SportItem>> build() {
    return service.fetchAllSportItems();
  }

  Future<void> updateItemFields({
    required String docId,
    required Map<String, dynamic> updates,
  }) async {
    try {
      await service.updateSportItemFields(docId, updates);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateItemImage({
    required File file,
    required String docId,
  }) async {
    try {
      await service.updateSportItemImage(file, docId);
    } catch (e) {
      rethrow;
    }
  }
}

final sportItemNotifierProvider =
    StreamNotifierProvider<SportItemNotifier, List<SportItem>>(() {
      return SportItemNotifier();
    });

// to get sport item in individual category
final sportItemFilterProvider =
    Provider.family<AsyncValue<List<SportItem>>, String>((ref, category) {
      final asyncItems = ref.watch(sportItemNotifierProvider);
      return asyncItems.whenData((items) {
        final filteredList = items
            .where((item) => item.category == category)
            .toList();
        filteredList.sort();
        return filteredList;
      });
    });

// get single sport item
final sportItemSingleProvider = Provider.family<SportItem?, String>((
  ref,
  docId,
) {
  final asyncItems = ref.watch(sportItemNotifierProvider);
  final realList = asyncItems.value ?? [];
  for (final item in realList) {
    if (item.docId == docId) {
      return item;
    }
  }
  return null;
});

final sportItemSingleProvider2 = Provider.family<AsyncValue<SportItem>, String>(
  (ref, docId) {
    final asyncItems = ref.watch(sportItemNotifierProvider);
    return asyncItems.whenData((items) {
      return items.firstWhere(
        (item) => item.docId == docId,
        orElse: () => throw Exception('Sport item with ID $docId not found'),
      );
    });
  },
);
