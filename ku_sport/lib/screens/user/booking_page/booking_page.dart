import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_sport/models/equipment.dart';
import 'package:ku_sport/models/booking.dart';
import 'package:ku_sport/providers/sport_item_provider.dart';
import 'package:ku_sport/service/booking_service.dart';
import '../../../providers/booking_provider.dart';
import '../../../controllers/booking_controller.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../service/block_date_service.dart';

class BookingItemPage extends ConsumerStatefulWidget {
  const BookingItemPage({super.key});

  @override
  ConsumerState<BookingItemPage> createState() => _BookingItemPageState();
}

class _BookingItemPageState extends ConsumerState<BookingItemPage> {
  late final DateTime _today; // เก็ย เวลาปัจจุบัน
  late final DateTime _firstDay;
  late final DateTime _lastDay;
  late DateTime _focusedDay;

  final blockDateService = BlockDateService();

  List<DateTime> _disabledDates = [];
  bool _isLoading = true; // loading status of calendar

  @override
  void initState() {
    super.initState();

    _today = DateTime.now();
    _firstDay = DateTime(_today.year, _today.month, _today.day);
    _lastDay = _firstDay.add(const Duration(days: 13));
    _focusedDay = _firstDay;

    _loadDisabledDatesForMonth(_focusedDay);
  }

  Future<void> _loadDisabledDatesForMonth(DateTime month) async {
    setState(() => _isLoading = true);

    List<DateTime> fetchedDates = await blockDateService
        .getDisabledDatesUsingTimestamp(
          ref.read(bookingProvider).itemId!,
          month.year,
          month.month,
        );

    setState(() {
      _disabledDates = fetchedDates;
      _isLoading = false;
    });
  }

  bool _isDayDisabled(DateTime day) {
    return _disabledDates.any((disabledDay) => isSameDay(disabledDay, day));
  }

  Widget calendar(WidgetRef ref) {
    if (_isLoading) {
      return Container(
        height: 300,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return TableCalendar(
      focusedDay: _focusedDay,
      firstDay: _firstDay,
      lastDay: _lastDay,
      calendarFormat: CalendarFormat.month,
      headerStyle: const HeaderStyle(
        titleCentered: true, // ให้หัวข้อเดือนอยู่ตรงกลาง
        formatButtonVisible: false, // ซ่อนปุ่มเปลี่ยน format (week/month)
        leftChevronIcon: const Icon(
          Icons.arrow_back,
          size: 18,
          color: Colors.grey,
        ),
        rightChevronIcon: const Icon(
          Icons.arrow_forward_outlined,
          size: 18,
          color: Colors.grey,
        ),
      ),
      enabledDayPredicate: (day) {
        final d = DateTime(
          day.year,
          day.month,
          day.day,
        ); // ตัดเวลาออกให้เปรียบเทียบง่าย
        return !d.isBefore(_firstDay) &&
            !d.isAfter(_lastDay) &&
            !_isDayDisabled(day); // อนุญาตเฉพาะวันในช่วง [firstDay, lastDay]
      },
      selectedDayPredicate: (day) =>
          ref.watch(bookingProvider).date != null &&
          isMatchDay(ref.watch(bookingProvider).date!, day),
      onDaySelected: (selectedDay, focusedDay) {
        // อัปเดตวันที่ที่เลือกใน bookingProvider

        ref
            .watch(bookingProvider.notifier)
            .setDate(
              DateTime(selectedDay.year, selectedDay.month, selectedDay.day),
            );
        _focusedDay = focusedDay;
      },
      calendarStyle: CalendarStyle(
        outsideDaysVisible: false,
        todayDecoration: BoxDecoration(
          color: Colors.green[100],
          shape: BoxShape.circle,
        ),
        todayTextStyle: const TextStyle(color: Colors.black),
        selectedDecoration: const BoxDecoration(
          // สีวันนี้
          color: Color.fromARGB(255, 255, 94, 83),
          shape: BoxShape.circle,
        ),
        selectedTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 16,
        ), // สีวันที่เลือก

        disabledTextStyle: TextStyle(
          color: Colors.grey.shade400,
          fontSize: 10,
        ), // สีวันกดไม่ได้
      ),
    );
  }

  Widget _section(WidgetRef ref) {
    final form = ref.watch(bookingProvider);
    final type = form.type;
    if (type == "facility") return _facilitySection(ref);
    if (type == "equipment") return _equipmentSection(ref);
    return const SizedBox.shrink();
  }

  Widget _facilitySection(WidgetRef ref) {
    final form = ref.watch(bookingProvider);
    final FireStoreBookingService fireStoreBookingService =
        FireStoreBookingService();

    if (form.itemId == null || form.date == null) {
      return const Center(child: CircularProgressIndicator());
    }

    fireStoreBookingService.clearExpiredBookings(form.date!);

    return StreamBuilder<List<Booking>>(
      stream: fireStoreBookingService.getBookingsStream(
        form.itemId!,
        form.date!,
      ),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Text('เกิดข้อผิดพลาด');
        if (snapshot.connectionState == ConnectionState.waiting)
          return Center(child: CircularProgressIndicator(),);

        List<Booking> bookingList = snapshot.data ?? [];
        return ListView.builder(
          itemCount: bookingList.length,
          itemBuilder: (context, index) {
            return _itemCard(context, bookingList[index], ref);
          },
        );
      },
    );
  }

