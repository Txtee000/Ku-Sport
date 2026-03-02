class Booking implements Comparable<Booking> {
  final String type;
  final String? itemId;
  final DateTime? date; // booking date
  final int? startTime; // เวลาที่เริ่ม เช่น 13 (คือ 13.00)
  final int? endTime; // เวลาที่สิ้นสุดการจอง เหมือนเวลาเริ่ม
  final int quantity; // ใช้กับ equipment, place อาจเป็น 1 ตลอด

  Booking({
    this.type = "",
    this.itemId = "",
    this.date = null,
    this.startTime = null,
    this.endTime = null,
    this.quantity = 1,
  });
  Booking copyWith({
    String? type,
    String? itemId,
    DateTime? date,
    int? startTime,
    int? endTime,
    int? quantity,
  }) {
    return Booking(
      type: type ?? this.type,
      itemId: itemId ?? this.itemId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      date: date ?? this.date,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  int compareTo(Booking other) {
    if (this.date!.isBefore(other.date!)) {
      return -1;
    } else if (this.date!.isAfter(other.date!)) {
      return 1;
    }
    if (this.startTime! < other.startTime!) {
      return -1;
    } else if (this.startTime! > other.startTime!) {
      return 1;
    }
    return 0; // เท่ากัน
  }
}
