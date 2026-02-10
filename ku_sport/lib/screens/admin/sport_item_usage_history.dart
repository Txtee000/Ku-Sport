import 'package:flutter/material.dart';
import 'package:ku_sport/models/sport_item.dart';

class SportItemUsageHistory extends StatefulWidget {
  final SportItem sportItem;
  const SportItemUsageHistory({super.key, required this.sportItem});

  @override
  State<SportItemUsageHistory> createState() => _SportItemUsageHistoryState();
}

class _SportItemUsageHistoryState extends State<SportItemUsageHistory> {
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
                      Text(
                        "${widget.sportItem.name}",
                        style: TextStyle(color: Colors.white, fontSize: 32),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: EdgeInsets.only(left: 20, right: 20, top: 20),
            child: Column(
              spacing: 15,
              children: [
                SearchBar(
                  elevation: WidgetStatePropertyAll(0),
                  constraints: BoxConstraints(minHeight: 48),
                  hintText: 'Search...',
                  side: WidgetStateProperty.all(
                    BorderSide(
                      color: Color.fromRGBO(0, 105, 102, 1),
                      width: 2.0,
                    ),
                  ),
                  // onChanged: filteredList,
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text('date', style: TextStyle(fontSize: 18)),
                    Text('time', style: TextStyle(fontSize: 18)),
                    Text('username', style: TextStyle(fontSize: 18)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
