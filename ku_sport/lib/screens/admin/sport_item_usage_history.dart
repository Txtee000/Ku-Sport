import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ku_sport/models/sport_item.dart';
import 'package:ku_sport/service/account_service.dart';
import 'package:ku_sport/service/booking_service.dart';

class SportItemUsageHistory extends StatefulWidget {
  final SportItem sportItem;
  const SportItemUsageHistory({super.key, required this.sportItem});

  @override
  State<SportItemUsageHistory> createState() => _SportItemUsageHistoryState();
}

class _SportItemUsageHistoryState extends State<SportItemUsageHistory> {
  final bookingService = FireStoreBookingService();
  final accountService = FireStoreAccountService();

  String _search = '';

  @override
  void initState() {
    super.initState();
    bookingService.completeUserPastBookings(widget.sportItem.docId);
  }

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
                      Expanded(
                        child: Text(
                          "${widget.sportItem.name}",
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

          Padding(
            padding: EdgeInsets.only(left: 20, right: 20, top: 20),
            child: Column(
              spacing: 15,
              children: [
                SearchBar(
                  elevation: WidgetStatePropertyAll(0),
                  constraints: BoxConstraints(minHeight: 48),
                  hintText: 'Search by firstname...',
                  side: WidgetStateProperty.all(
                    BorderSide(
                      color: Color.fromRGBO(0, 105, 102, 1),
                      width: 2.0,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _search = value;
                    });
                  },
                ),
              ],
            ),
          ),

          Expanded(
            child: FutureBuilder(
              future: bookingService.getBookingHistory(widget.sportItem.docId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No History found.'));
                }

                final bookings = snapshot.data!;
                return ListView.builder(
                  itemCount: bookings.length,
                  itemBuilder: (context, index) {
                    final booking = bookings[index];

                    return FutureBuilder(
                      future: accountService.getAccount(booking.userId!),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const ListTile(
                            title: Text('Loading History...'),
                            leading: CircularProgressIndicator(),
                          );
                        }
                        final userData =
                            snapshot.data!.data() as Map<String, dynamic>?;

                        if (_search.isNotEmpty &&
                            !(userData!['firstname'].toString().contains(
                              _search,
                            )))
                          return SizedBox.shrink();

                        return Padding(
                          padding: EdgeInsets.only(left: 10, right: 10),
                          child: Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundImage:
                                    userData!['imageUrl'].toString().isEmpty
                                    ? AssetImage(
                                        'assets/images/profilePlaceholder.png',
                                      )
                                    : NetworkImage(userData['imageUrl']),
                                maxRadius: 25,
                              ),
                              title: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${userData['firstname']} ${userData['lastname']}',
                                  ),
                                  Text(
                                    booking.status!,
                                    style: TextStyle(
                                      color: getStatusColor(booking.status!),
                                    ),
                                  ),
                                ],
                              ),
                              subtitle: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    DateFormat(
                                      'yyyy-MM-dd',
                                    ).format(booking.date!),
                                  ),
                                  Text(
                                    '${booking.startTime.toString().padLeft(2, '0')}:00 - ${booking.endTime.toString().padLeft(2, '0')}:00',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'checked_in':
        return Colors.blue[500]!;
      case 'confirmed':
        return Colors.green[500]!;
      case 'pending_payment':
        return Color.fromARGB(255, 255, 206, 131);
      default:
        return Colors.grey;
    }
  }
}
