
import 'package:flutter/material.dart';
import 'package:ku_sport/models/sportItem.dart';


class BookingItemPage extends StatefulWidget {
  const BookingItemPage({super.key, required this.item, required this.type});
  final SportItem item;
  final String type;

  @override
  State<BookingItemPage> createState() => _BookingItemPageState();
}
class _BookingItemPageState extends State<BookingItemPage>{
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 48),
            height: 300,
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 6,
                  offset: Offset(0, 5), // เงาลงล่าง
                ),
              ],
              image: DecorationImage(image: AssetImage("assets/images/background.png"), fit: BoxFit.cover)
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.white, size: 32,),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ],
                )
              ],
            ),  
          ),
        ],
      )
    );
  }
}