import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ku_sport/models/sport_item.dart';
import 'package:table_calendar/table_calendar.dart';

class EditSportItemInfo extends StatefulWidget {
  final SportItem sportItem;
  const EditSportItemInfo({super.key, required this.sportItem});

  @override
  State<EditSportItemInfo> createState() => _EditSportItemInfoState();
}

class _EditSportItemInfoState extends State<EditSportItemInfo> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
    _selectedDay = _focusedDay;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          SizedBox(
            height: 200,
            width: double.infinity,
            child: Stack(
              children: [
                Image.asset(
                  "assets/images/categoryPlaceholder.png",
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                ),
                Container(
                  // ทำให้ภาพมืิดลง
                  color: const Color.fromARGB(160, 0, 0, 0),
                ),
                Padding(
                  padding: EdgeInsetsGeometry.only(
                    left: 24,
                    right: 32,
                    top: 60,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.arrow_back),
                        iconSize: 40,
                        color: Colors.white,
                      ),
                      Container(
                        width: 280,
                        // decoration: BoxDecoration(border: Border.all()),
                        child: Text(
                          "${widget.sportItem.name}",
                          style: TextStyle(color: Colors.white, fontSize: 28),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: EdgeInsets.all(15),
            child: Column(
              children: [
                TableCalendar(
                  firstDay: DateTime.utc(2010, 10, 16),
                  lastDay: DateTime.utc(2030, 3, 14),
                  focusedDay: _focusedDay,
                  rowHeight: 55,
                  daysOfWeekVisible: false,
                  selectedDayPredicate: (day) {
                    return isSameDay(_selectedDay, day);
                  },
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay =
                          focusedDay; // Up// date focusedDay to keep the month visible
                      _focusedDay = _selectedDay;
                    });
                  },
                  headerStyle: HeaderStyle(formatButtonVisible: false),
                  calendarBuilders: CalendarBuilders(
                    defaultBuilder: (context, day, focusedDay) {
                      return dayWidget(day);
                    },
                    todayBuilder: (context, day, focusedDay) {
                      return dayWidget(day);
                    },
                    selectedBuilder: (context, day, focusedDay) {
                      return Padding(
                        padding: EdgeInsets.all(5),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Color.fromRGBO(41, 41, 41, 1),
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.green,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              // mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('${DateFormat('E').format(day)}'),
                                Text('${day.day}'),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Spacer(),
          Padding(
            padding: EdgeInsets.only(bottom: 70),
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.only(left: 30, right: 30),
                elevation: 0,
                backgroundColor: Colors.red.shade300,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text('Suspend', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget dayWidget(DateTime day) {
    return Padding(
      padding: EdgeInsets.all(5),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: Color.fromRGBO(41, 41, 41, 1), width: 1.5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            // mainAxisSize: MainAxisSize.min,
            children: [
              Text('${DateFormat('E').format(day)}'),
              Text('${day.day}'),
            ],
          ),
        ),
      ),
    );
  }
}
