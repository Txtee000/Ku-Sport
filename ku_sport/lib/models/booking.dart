import 'package:cloud_firestore/cloud_firestore.dart';
class Booking implements Comparable<Booking> {
  final String type;
  final String? docId;
  final DateTime? date; // booking date
  final int? startTime; // เวลาที่เริ่ม เช่น 13 (คือ 13.00)
  final int? endTime; // เวลาที่สิ้นสุดการจอง เหมือนเวลาเริ่ม
  final int quantity; // ใช้กับ equipment, place อาจเป็น 1 ตลอด
  final String? status; // pending_payment, expired, confirmed, cancelled, checked_in, complete

  Booking({
    this.type = "",
    this.docId = "",
    this.date = null,
    this.startTime = null,
    this.endTime = null,
    this.quantity = 1,
    this.status,
  });

  Booking copyWith({
    String? type,
    String? itemId,
    DateTime? date,
    int? startTime,
    int? endTime,
    int? quantity,
    String? status,
  }) {
    return Booking(
      type: type ?? this.type,
      docId: itemId ?? this.docId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      date: date ?? this.date,
      quantity: quantity ?? this.quantity,
      status: status ?? this.status,
    );
  }

  factory Booking.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Booking(
      docId: data['itemId'] ?? doc.id,
      type: data['type'] ?? "",
      // จัดการเรื่องวันที่: แปลงจาก Timestamp เป็น DateTime
      date: data['date'] != null ? (data['date'] as Timestamp).toDate() : null,
      startTime: data['startTime'],
      endTime: data['endTime'],
      quantity: data['quantity'] ?? 1,
      status: data['status']?.toString(),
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
