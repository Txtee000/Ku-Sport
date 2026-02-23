import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_scanner_overlay/qr_scanner_overlay.dart';

class QrCodeScanner extends StatefulWidget {
  const QrCodeScanner({super.key});

  @override
  State<QrCodeScanner> createState() => _QrCodeScannerState();
}

class _QrCodeScannerState extends State<QrCodeScanner> {
  late MobileScannerController cameraController;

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
                  builder: (context) => AlertDialog(
                    title: const Text('Booking Approval'),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 10,
                      children: [
                        Center(
                          child: CircleAvatar(
                            backgroundImage: AssetImage(
                              'assets/images/profile/profilePlaceholder.png',
                            ),
                            radius: 40,
                          ),
                        ),
                        Text("Firstname Lastname"),
                        Card(
                          child: Column(
                            children: [
                              ListTile(
                                leading: Icon(Icons.location_on),
                                title: Text("Basketball court"),
                                subtitle: Text('12.00 - 13.00'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    actions: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 10,
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
                                // await Future.delayed(const Duration(milliseconds: 200));
                                // await cameraController.start();
                                Navigator.pop(context);
                              },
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
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text('Confirm'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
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
