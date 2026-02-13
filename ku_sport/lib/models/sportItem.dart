abstract class SportItem {
  String get id;
  String get sportId;
  String get name;
  String get image;
  String get location;
  int get openTime;
  int get closeTime;
  List<int> get bookedTime;



  /// แปลง start-end เป็น slot รายชั่วโมง
  /// เช่น start=9 end=12 -> [9,10,11]
  List<int> rangeToSlots(int start, int end) {
    return List<int>.generate(end - start, (i) => start + i);
  }
  
  // ตรวจสอบช่วงเวลาที่ต้องการจอง ว่าว่างหรือไม่
  bool checkBookRange(int start, int end) {
    if (start >= end) return false;
    if (start < openTime) return false;
    if (end > closeTime) return false;

    final slots = rangeToSlots(start, end);
    return slots.every((h) => !bookedTime.contains(h));
  }

  /// เพิ่มการจองลง bookedTime
  void addBookingRange(int start, int end) {
    final slots = rangeToSlots(start, end);
    bookedTime.addAll(slots);
  }
}
