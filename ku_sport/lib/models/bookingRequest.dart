import '';
class BookingRequest {
  final String type;
  final String itemId;
  final DateTime date = DateTime.now();
  final String startTime;
  final String endTime;
  final int quantity; // ใช้กับ equipment, place อาจเป็น 1 ตลอด

  BookingRequest({
    this.type = "",
    this.itemId = "",
    this.startTime = "",
    this.endTime = "",
    this.quantity = 1,

  });
  BookingRequest copyWith({
    String? type,
    String? itemId,
    DateTime? date,
    String? startTime,
    String? endTime,
    int? quantity,
  }){
    return BookingRequest(
      type: type ?? this.type,
      itemId: itemId ?? this.itemId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      quantity: quantity ?? this.quantity,
    );
  }
}