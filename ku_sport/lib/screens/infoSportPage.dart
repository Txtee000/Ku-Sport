import 'package:flutter/material.dart';
import 'package:ku_sport/models/sportCategory.dart';
import 'historyPage.dart';
import 'settingPage.dart';
import '../data/sportCategoryData.dart';


class InfoSportPage extends StatelessWidget {
  const InfoSportPage({super.key, required this.sportId});
  final SportCategory sportId;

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
                  "assets/images/categorySports/${sportId.image}",
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                ),
                Container( // ทำให้ภาพมืิดลง  
                  color: const Color.fromARGB(160, 0, 0, 0),
                ),
                Padding(
                  padding: EdgeInsetsGeometry.only( left: 24, right: 32, top: 60),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.arrow_back), iconSize: 40, color: Colors.white,),
                      Text("${sportId.categoryName}", style: TextStyle(color: Colors.white, fontSize: 32),)
                    ],
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}