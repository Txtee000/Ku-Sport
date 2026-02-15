  import 'package:flutter/material.dart';
  import '../../providers/booking_provider.dart';
  import 'package:flutter_riverpod/flutter_riverpod.dart';
  import '../../controllers/booking_controller.dart';


  class TimeSelectedPopup extends ConsumerStatefulWidget{
    TimeSelectedPopup({super.key});


    int onPressedSectionTime = 0; // เก็บว่าเลือก section ซ้ายหรือขวา (0 = left, 1 = right)
    int onPressedTimeSlotStatus = 0; // เก็บสถานะการเลือกช่วงเวลา (0 = ยังไม่ได้เลือก, 1 = เลือกแล้ว)

    int onPressedTimeSlotValue = 0; // เก็บค่าช่วงเวลาที่เลือก

    int? firstTimeSelected; // เก็บค่าเวลาเริ่มต้นจอง
    int? lastTimeSelected; // เก็บค่าเวลาสิ้นสุดจอง


    @override
    ConsumerState<TimeSelectedPopup> createState() => _TimeSelectedPopupState();
  }

  class _TimeSelectedPopupState extends ConsumerState<TimeSelectedPopup> {


    List<int> _getAvailableTimeSlots(int start, int end, List<int> bookedTime) {
      final allTimeSlots = List.generate(end - start, (index) => start + index);
      
      // ถ้ากำลังเลือกเวลาเริ่มต้น
      if (widget.onPressedSectionTime == 0) {
        // กรองเวลาที่ถูกจองออก (ห้ามเป็นเวลาเริ่ม)
        final notBookedSlots = allTimeSlots
            .where((time) => !bookedTime.contains(time))
            .toList();
        
        // ถ้ามีเวลาสิ้นสุดแล้ว
        if (widget.lastTimeSelected != null) {
          // กรองเฉพาะเวลาที่ < เวลาสิ้นสุด
          final candidateSlots = notBookedSlots
              .where((t) => t < widget.lastTimeSelected!)
              .toList()..sort();
          
          // หาเวลาที่ติดกับเวลาสิ้นสุด
          final availableSlots = <int>[];
          for (int time in candidateSlots) {
            final rangeToCheck = List.generate(
              widget.lastTimeSelected! - time - 1, 
              (i) => time + 1 + i
            );
            
            final hasBookedInBetween = rangeToCheck.any((t) => bookedTime.contains(t));
            
            if (!hasBookedInBetween) {
              availableSlots.add(time);
            }
          }
          return availableSlots;
        }
        
        return notBookedSlots;
      }
      // ถ้ากำลังเลือกเวลาสิ้นสุด 
      else {
        // ถ้ามีเวลาเริ่มต้นแล้ว
        if (widget.firstTimeSelected != null) {
          // กรองเฉพาะเวลาที่ > เวลาเริ่มต้น
          final candidateSlots = allTimeSlots
              .where((t) => t > widget.firstTimeSelected!)
              .toList()..sort();
          
          // หาเวลาที่ติดกับเวลาเริ่มต้น
          final availableSlots = <int>[];
          for (int time in candidateSlots) {
            final rangeToCheck = List.generate(
              time - widget.firstTimeSelected! - 1, 
              (i) => widget.firstTimeSelected! + 1 + i
            );
            
            final hasBookedInBetween = rangeToCheck.any((t) => bookedTime.contains(t));
            
            if (!hasBookedInBetween) {
              availableSlots.add(time);
            }
          }
          return availableSlots;
        }
        
        // ถ้ายังไม่ได้เลือกเวลาเริ่ม
        // กรองเฉพาะเวลาที่สามารถเป็นเวลาสิ้นสุดได้ต้องมีเวลาว่างอย่างน้อย 1 ชั่วโมงก่อนหน้า
        final availableEndSlots = <int>[];
        
        for (int time in allTimeSlots) {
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
    // ช่วงเวลาในการจอง
    Widget _buildTimeSlotGrid(int start, int end, WidgetRef ref){
      final form = ref.watch(bookingProvider);

      List<int>  bookedTime = form.item!.bookedTime; //เวลาที่ถูกจองแล้ว
      
      // mock data bookedtime
      bookedTime = [9, 10, 11, 14, 15]; // ลบออกเมื่อเชื่อมกับ backend แล้ว

      List<int> timeSlot = form.item!.rangeToSlots(start, end); // ช่วงเวลาทั้งหมด
      timeSlot = _getAvailableTimeSlots(start, end, bookedTime); // ช่วงเวลาที่เลือกได้ (กรองเวลาที่ถูกจองออกแล้ว)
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
          itemCount: timeSlot.length,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                _onPressedTimeSlot(timeSlot[index]);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: (timeSlot[index] == widget.onPressedTimeSlotValue) ? Colors.green
                  : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: SizedBox(
                  child: Text(
                    '${timeSlot[index]}:00',
                    style: TextStyle(
                      color: (timeSlot[index] == widget.onPressedTimeSlotValue) ? Colors.white: Colors.black,
                      fontSize: 16),
                  ),
                )
              ),
            );
          }   
        ),
      );
    }


    // การเลือก section เวลาซ้ายขวา
    Widget _buildTimeSelector(Color colorSelected, String section){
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
          child: _buildDisplayTime(section),
        )
      );
    }
    
    // show date
    Widget _buildDisplayDate(WidgetRef ref){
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
    Widget _buildDisplayTime(String section){
      if(section == "left"){
        final t = widget.firstTimeSelected;
        if(t == null){
          return Text(
            "00:00",
            style: TextStyle(fontSize: 18),
          );
        }
        else{
          return Text(
            "${widget.firstTimeSelected.toString().padLeft(2,'0')}:00", 
            style: TextStyle(fontSize: 18),
          );
        }
      }
      else{
        final t = widget.lastTimeSelected;
        if(t == null){
          return Text(
            "00:00",
            style: TextStyle(fontSize: 18),
          );
        }
        else{
          return Text(
            "${widget.lastTimeSelected.toString().padLeft(2,'0')}:00",       
            style: TextStyle(fontSize: 18),
          );
        } 
      }
    }

    // เก็บค่าเวลาการจอง + change bg to green
    void _onPressedTimeSlot(int timeValue){
      setState(() {
        // กดซ้ำเพื่อยกเลิก
        if(widget.onPressedTimeSlotStatus == timeValue){
          
          widget.onPressedTimeSlotStatus = 0;
          widget.onPressedTimeSlotValue = 0;

          if(widget.onPressedSectionTime == 0){ 
            widget.firstTimeSelected = null;
          }
          else{
            widget.lastTimeSelected = null;
          }
          return;
        }
        
        widget.onPressedTimeSlotStatus = timeValue;
        widget.onPressedTimeSlotValue = timeValue;
        // เวลาเริ่ม
        if(widget.onPressedSectionTime == 0){ 
          widget.firstTimeSelected = timeValue;
        }
        // เวลาสิ้นสุด
        else{
          widget.lastTimeSelected = timeValue;
        }
      });
    }
    void _onPressedDisplayTime(String section){
      setState(() {
        if(section == "left"){
          widget.onPressedTimeSlotValue = widget.firstTimeSelected ?? 0;
          widget.onPressedTimeSlotStatus = widget.firstTimeSelected ?? 0;
          
        }
        else{
          widget.onPressedTimeSlotValue = widget.lastTimeSelected ?? 0;
          widget.onPressedTimeSlotStatus = widget.lastTimeSelected ?? 0;
        }
      });
    }

    // change later
    void _printValue(WidgetRef ref){
      final form = ref.watch(bookingProvider);
      print("Item: ${form.item!.name}");
      print("Date: ${form.date}");
      print("Start time: ${widget.firstTimeSelected}");
      print("End time: ${widget.lastTimeSelected}");

    }

    

    @override
    Widget build(BuildContext context){
      final form = ref.watch(bookingProvider);
      final openTime = form.item!.openTime; //เวลาเปิด
      final closeTime = form.item!.closeTime; //เวลาปิด

      return Container(
        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),

        child: Column(
          children: [
            _buildDisplayDate(ref),
            SizedBox(height: 16,),

            // selected time left
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [ 
                // selected time left
                GestureDetector(
                  onTap: () {setState(() {
                    widget.onPressedSectionTime = 0;
                    _onPressedDisplayTime("left");
                  });},
                  child: (widget.onPressedSectionTime == 0) ? _buildTimeSelector(Colors.green, "left") : _buildTimeSelector(Colors.transparent, "left"),
                ),
                SizedBox(width: 10,),
                Text(":" , style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),),
                SizedBox(width: 10,),
                // selected time right
                GestureDetector(
                  onTap: () {setState(() {
                    _onPressedDisplayTime("right");
                    widget.onPressedSectionTime = 1;
                  });},
                  child: (widget.onPressedSectionTime == 1) ? _buildTimeSelector(Colors.green, "right") : _buildTimeSelector(Colors.transparent, "right"),
                ),
              ],
            ),
            SizedBox(height: 16,),
            Expanded(child: _buildTimeSlotGrid(openTime, closeTime+1, ref),),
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
                  onTap: () => {_printValue(ref)},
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