import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_sport/data/equipment_data.dart';
import 'package:ku_sport/data/facility_data.dart';
import 'package:ku_sport/models/equipment.dart';
import 'package:ku_sport/models/facility.dart';
import 'package:ku_sport/models/sport_category.dart';
import 'package:ku_sport/models/sport_item.dart';
import 'package:ku_sport/screens/admin/edit_sport_item_info/edit_sport_item_info.dart';
import 'package:ku_sport/screens/admin/sport_item_usage_history.dart';
import 'package:ku_sport/service/sport_item_service.dart';

import '../../providers/sport_item_provider.dart';

class AdminInfoSportPage extends ConsumerWidget {
  final SportCategory sportCategory;
  const AdminInfoSportPage({super.key, required this.sportCategory});

  Widget _itemCard(BuildContext context, SportItem item) {
    return Container(
      margin: const EdgeInsets.all(12),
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
          const SizedBox(width: 20),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 140,
                child: Text(
                  "${item.name}",
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              if (item is Facility)
                Text(
                  "${item.pricePerHour} บาท/ชั่วโมง",
                  style: const TextStyle(fontSize: 12),
                ),
              if (item is Equipment)
                const Text("ฟรี", style: TextStyle(fontSize: 12)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 5,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return EditSportItemInfo(docId: item.docId);
                        },
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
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
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(0, 105, 102, 1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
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
                Container(color: const Color.fromARGB(160, 0, 0, 0)),
                Padding(
                  padding: const EdgeInsets.only(left: 24, right: 32, top: 60),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back),
                        iconSize: 40,
                        color: Colors.white,
                      ),
                      Expanded(
                        child: Text(
                          sportCategory.categoryName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                          ),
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
                  padding: const EdgeInsets.only(top: 16, bottom: 30),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    // Pass the context alongside the item
                    return _itemCard(context, items[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
