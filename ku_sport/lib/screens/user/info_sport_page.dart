import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_sport/models/facility.dart';
import 'package:ku_sport/models/equipment.dart';
import 'package:ku_sport/models/sport_item.dart';
import 'package:ku_sport/models/sport_category.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/booking_provider.dart';
import '../../providers/sport_item_provider.dart';
import '../../service/sport_item_service.dart';
import 'booking_page/booking_page.dart';

class InfoSportPage extends ConsumerWidget {
  const InfoSportPage({super.key, required this.sportCategory});
  final SportCategory sportCategory;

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
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncFilteredItems = ref.watch(
      sportItemFilterProvider(sportCategory.categoryName),
    );

    return Scaffold(
      body: Column(
        children: [
          SizedBox(
            height: 200,
            width: double.infinity,
            child: Stack(
              children: [
                sportCategory.image.isEmpty
                    ? Image.asset(
                        'assets/images/categoryPlaceholder.png',
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : Image.network(
                        sportCategory.image,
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
                        "${sportCategory.categoryName}",
                        style: TextStyle(color: Colors.white, fontSize: 32),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: asyncFilteredItems.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) =>
                  Center(child: Text('An error occurred: $error')),
              data: (items) {
                if (items.isEmpty) {
                  return const Center(
                    child: Text("No items available in this category."),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(top: 16, bottom: 30, left: 12),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    // Pass the context alongside the item
                    return _itemCard(context, items[index], ref);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemCard(BuildContext context, SportItem item, WidgetRef ref) {
    final String type;
    if (item is Facility)
      type = "facility";
    else
      type = "equipment";

    return Container(
      margin: EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: item.image.isEmpty
                ? Image.asset(
                    "assets/images/categoryPlaceholder.png",
                    height: 108,
                    width: 108,
                    fit: BoxFit.cover,
                  )
                : Image.network(
                    item.image,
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
                width: 145,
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
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return BookingItemPage();
                          },
                          
                        ),
                      );
                      ref.read(bookingProvider.notifier).reset();
                      ref.read(bookingProvider.notifier).setItemId(item.docId);
                      ref.read(bookingProvider.notifier).setType(type);
                    },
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
