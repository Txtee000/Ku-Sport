import 'package:flutter/material.dart';
import 'package:ku_sport/models/facility.dart';
import 'package:ku_sport/models/equipment.dart';
import 'package:ku_sport/models/sport_item.dart';
import 'package:ku_sport/models/sport_category.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/facility_data.dart';
import '../../data/equipment_data.dart';

class InfoSportPage extends StatefulWidget {
  const InfoSportPage({super.key, required this.sportCategory});
  final SportCategory sportCategory;

  @override
  State<InfoSportPage> createState() => _InfoSportPageState();
}

class _InfoSportPageState extends State<InfoSportPage> {
  Future<void> openGoogleMapsByQuery(String place) async {
    final encoded = Uri.encodeComponent(place);
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$encoded',
    );

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch Google Maps';
    }
  }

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
                      Text(
                        "${widget.sportCategory.categoryName}",
                        style: TextStyle(color: Colors.white, fontSize: 32),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(16),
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
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: EdgeInsets.all(8),

                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        "Booking",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  SizedBox(width: 48),
                  Align(
                    alignment: AlignmentGeometry.centerRight,
                    child: IconButton(
                      onPressed: () => openGoogleMapsByQuery(item.location),
                      icon: Icon(
                        Icons.pin_drop_outlined,
                        color: Colors.red,
                        size: 32,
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