  Widget _itemCard(BuildContext context, Booking booking, WidgetRef ref) {
    DateTime date = booking.date!;
    final formattedDate = DateTime(date.year, date.month, date.day);

    // แปลงเวลาให้เป็นรูปแบบ "HH:mm" (ถ้าเป็น 9 จะเป็น 09:00)
    String startTimeFormatted =
        "${booking.startTime!.toString().padLeft(2, '0')}:00";
    String endTimeFormatted =
        "${booking.endTime!.toString().padLeft(2, '0')}:00";

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 40, vertical: 8),
      padding: EdgeInsets.only(left: 20),
      height: 64,
      decoration: BoxDecoration(
        color: Colors.red[300],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Text(
            "${formattedDate.day}/${formattedDate.month}/${formattedDate.year}",
            style: TextStyle(
              fontSize: 18,
              color: const Color.fromARGB(255, 111, 7, 0),
            ),
          ),
          SizedBox(width: 40),
          Text(
            "${startTimeFormatted}",
            style: TextStyle(
              fontSize: 18,
              color: const Color.fromARGB(255, 111, 7, 0),
            ),
          ),
          SizedBox(width: 8),
          Text(
            "-",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color.fromARGB(255, 111, 7, 0),
            ),
          ),
          SizedBox(width: 8),
          Text(
            "${endTimeFormatted}",
            style: TextStyle(
              fontSize: 18,
              color: const Color.fromARGB(255, 111, 7, 0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _equipmentSection(WidgetRef ref) {
    final form = ref.watch(bookingProvider);
    final fireStoreBookingService = FireStoreBookingService();
    if (form.itemId == null || form.date == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final item = ref.watch(sportItemSingleProvider(form.itemId!));
    if (item == null || item is! Equipment) {
      return const Center(child: CircularProgressIndicator());
    }

    final count = form.quantity;
    return FutureBuilder<int>(
      future: fireStoreBookingService.getBorrowedQuantity(
        item.docId,
        form.date!,
      ),
      builder: (context, snapshot) {
        final borrowed = snapshot.data ?? 0;
        final available = item.quantity - borrowed;

        return Container(
          child: Column(
            children: [
              SizedBox(height: 16),
              Container(
                height: 64,
                width: 300,
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 221, 221, 221),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text("Total Equipment: ", style: TextStyle(fontSize: 18)),
                    Text(
                      "${available < 0 ? 0 : available} / ${item.quantity}",
                      style: TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  alignment: Alignment.bottomCenter,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        "Amount Equipment",
                        style: TextStyle(color: Colors.white, fontSize: 20),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: () {
                              decreaseCount(ref, count);
                            },
                            icon: Icon(
                              Icons.remove_circle_outline,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            "${count}",
                            style: TextStyle(fontSize: 32, color: Colors.white),
                          ),
                          SizedBox(width: 12),
                          IconButton(
                            onPressed: () {
                              increaseCount(ref, count);
                            },
                            icon: Icon(
                              Icons.add_circle_outline_sharp,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(bookingProvider);
    final itemId = form.itemId;
    final item = itemId == null
        ? null
        : ref.watch(sportItemSingleProvider(itemId));

    if (form.date == null) {
      Future.delayed(Duration.zero, () {
        final now = DateTime.now();

        ref
            .read(bookingProvider.notifier)
            .setDate(DateTime(now.year, now.month, now.day));
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Image.asset("assets/images/logoBar-white.png", width: 160),
        backgroundColor: Color.fromRGBO(47, 180, 113, 1),
        iconTheme: IconThemeData(
          color: Colors.white, // ✅ สีปุ่มย้อนกลับ
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back), // ไอคอนของปุ่มย้อนกลับ
          onPressed: () {
            Navigator.pop(context); // ใช้เพื่อย้อนกลับไปหน้าก่อนหน้า
          },
        ),
        actions: [
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (builder) {
                  return AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    title: Text('Description', style: TextStyle(fontSize: 20)),
                    content: item == null
                        ? CircularProgressIndicator()
                        : Text(
                            item.description,
                            style: TextStyle(fontSize: 15),
                          ),
                  );
                },
              );
            },
            icon: Icon(Icons.info_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.only(left: 16, right: 16, bottom: 16),
            child: calendar(ref),
          ),
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 48),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.35),
                    blurRadius: 6,
                    offset: Offset(0, -6), // เงาลงล่าง
                  ),
                ],
                image: DecorationImage(
                  image: AssetImage("assets/images/background2.png"),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                child: Column(
                  children: [
                    Center(
                      child: (form.itemId == null)
                          ? const CircularProgressIndicator()
                          : Builder(
                              builder: (context) {
                                if (item == null) {
                                  return const CircularProgressIndicator();
                                }
                                return Text(
                                  item.name,
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: Colors.black,
                                  ),
                                );
                              },
                            ),
                    ),

                    Expanded(child: _section(ref)),
                    SizedBox(height: 20),
                    GestureDetector(
                      onTap: () {
                        if (form.date == null || _isDayDisabled(form.date!)) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Can't booking on this day!!"),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        } else {
                          openBookingPopup(context, ref);
                        }
                      },
                      child: Container(
                        width: 240,
                        height: 60,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Color.fromRGBO(38, 114, 71, 1),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: const Color.fromARGB(
                                255,
                                255,
                                255,
                                255,
                              ).withOpacity(0.35), // สีเงา
                              offset: const Offset(0, 4), // เงาลงด้านล่าง
                              blurRadius: 4, // ความฟุ้ง
                              spreadRadius: 1, // การกระจายเงา
                            ),
                          ],
                        ),
                        child: Text(
                          "Booking",
                          style: TextStyle(fontSize: 24, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
