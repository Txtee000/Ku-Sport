import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gallery_saver_plus/gallery_saver.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ku_sport/service/booking_service.dart';

class Payment extends ConsumerStatefulWidget {
  final String bookingId;
  const Payment({super.key, required this.bookingId});

  @override
  ConsumerState<Payment> createState() => _PaymentState();
}

class _PaymentState extends ConsumerState<Payment> {
  File? selectedImage;
  final bookingService = FireStoreBookingService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment'), centerTitle: true),
      body: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/background.png"),
            fit: BoxFit.cover,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            spacing: 10,
            children: [
              Text(
                'Session expires in...',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: EdgeInsets.only(left: 20, right: 20, top: 10),
                child: Column(
                  spacing: 2,
                  children: [
                    Image.asset(
                      'assets/images/prompt-pay-logo.png',
                      fit: BoxFit.contain,
                      height: 40,
                    ),
                    SizedBox(height: 10),
                    Image.asset(
                      'assets/images/qr_promptpay.png',
                      height: 200,
                      // width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                    const Text('นายABC XYZ'),
                    TextButton(
                      onPressed: () async {
                        try {
                          final success = await GallerySaver.saveImage(
                            'https://firebasestorage.googleapis.com/v0/b/ku-sport-96105.firebasestorage.app/o/qr_promptpay.png?alt=media&token=bba51982-04d3-4872-94a4-102c243ca635',
                          );
                          if (success ?? false) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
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
                padding: EdgeInsets.all(10),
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
                        backgroundColor: Color.fromRGBO(61, 61, 61, 0.3),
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
                        // change booking status to cancel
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
                      onPressed: () {
                        if (selectedImage != null) {
                          bookingService.updateBooking(widget.bookingId, {
                            'status': 'confirmed',
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Booking Success!'),
                              backgroundColor: Colors.green,
                            ),
                          );

                          Navigator.pop(context);
                          Navigator.pop(context);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Please upload slip before confirm payment',
                              ),
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: Color.fromRGBO(61, 61, 61, 0.5),
                              elevation: 0,
                            ),
                          );
                        }
                      },
                      child: const Text(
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
      ),
    );
  }
}
