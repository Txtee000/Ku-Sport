import 'package:ku_sport/models/sportItem.dart';
import 'package:ku_sport/models/sportCategory.dart';
import '../data/facilityData.dart';
import '../data/equipmentData.dart';




/// แปลง start-end เป็น slot รายชั่วโมง
List<int> rangeToSlots(int start, int end) {
  return List<int>.generate(end - start, (i) => start + i);
}

List<SportItem> getSportItemsByCategory(SportCategory sportCategory){
      final List<SportItem> items = [
      ...facilityData.where((f) => f.sportId == sportCategory.categoryName.toLowerCase()),
      ...equipmentData.where((e) => e.sportId == sportCategory.categoryName.toLowerCase()),
    ];
    return items;
  }
  
  SportItem? getItemByItemId({required String itemId}){
    for(final facility in facilityData){
      if(facility.itemId == itemId){
        return facility;
      }
    }
    for(final equipment in equipmentData){
      if(equipment.itemId == itemId){
        return equipment;
      }
    }
    return null;
  }