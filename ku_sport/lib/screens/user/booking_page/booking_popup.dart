import 'package:flutter/material.dart';
import 'package:ku_sport/providers/sport_item_provider.dart';
import '../../../providers/booking_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../service/sport_item_service.dart';
import '../../../models/sport_item.dart';
import '../../../service/booking_service.dart';
import '../../../controllers/booking_controller.dart';

class TimeSelectedPopup extends ConsumerStatefulWidget {
  TimeSelectedPopup({super.key});

  @override
  ConsumerState<TimeSelectedPopup> createState() => _TimeSelectedPopupState();
}

class _TimeSelectedPopupState extends ConsumerState<TimeSelectedPopup> {
  int onPressedSectionTime =
      0; // เก็บว่าเลือก section ซ้ายหรือขวา (0 = left, 1 = right)
  int onPressedTimeSlotStatus =
      0; // เก็บสถานะการเลือกช่วงเวลา (0 = ยังไม่ได้เลือก, 1 = เลือกแล้ว)

  int onPressedTimeSlotValue = 0; // เก็บค่าช่วงเวลาที่เลือก

  int? firstTimeSelected; // เก็บค่าเวลาเริ่มต้นจอง
  int? lastTimeSelected; // เก็บค่าเวลาสิ้นสุดจอง

  // ช่วงเวลาในการจอง
  Widget _buildTimeSlotGrid(int start, int end, WidgetRef ref) {
    final form = ref.watch(bookingProvider);

    List<int> timeSlot = getAvailableTimeSlots(
      start,
      end,
      form.itemId!,
      form.date!,
      onPressedSectionTime,
      firstTimeSelected,
      lastTimeSelected,
    ); // ช่วงเวลาที่เลือกได้ (กรองเวลาที่ถูกจองออกแล้ว)
    // list time slot
    return Container(
      alignment: Alignment.center,
      padding: EdgeInsets.all(8),
      color: Color.fromARGB(255, 224, 224, 224),
      child: (timeSlot.length == 0)
          ? Container(child: Text("Dont have time booking"))
          : GridView.builder(
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: 52,
              ),
              itemCount: timeSlot.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    _onPressedTimeSlot(timeSlot[index]);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: (timeSlot[index] == onPressedTimeSlotValue)
                          ? Colors.green
                          : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: SizedBox(
                      child: Text(
                        '${timeSlot[index]}:00',
                        style: TextStyle(
                          color: (timeSlot[index] == onPressedTimeSlotValue)
                              ? Colors.white
                              : Colors.black,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  // การเลือก section เวลาซ้ายขวา
  Widget _buildTimeSelector(Color colorSelected, String section) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 48, vertical: 12),
      decoration: BoxDecoration(
        color: Color.fromARGB(255, 224, 224, 224),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorSelected, width: 4.0),
      ),
      alignment: Alignment.center,
      child: SizedBox(child: _buildDisplayTime(section)),
    );
  }

  // show date
  Widget _buildDisplayDate(WidgetRef ref) {
    final date = ref.watch(bookingProvider).date!;
    final d = DateTime(date.year, date.month, date.day);
    return Center(
      child: Container(
        width: 300,
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Color.fromARGB(255, 224, 224, 224),
        ),
        padding: EdgeInsets.only(left: 12),
        alignment: Alignment.centerLeft,

        child: Text("${d.day}/${d.month}/${d.year}"),
      ),
    );
  }

  // เเสดงเวลา
  Widget _buildDisplayTime(String section) {
    if (section == "left") {
      final t = firstTimeSelected;
      if (t == null) {
        return Text("00:00", style: TextStyle(fontSize: 18));
      } else {
        return Text(
          "${firstTimeSelected.toString().padLeft(2, '0')}:00",
          style: TextStyle(fontSize: 18),
        );
      }
    } else {
      final t = lastTimeSelected;
      if (t == null) {
        return Text("00:00", style: TextStyle(fontSize: 18));
      } else {
        return Text(
          "${lastTimeSelected.toString().padLeft(2, '0')}:00",
          style: TextStyle(fontSize: 18),
        );
      }
    }
  }

  // เก็บค่าเวลาการจอง + change bg to green
  void _onPressedTimeSlot(int timeValue) {
    setState(() {
      // กดซ้ำเพื่อยกเลิก
      if (onPressedTimeSlotStatus == timeValue) {
        onPressedTimeSlotStatus = 0;
        onPressedTimeSlotValue = 0;
        if (onPressedSectionTime == 0) {
          firstTimeSelected = null;
        } else {
          lastTimeSelected = null;
        }
        return;
      }

      onPressedTimeSlotStatus = timeValue;
      onPressedTimeSlotValue = timeValue;
      // เวลาเริ่ม
      if (onPressedSectionTime == 0) {
        firstTimeSelected = timeValue;
      }
      // เวลาสิ้นสุด
      else {
        lastTimeSelected = timeValue;
      }
    });
  }

  void _onPressedDisplayTime(String section) {
    setState(() {
      if (section == "left") {
        onPressedTimeSlotValue = firstTimeSelected ?? 0;
        onPressedTimeSlotStatus = firstTimeSelected ?? 0;
      } else {
        onPressedTimeSlotValue = lastTimeSelected ?? 0;
        onPressedTimeSlotStatus = lastTimeSelected ?? 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(bookingProvider);
    final item = ref.watch(sportItemSingleProvider(form.itemId!));
    // SportItem? item = getItemByItemId(itemId: form.itemId!);
    final closeTime = item!.closeTime; //เวลาปิด
    final openTime = item.openTime; //เวลาเปิด

    return Container(
      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),

      child: Column(
        children: [
          _buildDisplayDate(ref),
          SizedBox(height: 16),

          // selected time left
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // selected time left
              GestureDetector(
                onTap: () {
                  setState(() {
                    onPressedSectionTime = 0;
                    _onPressedDisplayTime("left");
                  });
                },
                child: (onPressedSectionTime == 0)
                    ? _buildTimeSelector(Colors.green, "left")
                    : _buildTimeSelector(Colors.transparent, "left"),
              ),
              SizedBox(width: 10),
              Text(
                ":",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(width: 10),
              // selected time right
              GestureDetector(
                onTap: () {
                  setState(() {
                    _onPressedDisplayTime("right");
                    onPressedSectionTime = 1;
                  });
                },
                child: (onPressedSectionTime == 1)
                    ? _buildTimeSelector(Colors.green, "right")
                    : _buildTimeSelector(Colors.transparent, "right"),
              ),
            ],
          ),
          SizedBox(height: 16),
          Expanded(child: _buildTimeSlotGrid(openTime, closeTime + 1, ref)),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 160,
                  height: 60,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Color.fromRGBO(31, 180, 96, 1),
                      width: 3.0,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "Back",
                    style: TextStyle(
                      fontSize: 24,
                      color: Color.fromRGBO(31, 180, 96, 1),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 20),
              GestureDetector(
                onTap: () => {
                  printValue(ref, firstTimeSelected!, lastTimeSelected!),
                },
                child: Container(
                  width: 160,
                  height: 60,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Color.fromRGBO(31, 180, 96, 1),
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
                    "Confirm",
                    style: TextStyle(fontSize: 24, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
