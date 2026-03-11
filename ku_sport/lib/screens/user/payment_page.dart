import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gallery_saver_plus/gallery_saver.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ku_sport/models/booking.dart';
import 'package:ku_sport/service/booking_service.dart';
import 'package:ku_sport/service/payment_service.dart';


class Payment extends ConsumerStatefulWidget {
  final String bookingId;
  final String name;
  const Payment({super.key, required this.bookingId, required this.name});

  @override
  ConsumerState<Payment> createState() => _PaymentState();
}

class _PaymentState extends ConsumerState<Payment> {
  File? selectedImage;
  final bookingService = FireStoreBookingService();
  final paymentService = PaymentService();
  late Stream<Booking?> _bookingStream;
  bool _isSubmitting = false;

  Timer? _timer;

  final ValueNotifier<Duration> _timeRemaining = ValueNotifier(Duration.zero);

  void _startTimer(Booking booking) {
    if (_timer != null && _timer!.isActive) return;

    final expirationTime = booking.paymentExpiresAt!.toDate();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      final now = DateTime.now();
      _timeRemaining.value = expirationTime.difference(now);

      if (_timeRemaining.value.inSeconds <= 0) {
        _timer?.cancel();

        bookingService.updateBooking(widget.bookingId, {'status': 'expired'});

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Payment failed, Cancel booking!'),
              backgroundColor: Colors.red,
            ),
          );

