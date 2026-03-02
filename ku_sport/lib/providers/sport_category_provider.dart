import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_sport/models/sport_category.dart';
import 'package:ku_sport/service/sport_category_service.dart';

class SportCategoryNotifier extends StreamNotifier<List<SportCategory>> {
  @override
  Stream<List<SportCategory>> build() {
    return _fetchSportCategoryData();
  }

  Stream<List<SportCategory>> _fetchSportCategoryData() {
    final service = SportCategoryService();
    return service.fetchStreamSportCategory();
  }
}

final sportCategoryNotifier =
    StreamNotifierProvider<SportCategoryNotifier, List<SportCategory>>(() {
      return SportCategoryNotifier();
    });
