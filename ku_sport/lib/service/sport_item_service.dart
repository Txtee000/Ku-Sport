import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:ku_sport/models/equipment.dart';
import 'package:ku_sport/models/facility.dart';
import 'package:ku_sport/models/sport_item.dart';

class SportItemService {
  final database = FirebaseFirestore.instance;
  final storage = FirebaseStorage.instance;

  Stream<List<SportItem>> fetchAllSportItems() {
    return database.collection('sport_item').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => SportItem.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Future<void> updateSportItemFields(
    String docId,
    Map<String, dynamic> updates,
  ) async {
    try {
      final documentReference = database.collection('sport_item').doc(docId);
      await documentReference.update(updates);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateSportItemImage(File file, String docId) async {
    try {
      final fileName = 'sportItem_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = storage.ref().child('sportItem/$fileName');
      final task = await ref.putFile(
        file,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      await updateSportItemFields(docId, {'image': task.ref.getDownloadURL()});
    } catch (e) {
      rethrow;
    }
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
