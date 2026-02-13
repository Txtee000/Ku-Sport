import 'package:flutter/material.dart';
import 'package:ku_sport/models/sportItem.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../providers/booking_provider.dart';



class SelectedTime extends StatefulWidget{
  const SelectedTime({super.key, required this.item});
  final SportItem item;

  @override
  State<SelectedTime> createState() => _SelectedTimeState();
}

class _SelectedTimeState extends State<SelectedTime>{
  late final openTime;
  late final closeTime;
  late final bookedTime;
  int sectionSelected = 0;

  int? firstTimeSelected; // เก็บค่าเวลาเริ่มต้นจอง
  int? lastTimeSelected; // เก็บค่าเวลาสิ้นสุดจอง
  int? timeSelected; //

  
  

  @override
  void initState(){
    super.initState();
    openTime = widget.item.openTime;
    closeTime = widget.item.closeTime;
    bookedTime = widget.item.bookedTime;
  }


  // ช่วงเวลาในการจอง
  Widget _timeSlot(int start, int end){
    final bookedTime = widget.item.bookedTime; //เวลาที่ถูกจองแล้ว
    final timeSlot = widget.item.rangeToSlots(start, end); // ช่วงเวลาทั้งหมด
    // list time slot
    return Container(
      alignment: Alignment.center,
      padding: EdgeInsets.all(8),
      color:  Color.fromARGB(255, 224, 224, 224),
      child: GridView.builder(
        physics: NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          mainAxisExtent: 52,
        ),
        itemCount: end - start,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              _selectedTime(timeSlot[index]);
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: SizedBox(
                child: Text(
                  '${timeSlot[index]}:00',
                  style: TextStyle(color: Colors.black, fontSize: 16),
                ),
              )
            ),
          );
        }   
      ),
    );
  }


  // การเลือก section เวลาซ้ายขวา
  Widget _sectionTime(Color colorSelected, String section){
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 48, vertical: 12 ),
      decoration: BoxDecoration(
        color:  Color.fromARGB(255, 224, 224, 224),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: colorSelected,
          width: 4.0, 
        ),
      ),
      alignment: Alignment.center,
      child: SizedBox(
        child: _displayTime(section),
      )
    );
  }
  
  // show date
  Widget _showDate(){
    return Center(
      child: Container(
        width: 300,
        height: 48,
        padding: EdgeInsets.only(left: 8),
        alignment: Alignment.centerLeft,
        color: Color.fromARGB(255, 224, 224, 224),
        child: Text("data"),
      ),
    );
  }

  // เเสดงเวลา
  Widget _displayTime(String section){
    
    if(section == "left"){
      final t = firstTimeSelected;
      if(t == null){
        return Text(
          "00:00",
          style: TextStyle(fontSize: 18),
        );
      }
      else{
        return Text(
          "${firstTimeSelected.toString().padLeft(2,'0')}:00", 
          style: TextStyle(fontSize: 18),
        );
      }
    }
    else{
      final t = lastTimeSelected;
      if(t == null){
        return Text(
          "00:00",
          style: TextStyle(fontSize: 18),
        );
      }
      else{
        return Text(
          "${lastTimeSelected.toString().padLeft(2,'0')}:00",       
          style: TextStyle(fontSize: 18),
        );
      } 
    }
  }

  // เก็บค่าเวลาการจอง
  void _selectedTime(int timeValue){
    setState(() {
      // เวลาเริ่ม
      if(sectionSelected == 0){ 
        firstTimeSelected = timeValue;
      }
      // เวลาสิ้นสุด
      else{
        lastTimeSelected = timeValue;
      }
    });
  }

  

  @override
  Widget build(BuildContext context){
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),

      child: Column(
        children: [
          _showDate(),
          SizedBox(height: 16,),

          // selected time left
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [ 
              // selected time left
              GestureDetector(
                onTap: () {setState(() { sectionSelected = 0; });},
                child: (sectionSelected == 0) ? _sectionTime(Colors.green, "left") : _sectionTime(Colors.transparent, "left"),
              ),
              SizedBox(width: 10,),
              Text(":" , style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),),
              SizedBox(width: 10,),
              // selected time right
              GestureDetector(
                onTap: () {setState(() { sectionSelected = 1; });},
                child: (sectionSelected == 1) ? _sectionTime(Colors.green, "right") : _sectionTime(Colors.transparent, "right"),
              ),
            ],
          ),
          SizedBox(height: 16,),
          Expanded(child: _timeSlot(openTime, closeTime+1),),
          SizedBox(height: 16,),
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
                  child: Text("Back", style: TextStyle(fontSize: 24, color: Color.fromRGBO(31, 180, 96, 1)),),
                ),
              ),
              SizedBox(width: 20,),
              GestureDetector(
                onTap: () => {},
                child: Container(
                  width: 160,
                  height: 60,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Color.fromRGBO(31, 180, 96, 1),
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
                  child: Text("Confirm", style: TextStyle(fontSize: 24, color: Colors.white),),
                ),
              )
            ],
          )
        ],
      ),

    );
  }
}


