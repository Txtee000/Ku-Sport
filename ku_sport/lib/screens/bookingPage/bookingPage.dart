
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_sport/models/sportItem.dart';
import 'package:table_calendar/table_calendar.dart';
import 'bookingPopup.dart';
import '../../providers/booking_provider.dart';


class BookingItemPage extends ConsumerWidget {
  BookingItemPage({super.key});

  final DateTime _today = DateTime.now(); // เก็ย เวลาปัจจุบัน
  DateTime get _firstDay => DateTime(_today.year, _today.month, _today.day);
  
  DateTime get _lastDay => _firstDay.add(const Duration(days: 13));



  Widget _section(WidgetRef ref) {
    final form = ref.watch(bookingProvider);
    final type = form.type;
    if (type == "facility") return _facilitySection();
    if (type == "equipment") return _equipmentSection();
    return const SizedBox.shrink();
  }
  void openBookingPopup(BuildContext context, WidgetRef ref){
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white, // ให้เราใส่โค้งเอง
      builder: (_) {
        return SizedBox(
          height: 640,
          child: SelectedTime(),
        );
        
      },
    );
  }
  Widget _facilitySection(){
    return Container(
      
        
    );
  }
  Widget _equipmentSection(){
    return Container(
      
    );
  }
  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
  
  Widget _calendar(WidgetRef ref) {
    DateTime _focusedDay = _firstDay;


    return TableCalendar(
      focusedDay: _focusedDay, 
      firstDay: _firstDay, 
      lastDay: _lastDay,
      calendarFormat: CalendarFormat.month,
      headerStyle: const HeaderStyle(
        titleCentered: true,       // ให้หัวข้อเดือนอยู่ตรงกลาง
        formatButtonVisible: false, // ซ่อนปุ่มเปลี่ยน format (week/month)
        leftChevronIcon: const Icon(Icons.arrow_back, size: 18, color: Colors.grey),
        rightChevronIcon: const Icon(Icons.arrow_forward_outlined, size: 18, color: Colors.grey),
      ),
      enabledDayPredicate: (day) {

        final d = DateTime(day.year, day.month, day.day);  // ตัดเวลาออกให้เปรียบเทียบง่าย
        return !d.isBefore(_firstDay) && !d.isAfter(_lastDay); // อนุญาตเฉพาะวันในช่วง [firstDay, lastDay]
      },
      selectedDayPredicate: (day) => ref.watch(bookingProvider).date != null && isSameDay(ref.watch(bookingProvider).date!, day),
      onDaySelected: (selectedDay, focusedDay) {
        // อัปเดตวันที่ที่เลือกใน bookingProvider
        ref.watch(bookingProvider.notifier).setDate(selectedDay);
        _focusedDay = focusedDay;
      },
      calendarStyle: CalendarStyle(
        outsideDaysVisible: false,
        todayDecoration: BoxDecoration(
          color: Colors.green[100],
          shape: BoxShape.circle,
        ),
        todayTextStyle: const TextStyle(color: Colors.black),
        selectedDecoration: const BoxDecoration( // สีวันนี้
          color: Colors.red,
          shape: BoxShape.circle,
        ),
        selectedTextStyle: const TextStyle(color: Colors.white,fontSize: 16), // สีวันที่เลือก

        disabledTextStyle: TextStyle(color: Colors.grey.shade400, fontSize: 10), // สีวันกดไม่ได้
      ),
      
      
    );
  }
  


  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(bookingProvider);
    if (form.date == null) {
      Future.delayed(Duration.zero, () {
        ref.read(bookingProvider.notifier).setDate(DateTime.now());
      });
    }

    final SportItem item = form.item!;
    return Scaffold(
      appBar: AppBar(
        title: Image.asset("assets/images/logoBar-white.png", width: 160,),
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
      ),
      body:Column(
        children: [
          Container(
            padding: EdgeInsets.only(left: 16, right: 16, bottom: 16),    
            child: _calendar(ref),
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
                image: DecorationImage(image: AssetImage("assets/images/background2.png"), fit: BoxFit.cover)
              ),
              child: Container(
                child: Column(
                  children: [
                    Center(child: Text("${item.name}", style: TextStyle(fontSize: 20, color: Colors.black),),),
                    Expanded(
                      child: _section(ref)
                    ),
                    SizedBox(height: 20,),
                    GestureDetector(
                      onTap: () => openBookingPopup(context, ref),
                      child: Container(
                        width: 240,
                        height: 60,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Color.fromRGBO(38, 114, 71, 1),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: const Color.fromARGB(255, 255, 255, 255).withOpacity(0.35), // สีเงา
                              offset: const Offset(0, 4), // เงาลงด้านล่าง
                              blurRadius: 4, // ความฟุ้ง
                              spreadRadius: 1, // การกระจายเงา
                            ),
                          ],
                        ),
                        child: Text("Booking", style: TextStyle(fontSize: 24, color: Colors.white),),
                      ),
                    )

                  ],
                ),
              ),
            ),
          ),      
        ],
      )
    );
  }
}
