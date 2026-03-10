import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../models/booking.dart';
import '../../../../providers/sport_item_provider.dart';
import '../../../../service/account_service.dart';
import '../../../../service/booking_service.dart';

class BookingApproveDialog extends ConsumerStatefulWidget {
  final String title;
  final Booking booking;
  final void Function() onConfirm;

  const BookingApproveDialog({
    super.key,
    required this.title,
    required this.booking,
    required this.onConfirm,
  });

  @override
  ConsumerState<BookingApproveDialog> createState() =>
      _BookingActionDialogState();
}

class _BookingActionDialogState extends ConsumerState<BookingApproveDialog> {
  final accountService = FireStoreAccountService();

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;

    final sportItem = ref.watch(sportItemSingleProvider2(booking.itemId!));

    return FutureBuilder(
      future: accountService.getAccount(widget.booking.userId!),
      builder: (context, snapshot) {
        bool isLoading = snapshot.hasData && sportItem.hasValue;

        return AlertDialog(
          title: Text(widget.title),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          content: Builder(
            builder: (context) {
              if (snapshot.hasError)
                return Text("Account Error: ${snapshot.error}");
              if (sportItem.hasError)
                return Text("Sport Item Error: ${sportItem.error}");

              if (!isLoading) {
                return const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [Center(child: CircularProgressIndicator())],
                );
              }

              final accountData = snapshot.data!.data() as Map<String, dynamic>;
              final data = sportItem.value!;

              return Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 10,
                children: [
                  Center(
                    child: CircleAvatar(
                      backgroundImage:
                          accountData['imageUrl'].toString().isEmpty
                          ? const AssetImage(
                                  'assets/images/profilePlaceholder.png',
                                )
                                as ImageProvider
                          : NetworkImage(accountData['imageUrl'].toString()),
                      radius: 40,
                    ),
                  ),
                  Text(
                    "${accountData['firstname']} ${accountData['lastname']}",
                  ),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: booking.type == 'facility'
                              ? const Icon(Icons.location_on)
                              : const Icon(Icons.fitness_center),
                          title: booking.type == 'facility'
                              ? Text("${data.name}")
                              : Text("${data.name} ${booking.quantity}x"),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DateFormat('yyyy-MM-dd').format(booking.date!),
                              ),
                              Text(
                                '${booking.startTime.toString().padLeft(2, '0')}:00 - ${booking.endTime.toString().padLeft(2, '0')}:00',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),

          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 10,
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isLoading ? widget.onConfirm : null,
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: isLoading
                        ? const Text('Confirm')
                        : const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
