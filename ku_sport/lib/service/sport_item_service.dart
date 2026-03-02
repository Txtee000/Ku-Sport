import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ku_sport/models/equipment.dart';
import 'package:ku_sport/models/facility.dart';
import 'package:ku_sport/models/sport_item.dart';
import 'package:ku_sport/models/sport_category.dart';
import '../data/facility_data.dart';
import '../data/equipment_data.dart';
import 'package:async/async.dart';

class SportItemService {
  final database = FirebaseFirestore.instance;

  Stream<List<SportItem>> fetchAllSportItems() {
    final facilities = database.collection('facilities').snapshots();

    final equipment = database.collection('equipment').snapshots();

    return StreamZip([facilities, equipment]).map((snapshotList) {
      return [
        ...snapshotList[0].docs.map((doc) => Facility.fromMap(doc.data())),
        ...snapshotList[1].docs.map((doc) => Equipment.fromMap(doc.data())),
      ];
    });
  }
}

/// แปลง start-end เป็น slot รายชั่วโมง
List<int> rangeToSlots(int start, int end) {
  return List<int>.generate(end - start, (i) => start + i);
}
//
// List<SportItem> getSportItemsByCategory(SportCategory sportCategory) {
//   final List<SportItem> items = [
//     ...facilityData.where(
//       (f) => f.category == sportCategory.categoryName.toLowerCase(),
//     ),
//     ...equipmentData.where(
//       (e) => e.category == sportCategory.categoryName.toLowerCase(),
//     ),
//   ];
//   return items;
// }

// SportItem? getItemByItemId({required String itemId}) {
//   for (final facility in facilityData) {
//     if (facility.itemId == itemId) {
//       return facility;
//     }
//   }
//   for (final equipment in equipmentData) {
//     if (equipment.itemId == itemId) {
//       return equipment;
//     }
//   }
//   return null;
// }
