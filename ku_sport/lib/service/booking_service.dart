import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ku_sport/models/booking.dart';
import './sport_item_service.dart';
import '../providers/booking_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';



Future<List<int>> getAvailableTimeSlots(
  int start,
  int end,
  String itemId,
  DateTime date,
  String bookingType,
  int onPressedSectionTime,
  int? firstTimeSelected,
  int? lastTimeSelected,
) async {
  final fireStoreBookingService = FireStoreBookingService();
  final allTimeSlots = rangeToSlots(start, end);
  final now = DateTime.now();
  final selectedDate = DateTime(date.year, date.month, date.day);
  final today = DateTime(now.year, now.month, now.day);
  final isToday = selectedDate == today;
  final minSelectableStartHour =
      now.hour +
      ((now.minute > 0 || now.second > 0 || now.millisecond > 0) ? 1 : 0);
  final validTimeSlots = isToday
      ? allTimeSlots.where((time) => time >= minSelectableStartHour).toList()
      : allTimeSlots;
  final isEquipment = bookingType == "equipment";
  final bookedTime = isEquipment
      ? <int>[]
      : await fireStoreBookingService.getRangeBookedTime(itemId, date);

  // ถ้ากำลังเลือกเวลาเริ่มต้น
  if (onPressedSectionTime == 0) {
    // กรองเวลาที่ถูกจองออก และตัด slot สุดท้าย (ใช้เป็น endTime เท่านั้น)
    final notBookedStartSlots = validTimeSlots
        .where((time) => !bookedTime.contains(time) && time < end - 1)
        .toList();

    // ถ้ามีเวลาสิ้นสุดแล้ว
    if (lastTimeSelected != null) {
      // กรองเฉพาะเวลาที่ < เวลาสิ้นสุด
      final candidateSlots =
          notBookedStartSlots.where((t) => t < lastTimeSelected!).toList()
            ..sort();

      // หาเวลาที่ติดกับเวลาสิ้นสุด
      final availableSlots = <int>[];
      for (int time in candidateSlots) {
        final rangeToCheck = List.generate(
          lastTimeSelected! - time - 1,
          (i) => time + 1 + i,
        );

        final hasBookedInBetween = rangeToCheck.any(
          (t) => bookedTime.contains(t),
        );

        if (!hasBookedInBetween) {
          availableSlots.add(time);
        }
      }
      return availableSlots;
    }

    return notBookedStartSlots;
  }
  // ถ้ากำลังเลือกเวลาสิ้นสุด
  else {
    // ถ้ามีเวลาเริ่มต้นแล้ว
    if (firstTimeSelected != null) {
      // กรองเฉพาะเวลาที่ > เวลาเริ่มต้น
      final candidateSlots =
          validTimeSlots.where((t) => t > firstTimeSelected).toList()..sort();

      // หาเวลาที่ติดกับเวลาเริ่มต้น
      final availableSlots = <int>[];
      for (int time in candidateSlots) {
        final rangeToCheck = List.generate(
          time - firstTimeSelected! - 1,
          (i) => firstTimeSelected! + 1 + i,
        );

        final hasBookedInBetween = rangeToCheck.any(
          (t) => bookedTime.contains(t),
        );

        if (!hasBookedInBetween) {
          availableSlots.add(time);
        }
      }
      return availableSlots;
    }

    // ถ้ายังไม่ได้เลือกเวลาเริ่ม
    // กรองเฉพาะเวลาที่สามารถเป็นเวลาสิ้นสุดได้ต้องมีเวลาว่างอย่างน้อย 1 ชั่วโมงก่อนหน้า
    final availableEndSlots = <int>[];

    for (int time in validTimeSlots) {
      // เช็คว่ามีเวลาว่างก่อนหน้าหรือไม่
      if (time == start) {
        // ถ้าเป็นเวลาแรกสุด เช็คว่าถูกจองหรือไม่
        if (!bookedTime.contains(time)) {
          // ถ้าไม่ถูกจอง หมายความว่ามีช่องว่างก่อนหน้า (สามารถจองได้)
          availableEndSlots.add(time);
        }
        // ถ้าถูกจอง ไม่เพิ่มเข้า list (ไม่แสดง)
      } else {
        // ถ้าไม่ใช่เวลาแรก เช็คว่าเวลาก่อนหน้าว่างหรือไม่
        final prevTime = time - 1;
        if (!bookedTime.contains(prevTime)) {
          // มีเวลาว่างก่อนหน้า → เลือกเป็นเวลาสิ้นสุดได้
          availableEndSlots.add(time);
        }
      }
    }
    return availableEndSlots;
  }
}

class FireStoreBookingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // create
  Future<String?> addBooking(WidgetRef ref, String status) async {
    final form = ref.read(bookingProvider);

    try {
      DocumentReference docRef;

      DateTime now = DateTime.now();
      DateTime expirationTime = now.add(
        const Duration(minutes: 5),
      ); // payment countdown time
      Timestamp paymentExpiresAt = Timestamp.fromDate(expirationTime);

      if (status == 'pending_payment') {
        docRef = await _db.collection("booking").add({
          "itemId": form.itemId,
          "date": form.date,
          "startTime": form.startTime,
          "endTime": form.endTime,
          "quantity": form.quantity,
          "userId": FirebaseAuth.instance.currentUser!.uid,
          "type": form.type,
          "status": status,
          "paymentExpiresAt": paymentExpiresAt,
          "price": form.price,
          "payAttemptLeft": form.payAttemptLeft,
        });
      } else {
        docRef = await _db.collection("booking").add({
          "itemId": form.itemId,
          "date": form.date,
          "startTime": form.startTime,
          "endTime": form.endTime,
          "quantity": form.quantity,
          "userId": FirebaseAuth.instance.currentUser!.uid,
          "type": form.type,
          "status": status,
        });
      }

      return docRef.id;
    } catch (e) {
      print("Error adding booking: $e");
      return null;
    }
  }

  Future<bool> isTimeSlotAvailable({
  required String itemId,
  required DateTime selectedDate,
  required int requestedStartTime,
  required int requestedEndTime,
}) async {
  try {

    DateTime startOfDay = DateTime(selectedDate.year, selectedDate.month, selectedDate.day, 0, 0, 0);
    DateTime endOfDay = DateTime(selectedDate.year, selectedDate.month, selectedDate.day, 23, 59, 59);

    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection('bookings')
        .where('itemId', isEqualTo: itemId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
        .where('status', whereIn: ['confirmed', 'pending', 'checked_in']) 
        .get();


    for (var doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      
      int existingStart = data['startTime'];
      int existingEnd = data['endTime'];

      if (requestedStartTime < existingEnd && requestedEndTime > existingStart) {
        print('❌ เวลาทับซ้อนกับการจองคิวนี้: ${doc.id}');
        return false; 
      }
    }

    print('✅ เวลานี้ว่าง สามารถจองได้');
    return true;

  } catch (e) {
    print("Error checking time availability: $e");

    return false; 
  }
}

  // read
  // list booking เเบบ realtime
  Stream<List<Booking>> getBookingsStream(String docId, DateTime date) {
    final bookingStream = _db
        .collection("booking")
        .where("itemId", isEqualTo: docId)
        .where("date", isEqualTo: date)
        .where(
          "status",
          whereNotIn: ["expired", "cancelled", 'complete'],
        ) // not include expire and cancelled
        .snapshots();
    return bookingStream.map(
      (snapshot) => snapshot.docs
          .map((doc) => Booking.fromFirestore(doc, doc.id))
          .toList(),
    );
  }

  // list booking for userAccount เเบบ realtime
  Stream<List<Booking>> getBookingsFacilityForAccountStream(
    String itemId,
    DateTime date,
    String userId,
  ) {
    final bookingStream = _db
        .collection("booking")
        .where("type", isEqualTo: "facility")
        .where("userId", isEqualTo: userId)
        .where("itemId", isEqualTo: itemId)
        .where(
          "date",
          isEqualTo: Timestamp.fromDate(
            DateTime(date.year, date.month, date.day),
          ),
        )
        .snapshots();
    return bookingStream.map(
      (snapshot) => snapshot.docs
          .map((doc) => Booking.fromFirestore(doc, doc.id))
          .toList(),
    );
  }

  Stream<List<Booking>> getBookingsEquipmentForAccountStream(
    String itemId,
    DateTime date,
    String userId,
  ) {
    final bookingStream = _db
        .collection("booking")
        .where("type", isEqualTo: "equipment")
        .where("userId", isEqualTo: userId)
        .where("itemId", isEqualTo: itemId)
        .where(
          "date",
          isEqualTo: Timestamp.fromDate(
            DateTime(date.year, date.month, date.day),
          ),
        )
        .snapshots();
    return bookingStream.map(
      (snapshot) => snapshot.docs
          .map((doc) => Booking.fromFirestore(doc, doc.id))
          .toList(),
    );
  }

  Stream<List<Booking>> getBookingsForUserStream({
    required String userId,
    String? type,
  }) {
    Query<Map<String, dynamic>> query = _db
        .collection("booking")
        .where("userId", isEqualTo: userId);

    if (type != null && type.isNotEmpty) {
      query = query.where("type", isEqualTo: type);
    }

    return query.snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => Booking.fromFirestore(doc, doc.id))
          .toList();
      list.sort((a, b) {
        if (a.date == null && b.date == null) return 0;
        if (a.date == null) return 1;
        if (b.date == null) return -1;

        final dateCmp = b.date!.compareTo(a.date!);
        if (dateCmp != 0) return dateCmp;

        final aStart = a.startTime ?? -1;
        final bStart = b.startTime ?? -1;
        return bStart.compareTo(aStart);
      });
      return list;
    });
  }

  Future<List<int>> getRangeBookedTime(String itemId, DateTime date) async {
    final List<int> bookedTimeList = [];
    var bookingList = await _db
        .collection("booking")
        .where("itemId", isEqualTo: itemId)
        .where(
          "date",
          isEqualTo: Timestamp.fromDate(
            DateTime(date.year, date.month, date.day),
          ),
        )
        .get();

    for (var doc in bookingList.docs) {
      final b = Booking.fromFirestore(doc, doc.id);

      if (b.startTime == null || b.endTime == null) continue;
      if (b.status == 'expired' ||
          b.status == 'cancelled' ||
          b.status == 'complete')
        continue; // not show time that cancel or expired

      final List<int> slots = rangeToSlots(b.startTime!, b.endTime!);

      for (final h in slots) {
        if (!bookedTimeList.contains(h)) {
          bookedTimeList.add(h);
        }
      }
    }
    bookedTimeList.sort();
    return bookedTimeList;
  }

  Future<int> getBorrowedQuantity(String itemId, DateTime date) async {
    try {
      int borrowed = 0;
      var bookingList = await _db
          .collection("booking")
          .where("itemId", isEqualTo: itemId)
          .where(
            "date",
            isEqualTo: Timestamp.fromDate(
              DateTime(date.year, date.month, date.day),
            ),
          )
          .where("status", whereNotIn: ["expired", "cancelled", 'complete'])
          .get();

      for (var doc in bookingList.docs) {
        final b = Booking.fromFirestore(doc, doc.id);
        if (b.quantity != null) {
          borrowed += b.quantity;
        }
      }
      return borrowed;
    } catch (e) {
      print("Error getBorrowedQuantity: $e");
      rethrow;
    }
  }

  Future<void> updateBooking(String docId, Map<String, dynamic> updates) async {
    try {
      final documentReference = _db.collection('booking').doc(docId);
      await documentReference.update(updates);
    } catch (e) {
      print(e.toString());
    }
  }

  Future<Booking?> getSingleBooking(String docId) async {
    try {
      DocumentSnapshot doc = await _db.collection('booking').doc(docId).get();
      if (doc.exists) {
        return Booking.fromFirestore(doc, doc.id);
      }

      return null;
    } catch (e) {
      rethrow;
    }
  }

  Stream<Booking?> getSingleBookingStream(String docId) {
    return _db.collection('booking').doc(docId).snapshots().map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return Booking.fromFirestore(snapshot, snapshot.id);
      }

      return null;
    });
  }

  Future<List<Booking>> getBookingHistory(String itemId) async {
    final allowedStatuses = ['confirmed', 'checked_in', 'completed'];

    final snapshot = await _db
        .collection('booking')
        .where('itemId', isEqualTo: itemId)
        .where('status', whereIn: allowedStatuses) // <--- Add this
        .orderBy('date', descending: true)
        .orderBy('startTime', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      return Booking.fromFirestore(doc, doc.id);
    }).toList();
  }

  // check payment expire
  Future<void> clearExpiredBookings(DateTime currentTime) async {
    try {
      DateTime timeNow = DateTime.now();
      Timestamp timeNowTimestamp = Timestamp.fromDate(timeNow);

      QuerySnapshot expiredQuery = await _db
          .collection('booking')
          .where('status', isEqualTo: 'pending_payment')
          .where('paymentExpiresAt', isLessThan: timeNowTimestamp)
          .get();

      if (expiredQuery.docs.isEmpty) {
        return;
      }

      WriteBatch batch = _db.batch();

      for (var doc in expiredQuery.docs) {
        Timestamp dbDateTimestamp = doc.get('date');
        DateTime dbDate = dbDateTimestamp.toDate();

        bool isTargetBookingDate =
            dbDate.year == currentTime.year &&
            dbDate.month == currentTime.month &&
            dbDate.day == currentTime.day;

        if (isTargetBookingDate) {
          batch.update(doc.reference, {'status': 'expired'});
        }
      }

      await batch.commit();
    } catch (e) {
      print('Error clearing expired bookings: $e');
    }
  }

  // check payment expire
  Future<void> clearUserExpiredBookings(String userId) async {
    try {
      Timestamp currentTimestamp = Timestamp.now();

      QuerySnapshot expiredQuery = await _db
          .collection('booking')
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: 'pending_payment')
          .where('paymentExpiresAt', isLessThan: currentTimestamp)
          .get();

      if (expiredQuery.docs.isEmpty) {
        return;
      }

      WriteBatch batch = _db.batch();

      for (var doc in expiredQuery.docs) {
        batch.update(doc.reference, {'status': 'expired'});
      }

      await batch.commit();
    } catch (e) {
      print('Error clearing expired bookings for user $userId: $e');
    }
  }

  // check booking finish time
  Future<void> completeUserPastBookings(String userId) async {
    try {
      final now = DateTime.now();

      QuerySnapshot userActiveBookings = await _db
          .collection('booking')
          .where('userId', isEqualTo: userId)
          .where('status', whereIn: ['confirmed', 'checked_in'])
          .get();

      if (userActiveBookings.docs.isEmpty) return;

      WriteBatch batch = _db.batch();

      for (var doc in userActiveBookings.docs) {
        final data = doc.data() as Map<String, dynamic>;

        Timestamp? dateStamp = data['date'];
        int? endTimeHour = data['endTime'];

        if (dateStamp != null && endTimeHour != null) {
          DateTime bookingDate = dateStamp.toDate();

          DateTime exactEndTime = DateTime(
            bookingDate.year,
            bookingDate.month,
            bookingDate.day,
            endTimeHour,
          );

          if (now.isAfter(exactEndTime)) {
            batch.update(doc.reference, {'status': 'complete'});
          }
        }
      }

      await batch.commit();
    } catch (e) {
      print('Error completing user bookings: $e');
    }
  }

  // check booking finish time
  Future<void> completePastBookingsByDay(DateTime selectedDay) async {
    try {
      final now = DateTime.now();

      // 1. Create a DateTime for exactly midnight of the selected day
      DateTime targetDate = DateTime(
        selectedDay.year,
        selectedDay.month,
        selectedDay.day,
      );

      // 2. Query Firestore with a simple, lightning-fast 'isEqualTo'
      QuerySnapshot dayBookings = await _db
          .collection('booking')
          .where('date', isEqualTo: Timestamp.fromDate(targetDate))
          .get();

      if (dayBookings.docs.isEmpty) return;

      WriteBatch batch = _db.batch();

      for (var doc in dayBookings.docs) {
        final data = doc.data() as Map<String, dynamic>;

        // Filter the status in Dart
        String? status = data['status'];
        if (status != 'confirmed' && status != 'checked_in') {
          continue;
        }

        int? endTimeHour = data['endTime'];

        if (endTimeHour != null) {
          DateTime exactEndTime = DateTime(
            targetDate.year,
            targetDate.month,
            targetDate.day,
            endTimeHour,
          );

          if (now.isAfter(exactEndTime)) {
            batch.update(doc.reference, {'status': 'complete'});
          }
        }
      }

      await batch.commit();
    } catch (e) {
      print('Error completing bookings by day: $e');
    }
  }

  Future<void> updateUserBookingStatusByItemId(String itemId) async {
    try {
      WriteBatch batch = _db.batch();
      bool hasUpdates = false; // Keep track of whether we need to commit

      DateTime now = DateTime.now();
      Timestamp currentTimestamp = Timestamp.fromDate(now);

      QuerySnapshot expiredQuery = await _db
          .collection('booking')
          .where('itemId', isEqualTo: itemId)
          .where('status', isEqualTo: 'pending_payment')
          .where('paymentExpiresAt', isLessThan: currentTimestamp)
          .get();

      for (var doc in expiredQuery.docs) {
        batch.update(doc.reference, {'status': 'expired'});
        hasUpdates = true;
      }

      QuerySnapshot activeBookings = await _db
          .collection('booking')
          .where('itemId', isEqualTo: itemId)
          .where('status', whereIn: ['confirmed', 'checked_in'])
          .get();

      for (var doc in activeBookings.docs) {
        final data = doc.data() as Map<String, dynamic>;

        Timestamp? dateStamp = data['date'];
        int? endTimeHour = data['endTime'];

        if (dateStamp != null && endTimeHour != null) {
          DateTime bookingDate = dateStamp.toDate();

          DateTime exactEndTime = DateTime(
            bookingDate.year,
            bookingDate.month,
            bookingDate.day,
            endTimeHour,
          );

          if (now.isAfter(exactEndTime)) {
            batch.update(doc.reference, {'status': 'complete'});
            hasUpdates = true;
          }
        }
      }

      if (hasUpdates) {
        await batch.commit();
      }
    } catch (e) {
      print('Error updating booking statuses for item $itemId: $e');
    }
  }
}
