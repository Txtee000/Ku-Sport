import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ku_sport/models/booking.dart';
import 'package:ku_sport/models/equipment.dart';
import 'package:ku_sport/models/sport_item.dart';
import 'package:ku_sport/screens/user/payment_page.dart';
import 'package:ku_sport/service/booking_service.dart';
import 'package:ku_sport/service/sport_item_service.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:ku_sport/controllers/history_controller.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  int sectionStatus = 0;
  int sortModeIndex = 0; // 0: Newest, 1: Oldest, 2: Priority
  int statusFilterIndex = 0;
  String searchQuery = '';
  final TextEditingController searchController = TextEditingController();
  final fireStoreBookingService = FireStoreBookingService();
  final sportItemService = SportItemService();

  @override
  void initState() {
    super.initState();

    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      fireStoreBookingService.clearUserExpiredBookings(userId);
      fireStoreBookingService.completeUserPastBookings(userId);
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Widget _sectionButton(String header, int section) {
    return Container(
      alignment: Alignment.center,
      height: 48,
      width: 160,
      decoration: BoxDecoration(
        color: (sectionStatus == section)
            ? const Color.fromARGB(255, 6, 167, 108)
            : Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        header,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: (sectionStatus == section) ? Colors.white : Colors.black,
        ),
      ),
    );
  }

  // ส่วนการเเสดงข้อมูล history
  Widget _sectionType() {
    if (sectionStatus == 0) return _historyList('facility');
    return _historyList('equipment');
  }

  String _resolveItemName(Booking booking, Map<String, SportItem> itemById) {
    final item = itemById[booking.itemId];
    return item?.name ?? booking.itemId ?? '-';
  }

  String _resolveQuantityText(
    Booking booking,
    Map<String, SportItem> itemById,
  ) {
    if (booking.type == 'facility') {
      return '${booking.quantity} สนาม';
    }

    final item = itemById[booking.itemId];
    if (item is Equipment) {
      return '${booking.quantity} ${item.noun}';
    }
    return '${booking.quantity} ชิ้น';
  }

  // เเสดงหน่วย อุปกรณ์
  String _resolveEquipmentNoun(
    Booking booking,
    Map<String, SportItem> itemById,
  ) {
    final item = itemById[booking.itemId];
    if (item is Equipment) return item.noun;
    return 'ชิ้น';
  }

  String? _bookingStatusFromDb(Booking booking) {
    return booking.status;
  }

  bool _matchStatusFilter(Booking booking, int statusFilterIndex) {
    final status = (booking.status ?? '').toLowerCase();
    const inactiveStatuses = {'expired', 'complete', 'cancelled'};

    if (statusFilterIndex == 0) return true;
    if (statusFilterIndex == 1) return status == 'pending_payment';
    if (statusFilterIndex == 2) return status == 'confirmed';
    if (statusFilterIndex == 3) return status == 'checked_in';
    if (statusFilterIndex == 4) return inactiveStatuses.contains(status);
    return true;
  }

  bool _matchSearch(Booking booking, String itemName) {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return true;

    final d = booking.date;
    final date1 = d == null ? '' : '${d.day}/${d.month}/${d.year}';
    final date2 = d == null
        ? ''
        : '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

    return itemName.toLowerCase().contains(q) ||
        date1.toLowerCase().contains(q) ||
        date2.toLowerCase().contains(q);
  }

  int _statusPriority(Booking booking) {
    final status = (booking.status ?? '').toLowerCase();
    if (status == 'pending_payment') return 0;
    if (status == 'confirmed') return 1;
    if (status == 'checked_in') return 2;
    if (status == 'expired' || status == 'complete' || status == 'cancelled') {
      return 3; // Inactive group
    }
    return 4;
  }

  String _sortModeLabel() {
    if (sortModeIndex == 1) return 'Oldest';
    if (sortModeIndex == 2) return 'Priority';
    return 'Newest';
  }

  List<Booking> _applyFiltersAndSort(
    List<Booking> source,
    Map<String, SportItem> itemById,
  ) {
    final filtered = source.where((booking) {
      final itemName = _resolveItemName(booking, itemById);
      return _matchStatusFilter(booking, statusFilterIndex) &&
          _matchSearch(booking, itemName);
    }).toList();

    filtered.sort((a, b) {
      if (sortModeIndex == 2) {
        final priorityCmp = _statusPriority(a).compareTo(_statusPriority(b));
        if (priorityCmp != 0) return priorityCmp;
      }

      if (a.date == null && b.date == null) return 0;
      if (a.date == null) return 1;
      if (b.date == null) return -1;

      final dateCmp = a.date!.compareTo(b.date!);
      if (dateCmp != 0) return sortModeIndex == 1 ? dateCmp : -dateCmp;

      final aStart = a.startTime ?? -1;
      final bStart = b.startTime ?? -1;
      final timeCmp = aStart.compareTo(bStart);
      return sortModeIndex == 1 ? timeCmp : -timeCmp;
    });

    return filtered;
  }

  Widget _filterBar() {
    final statusView = statusFilterView(statusFilterIndex);
    return Container(
      color: const Color.fromRGBO(232, 232, 232, 1),
      padding: const EdgeInsets.only(left: 16, top: 8, right: 16, bottom: 4),
      child: Column(
        children: [
          TextField(
            controller: searchController,
            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search for the date or name',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      sortModeIndex = (sortModeIndex + 1) % 3;
                    });
                  },
                  child: Container(
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color.fromRGBO(255, 255, 255, 1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color.fromRGBO(175, 175, 175, 1),
                      ),
                    ),
                    child: Text(
                      _sortModeLabel(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color.fromRGBO(60, 60, 60, 1),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      statusFilterIndex = (statusFilterIndex + 1) % 5;
                    });
                  },
                  child: Container(
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: statusView.bgColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Status: ${statusView.text}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: statusView.textColor,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // pop up
  void _showQrPlaceholderPopup(
    Booking booking,
    Map<String, SportItem> itemById,
  ) {
    final itemName = _resolveItemName(booking, itemById);
    final qtyText = _resolveQuantityText(booking, itemById);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('ยืนยันการรับอุปกรณ์'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$itemName ($qtyText)'),
              const SizedBox(height: 16),
              Container(
                width: 180,
                height: 180,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color.fromRGBO(160, 160, 160, 1),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  color: const Color.fromRGBO(245, 245, 245, 1),
                ),
                child:
                    (booking.status == 'confirmed' ||
                        booking.status == 'checked_in')
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: QrImageView(
                          data: 'ku-sport-booking-${booking.docId}',
                        ),
                      )
                    : Center(
                        child: Text(
                          'Qr code show when status is confirmed or checked in',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color.fromRGBO(80, 80, 80, 1),
                          ),
                        ),
                      ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('ปิด'),
            ),
          ],
        );
      },
    );
  }

  Widget _itemCard(Booking booking, Map<String, SportItem> itemById) {
    final statusFromDb = _bookingStatusFromDb(booking) ?? '';
    final isPendingPayment = statusFromDb == 'pending_payment';
    final status = bookingStatusView(booking);
    final isEquipment = booking.type == 'equipment';
    final title = isEquipment
        ? '${_resolveItemName(booking, itemById)} x${booking.quantity} ${_resolveEquipmentNoun(booking, itemById)}'
        : '${_resolveItemName(booking, itemById)}';
    final date = booking.date!;
    final startHour = booking.startTime ?? 0;
    final endHour = booking.endTime ?? 0;
    final start = '${startHour.toString().padLeft(2, '0')}:00';
    final end = '${endHour.toString().padLeft(2, '0')}:00';

    return Padding(
      key: ValueKey(
        '${booking.docId}_${booking.date}_${booking.startTime}_$statusFromDb',
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () {
            if (isPendingPayment) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (builder) {
                    return Payment(
                      bookingId: booking.docId!,
                      name: itemById[booking.itemId]!.name,
                    );
                  },
                ),
              ); 
            }
            else{
              _showQrPlaceholderPopup(booking, itemById);
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 38 / 2,
                          fontWeight: FontWeight.w500,
                          color: Color.fromRGBO(46, 46, 46, 1),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: status.bgColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        status.text,
                        style: TextStyle(
                          fontSize: 32 / 2,
                          fontWeight: FontWeight.w600,
                          color: status.textColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Text(
                                start,
                                style: const TextStyle(
                                  fontSize: 36 / 2,
                                  color: Color.fromRGBO(50, 50, 50, 1),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.circle,
                                size: 6,
                                color: Color.fromRGBO(60, 60, 60, 1),
                              ),
                              const SizedBox(width: 4),
                              const Expanded(
                                child: Divider(
                                  thickness: 2,
                                  color: Color.fromRGBO(65, 65, 65, 1),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.circle,
                                size: 6,
                                color: Color.fromRGBO(60, 60, 60, 1),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                end,
                                style: const TextStyle(
                                  fontSize: 36 / 2,
                                  color: Color.fromRGBO(50, 50, 50, 1),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${date.day}/${date.month}/${date.year}',
                            style: const TextStyle(
                              fontSize: 34 / 2,
                              color: Color.fromRGBO(120, 120, 120, 1),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color.fromRGBO(35, 35, 35, 1),
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        isPendingPayment
                            ? Icons.monetization_on_outlined
                            : Icons.qr_code_2,
                        size: isPendingPayment ? 28 : 36,
                        color: const Color.fromRGBO(20, 20, 20, 1),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _historyList(String type) {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      return const Center(
        child: Text(
          'User not found.',
          style: TextStyle(fontSize: 18, color: Color.fromRGBO(80, 80, 80, 1)),
        ),
      );
    }

    return Container(
      color: const Color.fromRGBO(232, 232, 232, 1),
      child: StreamBuilder<List<SportItem>>(
        stream: sportItemService.fetchAllSportItems(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(
                  fontSize: 16,
                  color: Color.fromRGBO(120, 30, 30, 1),
                ),
              ),
            );
          }

          final itemById = <String, SportItem>{
            for (final item in (snapshot.data ?? [])) item.docId: item,
          };

          return StreamBuilder<List<Booking>>(
            stream: fireStoreBookingService.getBookingsForUserStream(
              userId: userId,
              type: type,
            ),
            builder: (context, bookingSnapshot) {
              if (bookingSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (bookingSnapshot.hasError) {
                return Center(
                  child: Text(
                    'Error: ${bookingSnapshot.error}',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color.fromRGBO(120, 30, 30, 1),
                    ),
                  ),
                );
              }

              final bookingList = bookingSnapshot.data ?? [];
              final filteredList = _applyFiltersAndSort(bookingList, itemById);

              if (filteredList.isEmpty) {
                return const Center(
                  child: Text(
                    'No information was found.',
                    style: TextStyle(
                      fontSize: 18,
                      color: Color.fromRGBO(80, 80, 80, 1),
                    ),
                  ),
                );
              }

              return MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 4, bottom: 10),
                  itemCount: filteredList.length,
                  itemBuilder: (context, index) =>
                      _itemCard(filteredList[index], itemById),
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          SizedBox(
            height: 180,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  "assets/images/background-small.png",
                  fit: BoxFit.cover,
                ),
                Container(color: const Color.fromARGB(88, 0, 0, 0)),
                Container(
                  margin: const EdgeInsets.only(top: 24),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            sectionStatus = 0;
                          });
                        },
                        child: _sectionButton("Facility", 0),
                      ),
                      const SizedBox(width: 20),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            sectionStatus = 1;
                          });
                        },
                        child: _sectionButton("Equipment", 1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _filterBar(),
          Expanded(child: _sectionType()),
        ],
      ),
    );
  }
}