          Navigator.pop(context);
          Navigator.pop(context);
        }
      }
    });
  }

  String _formatDuration(Duration duration) {
    if (duration.isNegative) return "00:00";
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  void initState() {
    super.initState();
    // Initialize the stream once
    _bookingStream = bookingService.getSingleBookingStream(widget.bookingId);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timeRemaining.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment'), centerTitle: true),
      body: StreamBuilder(
        stream: _bookingStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Text('Error: ${snapshot.error}');
          }

          if (snapshot.hasData && snapshot.data != null) {
            _startTimer(snapshot.data!);
          }

          return Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/background.png"),
                fit: BoxFit.cover,
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                spacing: 10,
                children: [
                  ValueListenableBuilder<Duration>(
                    valueListenable: _timeRemaining,
                    builder: (context, duration, child) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 5,
                        children: [
                          const Text(
                            'Session expires in...',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                          Text(
                            _formatDuration(duration),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  Container(
                    height: 100,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 10,
                      children: [
                        snapshot.data!.type == 'equipment'
                            ? Text(
                                'name : ${widget.name} ${snapshot.data!.quantity}x',
                                style: TextStyle(fontSize: 20),
                              )
                            : Text(
                                'name : ${widget.name}',
                                style: TextStyle(fontSize: 20),
                              ),
                        Text(
                          'Total : ${snapshot.data!.price} baht',
                          style: TextStyle(fontSize: 15),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.only(
                      left: 20,
                      right: 20,
                      top: 10,
                    ),
                    child: Column(
                      spacing: 2,
                      children: [
                        Image.asset(
                          'assets/images/prompt-pay-logo.png',
                          fit: BoxFit.contain,
                          height: 40,
                        ),
                        const SizedBox(height: 10),
                        Image.asset(
                          'assets/images/qr_promptpay.png',
                          height: 200,
                          fit: BoxFit.contain,
                        ),
                        const Text('นายณัชพล ทำนุ'),
                        TextButton(
                          onPressed: () async {
                            try {
                              final success = await GallerySaver.saveImage(
                                'https://firebasestorage.googleapis.com/v0/b/ku-sport-96105.firebasestorage.app/o/qr_promptpay.png?alt=media&token=bba51982-04d3-4872-94a4-102c243ca635',
                              );
                              if (success ?? false) {
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Saved image to gallery'),
                                    behavior: SnackBarBehavior.floating,
                                    backgroundColor: Color.fromRGBO(
                                      61,
                                      61,
                                      61,
                                      0.5,
                                    ),
                                    elevation: 0,
                                  ),
                                );
                              }
                            } catch (e) {
                              print(e.toString());
                            }
                          },
                          child: const Text('Save image'),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    height: 350,
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: selectedImage != null
                              ? Image.file(selectedImage!, fit: BoxFit.fill)
                              : null,
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            backgroundColor: const Color.fromRGBO(
                              61,
                              61,
                              61,
                              0.3,
                            ),
                          ),
                          onPressed: () async {
                            try {
                              final picker = ImagePicker();
                              final pickedFile = await picker.pickImage(
                                source: ImageSource.gallery,
                              );

                              if (pickedFile != null) {
                                if (!mounted) return;
                                setState(() {
                                  selectedImage = File(pickedFile.path);
                                });
                              }
                            } catch (e) {
                              print(e.toString());
                            }
                          },
                          child: const Text(
                            'Upload Slip',
                            style: TextStyle(
                              color: Color.fromRGBO(0, 163, 44, 1),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Row(
                    spacing: 10,
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            bookingService.updateBooking(widget.bookingId, {
                              'status': 'cancelled',
                            });

                            Navigator.pop(context);
                            Navigator.pop(context);
                          },
                          child: const Text('Cancel'),
                        ),
                      ),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () async {
                            if (selectedImage != null) {
                              setState(() {
                                _isSubmitting = true;
                              });
                              final (status, qrData) = await paymentService
                                  .extractQrData(selectedImage!);

                              switch (status) {
                                case QrScanStatus
                                    .success: // check 1 baht for now
                                  final paymentStatus = await paymentService
                                      .checkSlip(
                                        qrData: qrData!,
                                        expectedAmount: snapshot.data!.price!,
                                      );

                                  await bookingService
                                      .updateBooking(widget.bookingId, {
                                        'payAttemptLeft':
                                            snapshot.data!.payAttemptLeft! - 1,
                                      });

                                  // decrease payment attempt

                                  switch (paymentStatus) {
                                    case SlipCheckStatus.success:
                                      bookingService.updateBooking(
                                        widget.bookingId,
                                        {'status': 'confirmed'},
                                      );
                                      if (mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text('Booking Success!'),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                        Navigator.pop(context);
                                        Navigator.pop(context);
                                      }
                                      break;
                                    case SlipCheckStatus.invalidAmount:
                                      if (mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'The transfer amount does not match the booking price. (${snapshot.data!.payAttemptLeft! - 1} attempt left)',
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                      break;
                                    case SlipCheckStatus.wrongReceiver:
                                      if (mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'This slip was transferred to the wrong bank account. (${snapshot.data!.payAttemptLeft! - 1} attempt left)',
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                      break;
                                    case SlipCheckStatus.duplicateOrInvalid:
                                      if (mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'This slip has already been used or is invalid. (${snapshot.data!.payAttemptLeft! - 1} attempt left)',
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                      break;
                                    case SlipCheckStatus.apiError:
                                      if (mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Connection error verifying slip. Please try again. ',
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                      break;
                                  }

                                  if (snapshot.data!.payAttemptLeft! <= 0) {
                                    // no more attempt left cancel booking
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'No attempt left, Cancel booking!!',
                                        ),
                                        backgroundColor: Colors.red,
                                      ),
                                    );

                                    bookingService.updateBooking(
                                      widget.bookingId,
                                      {'status': 'cancelled'},
                                    );

                                    Navigator.pop(context);
                                    Navigator.pop(context);
                                  }

                                  break;
                                case QrScanStatus.noQrFound:
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'No QR code detected, Please try again.',
                                        ),
                                        backgroundColor: Colors.orange,
                                      ),
                                    );
                                  }
                                  break;
                                case QrScanStatus.error:
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Failed to read the image, Please try again.',
                                        ),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }

                                  break;
                              }
                              setState(() {
                                _isSubmitting = false;
                              });
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Please upload slip before confirm payment',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: Color.fromRGBO(
                                    61,
                                    61,
                                    61,
                                    0.5,
                                  ),
                                  elevation: 0,
                                ),
                              );
                            }
                          },
                          child: _isSubmitting
                              ? Center(child: CircularProgressIndicator())
                              : Text(
                                  'Confirm',
                                  style: TextStyle(color: Colors.white),
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
