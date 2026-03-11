import 'dart:convert';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:http/http.dart' as http;

enum QrScanStatus { success, noQrFound, error }

enum SlipCheckStatus {
  success,
  invalidAmount,
  wrongReceiver,
  duplicateOrInvalid,
  apiError,
}

class PaymentService {
  // Future<(QrScanStatus, String?)> extractQrData(File imageFile) async {
  //   final controller = MobileScannerController();
  //
  //   try {
  //     final BarcodeCapture? capture = await controller.analyzeImage(
  //       imageFile.path,
  //     );
  //     if (capture != null && capture.barcodes.isNotEmpty) {
  //       return (QrScanStatus.success, capture.barcodes.first.rawValue);
  //     } else {
  //       return (QrScanStatus.noQrFound, null);
  //     }
  //   } catch (e) {
  //     return (QrScanStatus.error, null);
  //   } finally {
  //     controller.dispose();
  //   }
  // }
  Future<(QrScanStatus, String?)> extractQrData(File imageFile) async {
    // 1. Setup the scanner specifically for QR codes
    final barcodeScanner = BarcodeScanner(formats: [BarcodeFormat.qrCode]);

    try {
      // 2. Convert your File into an ML Kit InputImage
      final inputImage = InputImage.fromFilePath(imageFile.path);

      // 3. Process the image
      final List<Barcode> barcodes = await barcodeScanner.processImage(
        inputImage,
      );

      if (barcodes.isNotEmpty) {
        // Return the first QR code found
        return (QrScanStatus.success, barcodes.first.rawValue);
      } else {
        return (QrScanStatus.noQrFound, null);
      }
    } catch (e) {
      print("QR Scan Error: $e");
      return (QrScanStatus.error, null);
    } finally {
      // Clean up memory
      barcodeScanner.close();
    }
  }

  // api document
  // https://developers.slipmate.ai/verify-by-qr-data-14006097e0

  Future<SlipCheckStatus> checkSlip({
    required String qrData,
    required int expectedAmount,
  }) async {
    final expectedReceiverName = 'นาย ณัชพล ท';

    final URL = 'https://api.slipmate.ai/open-api/v1/verify';

    final header = {
      'X-API-KEY': dotenv.env['CHECK_SLIP'] ?? '',
      'Content-Type': 'application/json',
    };

    final body = jsonEncode({'qrData': qrData, "allowDuplicate": true});

    try {
      final response = await http.post(
        Uri.parse(URL),
        headers: header,
        body: body,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;

        final paidAmount = responseData['amount'];
        final receiverNameThai = responseData['receiver']['displayName'] ?? '';

        if (paidAmount != expectedAmount) {
          // check pay amount
          return SlipCheckStatus.invalidAmount;
        }

        // check receiver
        if (!receiverNameThai.contains(expectedReceiverName)) {
          return SlipCheckStatus.wrongReceiver;
        }

        return SlipCheckStatus.success;
      } else if (response.statusCode == 400) {
        return SlipCheckStatus.duplicateOrInvalid;
      } else {
        print('API Server Error: ${response.statusCode}');
        return SlipCheckStatus.apiError;
      }
    } catch (e) {
      print('server ${e.toString()}');
      return SlipCheckStatus.apiError;
    }
  }
}
