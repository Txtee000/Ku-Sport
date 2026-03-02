import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_sport/models/sport_item.dart';
import 'package:ku_sport/providers/sport_category_provider.dart';
import 'package:ku_sport/service/sport_item_service.dart';

class SportItemNotifier extends StreamNotifier<List<SportItem>> {
  @override
  Stream<List<SportItem>> build() {
    final service = SportItemService();
    return service.fetchAllSportItems();
  }
}

final sportCategoryNotifierProvider =
    StreamNotifierProvider<SportItemNotifier, List<SportItem>>(() {
      return SportItemNotifier();
    });

// to get sport item in individual category
final sportItemFilterProvider =
    Provider.family<AsyncValue<List<SportItem>>, String>((ref, category) {
      final asyncItems = ref.watch(sportCategoryNotifierProvider);
      return asyncItems.whenData((items) {
        return items
            .where((item) => item.category == category)
            .toList(); // 4. Convert the Iterable back to a List
      });
    });

// get single sport item
final sportItemSingleProvider = Provider.family<SportItem, String>((
  ref,
  itemId,
) {
  final asyncItems = ref.watch(sportCategoryNotifierProvider);
  final realList = asyncItems.value ?? [];
  return realList.where((item) => item.itemId == itemId).first;
});
