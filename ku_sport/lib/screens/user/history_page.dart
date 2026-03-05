import 'package:flutter/material.dart';
import 'package:ku_sport/data/equipment_data.dart';
import 'package:ku_sport/data/facility_data.dart';
import 'package:ku_sport/data/mock_booking.dart';
import 'package:ku_sport/models/booking.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  int sectionStatus = 0;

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

  // เรียงข้อมูล
  List<Booking> _bookingsByType(String type) {
    final list = bookingMockData.where((item) => item.type == type).toList();
    list.sort((a, b) {
      final dateCmp = b.date!.compareTo(a.date!);
      if (dateCmp != 0) return dateCmp;
      return b.startTime!.compareTo(a.startTime!);
    });
    return list;
  }

  String _resolveItemName(Booking booking) {
    if (booking.type == 'facility') {
      for (final item in facilityData) {
        if (item.docId == booking.docId) return item.name;
      }
      return booking.docId ?? '-';
    }

    for (final item in equipmentData) {
      if (item.docId == booking.docId) return item.name;
    }
    return booking.docId ?? '-';
  }

  String _resolveQuantityText(Booking booking) {
    if (booking.type == 'facility') {
      return '${booking.quantity} สนาม';
    }

    for (final item in equipmentData) {
      if (item.docId == booking.docId) {
        return '${booking.quantity} ${item.noun}';
      }
    }
    return '${booking.quantity} ชิ้น';
  }

  // เเสดงหน่วย อุปกรณ์
  String _resolveEquipmentNoun(Booking booking) {
    for (final item in equipmentData) {
      if (item.docId == booking.docId) {
        return item.noun;
      }
    }
    return 'ชิ้น';
  }

  // show status อุปกรณ์
  ({String text, Color textColor, Color bgColor}) _equipmentStatusView(
    Booking booking,
  ) {
    final now = DateTime.now();
    final d = booking.date!;
    final start = DateTime(d.year, d.month, d.day, booking.startTime!);
    final end = DateTime(d.year, d.month, d.day, booking.endTime!);

    if (now.isBefore(start)) {
      return (
        text: 'อนุมัติ',
        textColor: const Color.fromRGBO(0, 109, 73, 1),
        bgColor: const Color.fromRGBO(138, 191, 153, 1),
      );
    }
    if (now.isBefore(end)) {
      return (
        text: 'กำลังใช้งานอยู่',
        textColor: const Color.fromRGBO(29, 100, 203, 1),
        bgColor: const Color.fromRGBO(146, 198, 236, 1),
      );
    }
    return (
      text: 'หมดอายุ',
      textColor: const Color.fromRGBO(65, 65, 65, 1),
      bgColor: const Color.fromRGBO(209, 209, 209, 1),
    );
  }

  // pop up
  void _showQrPlaceholderPopup(Booking booking) {
    final itemName = _resolveItemName(booking);
    final qtyText = _resolveQuantityText(booking);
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
                child: const Text(
                  'QR',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Color.fromRGBO(80, 80, 80, 1),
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

  Widget _itemCard(Booking booking) {
    final status = _equipmentStatusView(booking);
    final isEquipment = booking.type == 'equipment';
    final title = isEquipment
        ? '${_resolveItemName(booking)} x${booking.quantity} ${_resolveEquipmentNoun(booking)}'
        : '${_resolveItemName(booking)}';
    final date = booking.date!;
    final start = '${booking.startTime!.toString().padLeft(2, '0')}:00';
    final end = '${booking.endTime!.toString().padLeft(2, '0')}:00';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () => _showQrPlaceholderPopup(booking),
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
                      child: const Icon(
                        Icons.qr_code_2,
                        size: 36,
                        color: Color.fromRGBO(20, 20, 20, 1),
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
    final bookingList = _bookingsByType(type);
    if (bookingList.isEmpty) {
      return const Center(
        child: Text(
          'ไม่พบประวัติการจอง',
          style: TextStyle(fontSize: 18, color: Color.fromRGBO(80, 80, 80, 1)),
        ),
      );
    }

    return Container(
      color: const Color.fromRGBO(232, 232, 232, 1),
      child: ListView.builder(
        itemCount: bookingList.length,
        itemBuilder: (context, index) => _itemCard(bookingList[index]),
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
          Expanded(child: _sectionType()),
        ],
      ),
    );
  }
}
