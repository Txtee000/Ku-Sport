import 'package:cloud_firestore/cloud_firestore.dart';

class Booking implements Comparable<Booking> {
  final String? docId;
  final String? userId;
  final String type;
  final String? itemId;
  final DateTime? date; // booking date
  final int? startTime; // เวลาที่เริ่ม เช่น 13 (คือ 13.00)
  final int? endTime; // เวลาที่สิ้นสุดการจอง เหมือนเวลาเริ่ม
  final int quantity; // ใช้กับ equipment, place อาจเป็น 1 ตลอด
  final String?
  status; // pending_payment, expired, confirmed, cancelled, checked_in, complete
  final Timestamp? paymentExpiresAt;
  final int? price;
  final int? payAttemptLeft;

  Booking({
    this.type = "",
    this.itemId = "",
    this.date = null,
    this.startTime = null,
    this.endTime = null,
    this.quantity = 1,
    this.status = "",
    this.docId = "",
    this.paymentExpiresAt = null,
    this.userId = "",
    this.price = 0,
    this.payAttemptLeft = 2,
  });

  Booking copyWith({
    String? type,
    String? itemId,
    DateTime? date,
    int? startTime,
    int? endTime,
    int? quantity,
    String? status,
    String? docId,
    Timestamp? paymentExpiresAt,
    String? userId,
    int? price,
    int? payAttemptLeft,
  }) {
    return Booking(
      type: type ?? this.type,
      itemId: itemId ?? this.itemId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      date: date ?? this.date,
      quantity: quantity ?? this.quantity,
      status: status ?? this.status,
      docId: docId ?? this.docId,
      paymentExpiresAt: paymentExpiresAt ?? this.paymentExpiresAt,
      userId: userId ?? this.userId,
      price: price ?? this.price,
      payAttemptLeft: payAttemptLeft ?? this.payAttemptLeft,
    );
  }

  factory Booking.fromFirestore(DocumentSnapshot doc, String docId) {
    final data = doc.data() as Map<String, dynamic>;

    return Booking(
      docId: docId,
      itemId: data['itemId'] ?? "",
      type: data['type'] ?? "",
      // จัดการเรื่องวันที่: แปลงจาก Timestamp เป็น DateTime
      date: data['date'] != null ? (data['date'] as Timestamp).toDate() : null,
      startTime: data['startTime'],
      endTime: data['endTime'],
      quantity: data['quantity'] ?? 1,
      status: data['status'] ?? "",
      paymentExpiresAt: data['paymentExpiresAt'],
      userId: data['userId'] ?? "",
      price: data['price'] ?? 0,
      payAttemptLeft: data['payAttemptLeft'] ?? 2,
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
