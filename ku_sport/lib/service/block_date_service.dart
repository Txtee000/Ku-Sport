import 'package:cloud_firestore/cloud_firestore.dart';

class BlockDateService {
  // 1. Fetch dates only for a specific itemId
  Future<List<DateTime>> getDisabledDatesUsingTimestamp(
    String itemId, // 👈 Added itemId
    int year,
    int month,
  ) async {
    DateTime startOfMonth = DateTime(year, month, 1);
    DateTime endOfMonth = DateTime(year, month + 1, 1);

    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('blocked_dates')
          .where('itemId', isEqualTo: itemId) // 👈 Filter by itemId
          .where(
            'date',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth),
          )
          .where('date', isLessThan: Timestamp.fromDate(endOfMonth))
          .get();

      List<DateTime> disabledDates = snapshot.docs.map((doc) {
        Timestamp timestamp = doc['date'] as Timestamp;
        return timestamp.toDate();
      }).toList();

      return disabledDates;
    } catch (e) {
      print("Error fetching dates: $e");
      return [];
    }
  }

  // 2. Save the itemId along with the blocked date
  Future<void> addDisabledDate(String itemId, DateTime selectedDate) async {
    // 👈 Added itemId
    try {
      DateTime safeDate = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        12, // Noon
      );

      await FirebaseFirestore.instance.collection('blocked_dates').add({
        'itemId': itemId, // 👈 Save the itemId to the document
        'date': Timestamp.fromDate(safeDate),
      });

      print('✅ Date successfully blocked for item $itemId!');
    } catch (e) {
      print('❌ Error blocking date: $e');
    }
  }

  // 3. Remove dates only for a specific itemId on that day
  Future<void> removeDisabledDate(String itemId, DateTime selectedDate) async {
    // 👈 Added itemId
    try {
      DateTime startOfDay = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        0,
        0,
        0,
      );
      DateTime endOfDay = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        23,
        59,
        59,
      );

      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('blocked_dates')
          .where('itemId', isEqualTo: itemId) // 👈 Filter by itemId
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .get();

      if (snapshot.docs.isEmpty) {
        print('⚠️ No blocked date found for this day on this item.');
        return;
      }

      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }

      print('✅ Date successfully unblocked for item $itemId!');
    } catch (e) {
      print('❌ Error unblocking date: $e');
    }
  }
}
