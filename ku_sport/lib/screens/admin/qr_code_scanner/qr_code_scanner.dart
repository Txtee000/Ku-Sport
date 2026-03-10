import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_sport/models/booking.dart';
import 'package:ku_sport/models/sport_item.dart';
import 'package:ku_sport/providers/sport_item_provider.dart';
import 'package:ku_sport/screens/admin/qr_code_scanner/widgets/approve_dialog.dart';
import 'package:ku_sport/service/account_service.dart';
import 'package:ku_sport/service/booking_service.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_scanner_overlay/qr_scanner_overlay.dart';

class QrCodeScanner extends ConsumerStatefulWidget {
  const QrCodeScanner({super.key});

  @override
  ConsumerState<QrCodeScanner> createState() => _QrCodeScannerState();
}

class _QrCodeScannerState extends ConsumerState<QrCodeScanner> {
  late MobileScannerController cameraController;
  final bookingService = FireStoreBookingService();

  @override
  void initState() {
    super.initState();
    cameraController = MobileScannerController();
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: (result) async {
              print(result.barcodes.first.rawValue);
              final qr = result.barcodes.first.rawValue ?? "";
              if (qr.startsWith('ku-sport-booking')) {
                await cameraController.stop();
                await showDialog(
                  context: context,
                  builder: (context) {
                    return FutureBuilder(
                      future: bookingService.getSingleBooking(
                        qr.substring('ku-sport-booking-'.length),
                      ),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        } else if (snapshot.hasError) {
                          return Text('Error: ${snapshot.error}');
                        } else if (snapshot.hasData) {
                          Booking booking = snapshot.data!;
                          if (booking.status == 'confirmed') {
                            return BookingApproveDialog(
                              title: 'Approve booking',
                              booking: booking,
                              onConfirm: () {
                                bookingService.updateBooking(booking.docId!, {
                                  'status': 'checked_in',
                                });
                                Navigator.pop(context);
                              },
                            );
                          } else if (booking.status == 'checked_in') {
                            return BookingApproveDialog(
                              title: 'Finish booking',
                              booking: booking,
                              onConfirm: () {
                                bookingService.updateBooking(booking.docId!, {
                                  'status': 'complete',
                                });
                                Navigator.pop(context);
                              },
                            );
                          } else if (booking.status == 'complete') {
                            return AlertDialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              title: Text('booking completed'),
                            );
                          }
                        }

                        return AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          title: Text('No data found'),
                        );
                      },
                    );
                  },
                );
                await cameraController.start();
              } else {
                ScaffoldMessenger.of(context).removeCurrentSnackBar();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: const Text('Invalid qr code')),
                );
              }

              await Future.delayed(const Duration(milliseconds: 400));
            },
          ),

          QRScannerOverlay(
            borderColor: Colors.green,
            scanAreaSize: Size(280, 280),
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: 80,
              color: Color.fromRGBO(72, 74, 72, 1),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [flashButton()],
              ),
            ),
          ),

          Positioned(
            top: 40,
            left: 20,
            child: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: Icon(Icons.arrow_back, size: 30, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget flashButton() {
    return ValueListenableBuilder(
      valueListenable: cameraController,
      builder: (context, state, child) {
        switch (state.torchState) {
          case TorchState.on:
            return IconButton(
              onPressed: () => cameraController.toggleTorch(),
              icon: Icon(
                Icons.flash_on_outlined,
                color: Colors.white,
                size: 30,
              ),
            );
          case TorchState.off:
            return IconButton(
              onPressed: () => cameraController.toggleTorch(),
              icon: Icon(
                Icons.flash_off_outlined,
                color: Colors.white,
                size: 30,
              ),
            );
          case TorchState.auto:
            return IconButton(
              onPressed: () => cameraController.toggleTorch(),
              icon: Icon(
                Icons.flash_auto_outlined,
                color: Colors.white,
                size: 30,
              ),
            );
          case TorchState.unavailable:
            return IconButton(
              onPressed: () => cameraController.toggleTorch(),
              icon: Icon(
                Icons.no_flash_outlined,
                color: Colors.white,
                size: 30,
              ),
            );
        }
      },
    );
  }
}
