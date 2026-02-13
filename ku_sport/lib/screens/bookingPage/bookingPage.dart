
import 'package:flutter/material.dart';
import 'package:ku_sport/models/sportItem.dart';
import 'package:table_calendar/table_calendar.dart';
import 'bookingPopup.dart';
import '../../providers/booking_provider.dart';


class BookingItemPage extends StatefulWidget {
  const BookingItemPage({super.key, required this.item, required this.type});
  final SportItem item;
  final String type;

  @override
  State<BookingItemPage> createState() => _BookingItemPageState();
}

class _BookingItemPageState extends State<BookingItemPage>{
  late final DateTime _today; // เก็ย เวลาปัจจุบัน
  late final DateTime _firstDay;
  late final DateTime _lastDay;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;


  void printValue(){
    print("test day:  ${_selectedDay}");
  }

  Widget _section() {
    if (widget.type == "facility") return _facilitySection();
    if (widget.type == "equipment") return _equipmentSection();
    return const SizedBox.shrink();
  }
  void openBookingPopup(BuildContext context){
    printValue();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white, // ให้เราใส่โค้งเอง
      builder: (_) {
        return SizedBox(
          height: 640,
          child: SelectedTime(item: widget.item),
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
  Widget _calendar(){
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
      selectedDayPredicate: (day) => _selectedDay != null && _isSameDay(day, _selectedDay!),
      onDaySelected: (selectedDay, focusedDay) {
        // กันพลาด: ถ้ากดวันนอกช่วง (เช่นผ่าน builder) ให้ไม่ทำอะไร
        final d = DateTime(selectedDay.year, selectedDay.month, selectedDay.day);
        if (d.isBefore(_firstDay) || d.isAfter(_lastDay)) return;

        // อัปเดต state เพื่อให้ UI highlight วันใหม่
        setState(() {
          _selectedDay = d;        // เก็บวัน "ที่เลือก"
          _focusedDay = focusedDay; // เก็บวัน "ที่โฟกัส" (เดือน/ปีที่แสดง)
        });

      },
      calendarStyle: CalendarStyle(
        outsideDaysVisible: false,
        todayDecoration: BoxDecoration(
          color: Colors.green[100],
          shape: BoxShape.circle,
        ),
        todayTextStyle: const TextStyle(color: Colors.black),
        selectedDecoration: const BoxDecoration( // สีวันนี้
          color: Color.fromARGB(255, 253, 96, 96),
          shape: BoxShape.circle,
        ),
        selectedTextStyle: const TextStyle(color: Colors.white,fontSize: 16), // สีวันที่เลือก

        disabledTextStyle: TextStyle(color: Colors.grey.shade400, fontSize: 10), // สีวันกดไม่ได้
      ),
      
      
    );
  }
  
  @override
  void initState(){
    // ค่าสำหรับ calendar
    _today = DateTime.now();
    
    // กำหนดช่วงวัน
    final t = DateTime(_today.year, _today.month, _today.day); // ไม่เอาเวลา
    _firstDay = t;   
    _lastDay = t.add(const Duration(days: 13));
    _selectedDay = _firstDay;
    _focusedDay = _firstDay;

    super.initState();
  }
  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Image.asset("assets/images/logoBar-white.png", width: 160,),
        backgroundColor: Color.fromRGBO(47, 180, 113, 1),     
        iconTheme: IconThemeData(
          color: Colors.white, // ✅ สีปุ่มย้อนกลับ
        ), 
      ),
      body:Column(
        children: [
          Container(
            padding: EdgeInsets.only(left: 16, right: 16, bottom: 16),    
            child: _calendar(),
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
                    Center(child: Text("${widget.item.name}", style: TextStyle(fontSize: 20, color: Colors.black),),),
                    Expanded(
                      child: _section()
                    ),
                    SizedBox(height: 20,),
                    GestureDetector(
                      onTap: () => openBookingPopup(context),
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
