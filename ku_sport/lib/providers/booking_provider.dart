import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/bookingRequest.dart';
import 'package:ku_sport/models/sportItem.dart';


class BookingNotifier extends Notifier<BookingRequest> {
  @override
  BookingRequest build() => BookingRequest();

  // ตั้งค่าการจอง
  void setType(String v) => state = state.copyWith(type: v);
  void setItem(SportItem v) => state = state.copyWith(item: v);
  void setDate(DateTime v) => state = state.copyWith(date: v);
  void setStartTime(String v) => state = state.copyWith(startTime: v);
  void setEndTime(String v) => state = state.copyWith(endTime: v);
  void setQuantity(int v) => state = state.copyWith(quantity: v);

  // รีเซ็ตข้อมูล
  void reset() => state = BookingRequest();
}

final bookingProvider = NotifierProvider<BookingNotifier, BookingRequest>(BookingNotifier.new);
