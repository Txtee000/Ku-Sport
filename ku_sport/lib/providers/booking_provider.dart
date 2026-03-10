import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/booking.dart';

class BookingNotifier extends Notifier<Booking> {
  @override
  Booking build() => Booking();

  // ตั้งค่าการจอง
  void setType(String v) => state = state.copyWith(type: v);
  void setItemId(String v) => state = state.copyWith(itemId: v);
  void setDate(DateTime v) => state = state.copyWith(date: v);
  void setStartTime(int? v) => state = state.copyWith(startTime: v);
  void setEndTime(int? v) => state = state.copyWith(endTime: v);
  void setQuantity(int v) => state = state.copyWith(quantity: v);
  void setPrice(int v) => state = state.copyWith(price: v);

  // รีเซ็ตข้อมูล
  void reset() => state = Booking();
}

final bookingProvider = NotifierProvider<BookingNotifier, Booking>(
  BookingNotifier.new,
);
