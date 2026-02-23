import 'package:flutter/material.dart';
import 'package:ku_sport/data/equipment_data.dart';
import 'package:ku_sport/data/facility_data.dart';
import 'package:ku_sport/models/equipment.dart';
import 'package:ku_sport/models/facility.dart';
import 'package:ku_sport/models/sport_category.dart';
import 'package:ku_sport/models/sport_item.dart';
import 'package:ku_sport/screens/admin/edit_sport_item_info.dart';
import 'package:ku_sport/screens/admin/sport_item_usage_history.dart';

class AdminInfoSportPage extends StatefulWidget {
  final SportCategory sportCategory;
  const AdminInfoSportPage({super.key, required this.sportCategory});

  @override
  State<AdminInfoSportPage> createState() => _AdminInfoSportPageState();
}

class _AdminInfoSportPageState extends State<AdminInfoSportPage> {
  @override
  Widget build(BuildContext context) {
    final sportCategory = widget.sportCategory;
    final List<SportItem> items = [
      ...facilityData.where(
        (f) => f.sportId == sportCategory.categoryName.toLowerCase(),
      ),
      ...equipmentData.where(
        (e) => e.sportId == sportCategory.categoryName.toLowerCase(),
      ),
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
                  "assets/images/categorySports/${sportCategory.image}",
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
                      Expanded(
                        child: Text(
                          "${sportCategory.categoryName}",
                          style: TextStyle(color: Colors.white, fontSize: 28),
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.only(top: 16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                return _itemCard(items[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemCard(SportItem item) {
    return Container(
      margin: EdgeInsets.all(12),
      // padding: EdgeInsets.all(10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              "assets/images/categoryPlaceholder.png",
              height: 108,
              width: 108,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: 20),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 140,
                child: Text("${item.name}", style: TextStyle(fontSize: 16)),
              ),
              if (item is Facility)
                Text(
                  "${item.pricePerHour} บาท/ชั่วโมง",
                  style: TextStyle(fontSize: 12),
                ),
              if (item is Equipment)
                Text("ฟรี", style: TextStyle(fontSize: 12)),
              SizedBox(height: 12),
              Wrap(
                spacing: 5,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return EditSportItemInfo(sportItem: item);
                        },
                      ),
                    ),
                    child: Container(
                      padding: EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "Edit information",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return SportItemUsageHistory(sportItem: item);
                        },
                      ),
                    ),
                    child: Container(
                      padding: EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Color.fromRGBO(0, 105, 102, 1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "Usage History",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
