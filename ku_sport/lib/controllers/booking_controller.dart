import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ku_sport/models/facility.dart';
import 'package:ku_sport/providers/sport_item_provider.dart';
import 'package:ku_sport/screens/user/payment_page.dart';
import '../providers/booking_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../screens/user/booking_page/booking_popup.dart';
import '../models/equipment.dart';
import '../service/booking_service.dart';

// -------------- calendar -------------- //
bool isMatchDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

// -------------- booking -------------- //
void increaseCount(WidgetRef ref, int count) {
  final form = ref.read(bookingProvider);
  if (form.itemId == null) return;
  final item = ref.read(sportItemSingleProvider(form.itemId!));
  if (item is! Equipment) return;

  // ตรวจสอบจำนวนอุปกรณ์ที่เหลือ
  if (count >= item.quantity) return; // ถ้ามากกว่าหรือเท่ากับ stock
  ref.read(bookingProvider.notifier).setQuantity(count + 1); // อัพเดตจำนวน
}

// ฟังก์ชันลดจำนวน
void decreaseCount(WidgetRef ref, int count) {
  if (count <= 1) return; // ถ้าต่ำกว่าหรือเท่ากับ 1 จะไม่ลด
  ref.read(bookingProvider.notifier).setQuantity(count - 1); // อัพเดตจำนวน
}

// -------------- booking pop up -------------- //
void openBookingPopup(BuildContext context, WidgetRef ref) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white, // ให้เราใส่โค้งเอง
    builder: (_) {
      return Container(height: 624, child: TimeSelectedPopup());
    },
  );
}

int calculatePrice(int pricePerHour, int startTime, int endTine) {
  int hour = endTine - startTime;
  return pricePerHour * hour;
}

// change later
void printValue(WidgetRef ref) {
  final form = ref.watch(bookingProvider);
  print(FirebaseAuth.instance.currentUser!);

  print("Item: ${form.itemId}");
  print("Date: ${form.date}");
  print("Start time: ${form.startTime}");
  print("End time: ${form.endTime}");
  print("Quantity: ${form.quantity}");
  print("type: ${form.type}");
}

Future<String> createBooking(WidgetRef ref, String status) async {
  final fireStoreBookingService = FireStoreBookingService();
  final bookingId = await fireStoreBookingService.addBooking(ref, status);
  if (bookingId == null) {
    throw Exception('Booking was not created');
  }
  return bookingId;
}

Future<void> onBookingPressed(BuildContext context, WidgetRef ref) async {
  print("Waiting for add booking...");
  final booking = ref.read(bookingProvider);
  var item = ref.read(sportItemSingleProvider(booking.itemId!));

  if (!isFormValid(ref) ||
      booking.startTime == null ||
      booking.endTime == null) {
    print("Error");
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Error: Please fill in all required fields.'),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PopScope(
      // ใช้ PopScope กัน User กด Back บน Android
      canPop: false,
      child: Center(child: CircularProgressIndicator()),
    ),
  );
  try {
    final String bookingId; // get booking id after create booking

    if (booking.type == 'facility') {
      item = item as Facility;
      ref
          .read(bookingProvider.notifier)
          .setPrice(
            calculatePrice(
              item.pricePerHour,
              booking.startTime!,
              booking.endTime!,
            ),
          );
      bookingId = await createBooking(ref, 'pending_payment');
    } else {
      bookingId = await createBooking(ref, 'confirmed');
    }

    if (!context.mounted) return;

    // ปิด dialog ก่อน
    Navigator.of(context, rootNavigator: true).pop();

    if (booking.type == 'facility') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (builder) {
            return Payment(bookingId: bookingId, name: item!.name);
          },
        ),
      );
    } else {
      // if this is equipment
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking Success!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
      Navigator.pop(context);

      ref.read(bookingProvider.notifier).reset();
    }
  } on BookingSlotUnavailableException catch (e) {
    if (!context.mounted) return;

    // ปิด dialog
    Navigator.of(context, rootNavigator: true).pop();

    final message = e.code == 'SLOT_UNAVAILABLE'
        ? 'This time slot is no longer available. Please select a different time.'
        : e.message;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  } catch (e) {
    if (!context.mounted) return;

    // ปิด dialog
    Navigator.of(context, rootNavigator: true).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Booking failed: $e'),
        backgroundColor: Colors.red,
      ),
    );
    
  }
}

bool isFormValid(WidgetRef ref) {
  if (ref.read(bookingProvider).itemId == null) return false;
  if (ref.read(bookingProvider).date == null) return false;
  if (ref.read(bookingProvider).startTime == null) return false;
  if (ref.read(bookingProvider).endTime == null) return false;
  if (ref.read(bookingProvider).quantity == 0) return false;
  return true;
}
