import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_scanner_overlay/qr_scanner_overlay.dart';

class QrCodeScanner extends StatefulWidget {
  const QrCodeScanner({super.key});

  @override
  State<QrCodeScanner> createState() => _QrCodeScannerState();
}

class _QrCodeScannerState extends State<QrCodeScanner> {
  final MobileScannerController cameraController = MobileScannerController();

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
            onDetect: (result) {
              print(result);
            },
          ),

          QRScannerOverlay(
            borderColor: Colors.green,
            scanAreaSize: Size(280, 280),
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: 100,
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
              icon: Icon(Icons.flash_on_outlined, color: Colors.white),
            );
          case TorchState.off:
            return IconButton(
              onPressed: () => cameraController.toggleTorch(),
              icon: Icon(Icons.flash_off_outlined, color: Colors.white),
            );
          case TorchState.auto:
            return IconButton(
              onPressed: () => cameraController.toggleTorch(),
              icon: Icon(Icons.flash_auto_outlined, color: Colors.white),
            );
          case TorchState.unavailable:
            return IconButton(
              onPressed: () => cameraController.toggleTorch(),
              icon: Icon(Icons.no_flash_outlined, color: Colors.white),
            );
        }
      },
    );
  }
}
