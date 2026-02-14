import 'package:ku_sport/models/sportItem.dart';

class BookingRequest {
  final String type;
  final SportItem? item;
  final DateTime? date;
  final String startTime;
  final String endTime;
  final int quantity; // ใช้กับ equipment, place อาจเป็น 1 ตลอด

  BookingRequest({
    this.type = "", 
    this.item = null,
    this.date = null,
    this.startTime = "",
    this.endTime = "",
    this.quantity = 1,

  });
  BookingRequest copyWith({
    String? type,
    SportItem? item,
    DateTime? date,
    String? startTime,
    String? endTime,
    int? quantity,
  }){
    return BookingRequest(
      type: type ?? this.type,
      item: item ?? this.item,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      date: date ?? this.date,
      quantity: quantity ?? this.quantity,
    );
  }
}