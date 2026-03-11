import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ku_sport/models/booking.dart';
import './sport_item_service.dart';
import '../providers/booking_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BookingSlotUnavailableException implements Exception {
  final String message;
  final String code;
  BookingSlotUnavailableException(
    this.message, {
    this.code = 'SLOT_UNAVAILABLE',
  });

  @override
  String toString() => message;
}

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
  static const Set<String> _slotHoldingStatuses = {
    'pending_payment',
    'confirmed',
    'checked_in',
  };

  String _dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y$m$d';
  }

  String _slotDocId(String itemId, DateTime date, int hour) {
    return '${itemId}_${_dateKey(date)}_${hour.toString().padLeft(2, '0')}';
  }

  bool _isSlotHoldingStatus(String? status) =>
      _slotHoldingStatuses.contains(status ?? '');

  Future<void> _releaseSlotsForBookingTx(
    Transaction tx,
    Booking booking,
  ) async {
    if (booking.docId == null ||
        booking.docId!.isEmpty ||
        booking.itemId == null ||
        booking.itemId!.isEmpty ||
        booking.date == null ||
        booking.startTime == null ||
        booking.endTime == null) {
      return;
    }

    final itemId = booking.itemId!;
    final bookingDate = DateTime(
      booking.date!.year,
      booking.date!.month,
      booking.date!.day,
    );
    final slots = rangeToSlots(booking.startTime!, booking.endTime!);
    final reservedQty = booking.type == 'equipment' ? booking.quantity : 1;
    final slotCollection = _db.collection('booking_slot_locks');
    final slotRefs = <int, DocumentReference<Map<String, dynamic>>>{};
    final slotSnaps = <int, DocumentSnapshot<Map<String, dynamic>>>{};

    for (final hour in slots) {
      final slotRef = slotCollection.doc(_slotDocId(itemId, bookingDate, hour));
      slotRefs[hour] = slotRef;
      slotSnaps[hour] = await tx.get(slotRef);
    }

    for (final hour in slots) {
      final slotRef = slotRefs[hour]!;
      final slotSnap = slotSnaps[hour]!;
      if (!slotSnap.exists) {
        continue;
      }

      final slotData = slotSnap.data() as Map<String, dynamic>? ?? {};
      final used = (slotData['used'] as num?)?.toInt() ?? 0;
      final rawReservations = slotData['reservations'];
      final reservations = rawReservations is Map
          ? Map<String, dynamic>.from(rawReservations)
          : <String, dynamic>{};
      final currentReserved =
          (reservations[booking.docId] as num?)?.toInt() ?? reservedQty;
      final nextUsed = (used - currentReserved) < 0
          ? 0
          : (used - currentReserved);
      reservations.remove(booking.docId);

      if (nextUsed == 0 && reservations.isEmpty) {
        tx.delete(slotRef);
      } else {
        tx.set(slotRef, {
          'used': nextUsed,
          'reservations': reservations,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    }
  }

  // create
  Future<String?> addBooking(WidgetRef ref, String status) async {
    final form = ref.read(bookingProvider);

    try {
      if (form.itemId == null ||
          form.itemId!.isEmpty ||
          form.date == null ||
          form.startTime == null ||
          form.endTime == null) {
        throw BookingSlotUnavailableException('Incomplete booking form');
      }

      final itemId = form.itemId!;
      final bookingDate = DateTime(
        form.date!.year,
        form.date!.month,
        form.date!.day,
      );
      final slots = rangeToSlots(form.startTime!, form.endTime!);
      if (slots.isEmpty) {
        throw BookingSlotUnavailableException('Invalid booking time range');
      }
      final reserveQty = form.type == 'equipment' ? form.quantity : 1;
      final userId = FirebaseAuth.instance.currentUser!.uid;
      final bookingRef = _db.collection("booking").doc();
      final slotCollection = _db.collection('booking_slot_locks');
      int slotCapacity = 1;

      DateTime now = DateTime.now();
      DateTime expirationTime = now.add(
        const Duration(minutes: 5),
      ); // payment countdown time
      Timestamp paymentExpiresAt = Timestamp.fromDate(expirationTime);

      if (form.type == 'equipment') {
        final itemSnap = await _db.collection('sport_item').doc(itemId).get();
        if (!itemSnap.exists) {
          throw BookingSlotUnavailableException('Sport item not found');
        }
        slotCapacity = (itemSnap.data()?['quantity'] as num?)?.toInt() ?? 0;
        if (slotCapacity <= 0 || reserveQty > slotCapacity) {
          throw BookingSlotUnavailableException(
            'Not enough equipment stock for this time',
          );
        }
      }

      await _db.runTransaction((tx) async {
        final slotRefs = <int, DocumentReference<Map<String, dynamic>>>{};
        final slotSnaps = <int, DocumentSnapshot<Map<String, dynamic>>>{};

        for (final hour in slots) {
          final slotRef = slotCollection.doc(
            _slotDocId(itemId, bookingDate, hour),
          );
          slotRefs[hour] = slotRef;
          slotSnaps[hour] = await tx.get(slotRef);
        }

        for (final hour in slots) {
          final slotRef = slotRefs[hour]!;
          final slotSnap = slotSnaps[hour]!;
          final slotData = slotSnap.data() as Map<String, dynamic>? ?? {};
          final used = (slotData['used'] as num?)?.toInt() ?? 0;
          final capacity =
              (slotData['capacity'] as num?)?.toInt() ?? slotCapacity;

          if (used + reserveQty > capacity) {
            throw BookingSlotUnavailableException(
              'This time slot was just booked by another user',
            );
          }

          final rawReservations = slotData['reservations'];
          final reservations = rawReservations is Map
              ? Map<String, dynamic>.from(rawReservations)
              : <String, dynamic>{};
          reservations[bookingRef.id] = reserveQty;

          tx.set(slotRef, {
            'itemId': itemId,
            'date': Timestamp.fromDate(bookingDate),
            'dateKey': _dateKey(bookingDate),
            'hour': hour,
            'type': form.type,
            'capacity': capacity,
            'used': used + reserveQty,
            'reservations': reservations,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }

        final bookingData = <String, dynamic>{
          "itemId": itemId,
          "date": bookingDate,
          "startTime": form.startTime,
          "endTime": form.endTime,
          "quantity": form.quantity,
          "userId": userId,
          "type": form.type,
          "status": status,
        };
        if (status == 'pending_payment') {
          bookingData['paymentExpiresAt'] = paymentExpiresAt;
          bookingData['price'] = form.price;
          bookingData['payAttemptLeft'] = form.payAttemptLeft;
        }

        tx.set(bookingRef, bookingData);
      });

      return bookingRef.id;
    } on BookingSlotUnavailableException {
      rethrow;
    } catch (e) {
      throw Exception('Error adding booking: $e');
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
      final bookingRef = _db.collection('booking').doc(docId);
      await _db.runTransaction((tx) async {
        final bookingSnap = await tx.get(bookingRef);
        if (!bookingSnap.exists) return;

        final currentBooking = Booking.fromFirestore(
          bookingSnap,
          bookingSnap.id,
        );
        final currentStatus = currentBooking.status;
        final nextStatus = updates['status']?.toString() ?? currentStatus;
        final shouldReleaseSlots =
            _isSlotHoldingStatus(currentStatus) &&
            !_isSlotHoldingStatus(nextStatus);

        if (shouldReleaseSlots) {
          await _releaseSlotsForBookingTx(tx, currentBooking);
        }

        tx.update(bookingRef, updates);
      });
    } catch (e) {
      print('Error update booking $docId: $e');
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

  Future<void> clearExpiredBookings(DateTime currentTime) async {
    try {
      Timestamp currentTimestamp = Timestamp.fromDate(currentTime);

      QuerySnapshot expiredQuery = await _db
          .collection('booking')
          .where(
            'status',
            isEqualTo: 'pending_payment',
          ) // Only look at pending ones
          .where(
            'paymentExpiresAt',
            isLessThan: currentTimestamp,
          ) // Where time is up
          .get();

      if (expiredQuery.docs.isEmpty) {
        return;
      }

      for (var doc in expiredQuery.docs) {
        await updateBooking(doc.id, {'status': 'expired'});
      }
    } catch (e) {
      print('Error clearing expired bookings: $e');
    }
  }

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

      for (var doc in expiredQuery.docs) {
        await updateBooking(doc.id, {'status': 'expired'});
      }
    } catch (e) {
      print('Error clearing expired bookings for user $userId: $e');
    }
  }

  Future<void> completeUserPastBookings(String userId) async {
    try {
      final now = DateTime.now();

      QuerySnapshot userActiveBookings = await _db
          .collection('booking')
          .where('userId', isEqualTo: userId)
          .where('status', whereIn: ['confirmed', 'checked_in'])
          .get();

      if (userActiveBookings.docs.isEmpty) return;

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
            await updateBooking(doc.id, {'status': 'complete'});
          }
        }
      }
    } catch (e) {
      print('Error completing user bookings: $e');
    }
  }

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
            await updateBooking(doc.id, {'status': 'complete'});
          }
        }
      }
    } catch (e) {
      print('Error completing bookings by day: $e');
    }
  }
}
