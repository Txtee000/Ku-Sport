import 'package:flutter/material.dart';
import 'package:ku_sport/providers/sport_item_provider.dart';
import '../providers/booking_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../screens/user/booking_page/booking_popup.dart';
import '../models/equipment.dart';
import '../service/sport_item_service.dart';
import '../service/booking_service.dart';


// -------------- calendar -------------- //
bool isMatchDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

// -------------- booking -------------- //
void increaseCount(WidgetRef ref, int count) {
  final form = ref.read(bookingProvider);
  Equipment item = ref.read(sportItemSingleProvider(form.docId!)) as Equipment;
  // Equipment item = getItemByItemId(itemId: form.itemId!) as Equipment;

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

// change later
void printValue(WidgetRef ref, int firstTimeSelected, int lastTimeSelected) {
  ref.read(bookingProvider.notifier).setStartTime(firstTimeSelected);
  ref.read(bookingProvider.notifier).setEndTime(lastTimeSelected);
  final form = ref.watch(bookingProvider);

  print("Item: ${form.docId}");
  print("Date: ${form.date}");
  print("Start time: ${form.startTime}");
  print("End time: ${form.endTime}");
  print("Quantity: ${form.quantity}");
  print("type: ${form.type}");
}


Future<void> createBooking(WidgetRef ref) async {
  final fireStoreBookingService = FireStoreBookingService();
  await fireStoreBookingService.addBooking(ref);
  ref.read(bookingProvider.notifier).reset();
}

Future<void> onBookingPressed(BuildContext context, WidgetRef ref) async{
  if (!isFormValid(ref)) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please fill in the form completely'),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );
  try {
    await createBooking(ref);

    if (!context.mounted) return;

    // ปิด dialog ก่อน
    Navigator.of(context, rootNavigator: true).pop();

    // แล้วค่อยไป Home
    Navigator.pop(context);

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


bool isFormValid(WidgetRef ref){
  if(ref.watch(bookingProvider).itemId == null) return false;
  if(ref.watch(bookingProvider).date == null) return false;
  if(ref.watch(bookingProvider).startTime == null) return false;
  if(ref.watch(bookingProvider).endTime == null) return false;
  if(ref.watch(bookingProvider).quantity == 0) return false;
  return true;
}