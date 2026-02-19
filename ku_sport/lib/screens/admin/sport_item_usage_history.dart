import 'package:flutter/material.dart';
import 'package:ku_sport/models/history.dart';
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
    List<UsageHistory> history = [
      UsageHistory('test1', '2026-02-12', '12.20', '13.00'),
      UsageHistory('test2', '2026-02-12', '12.20', '13.00'),
      UsageHistory('test3', '2026-02-12', '12.20', '13.00'),
    ];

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
              ],
            ),
          ),

          DataTable(
            columnSpacing: 20,
            columns: [
              DataColumn(label: SizedBox(width: 100, child: Text('Date'))),
              DataColumn(label: SizedBox(width: 100, child: Text('Time'))),
              DataColumn(label: SizedBox(width: 100, child: Text('Username'))),
            ],
            rows: const [], // Empty rows for the header table
          ),

          Expanded(
            child: SingleChildScrollView(
              child: DataTable(
                headingRowHeight: 0, // Hide the header of the second table
                columnSpacing: 20,
                // dataRowMinHeight: 60,
                // dataRowMaxHeight: 80,
                columns: [
                  DataColumn(label: SizedBox(width: 100)),
                  DataColumn(label: SizedBox(width: 100)),
                  DataColumn(label: SizedBox(width: 100)),
                ],
                rows: history
                    .map(
                      (user) => DataRow(
                        cells: [
                          DataCell(Text(user.date)),
                          DataCell(
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  user.starTime,
                                  style: TextStyle(fontSize: 12),
                                ),
                                Text(
                                  user.endTime,
                                  style: TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          DataCell(Text(user.username)),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
