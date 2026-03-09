import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ku_sport/models/facility.dart';
import 'package:ku_sport/providers/booking_provider.dart';
import 'package:ku_sport/providers/sport_item_provider.dart';

class PaymentPage extends ConsumerStatefulWidget {
  PaymentPage({super.key});

  @override
  ConsumerState<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> {
  XFile? _slipImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _showFullPaymentImage() async {
    await showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            alignment: Alignment.topRight,
            children: [
              InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Image.asset(
                  'assets/images/payment-fullsize.jpg',
                  fit: BoxFit.contain,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showImageSourceActionSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text('Image from Gallery'),
              onTap: () async {
                Navigator.pop(context);
                await _pickSlipImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () async {
                Navigator.pop(context);
                await _pickSlipImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickSlipImage(ImageSource source) async {
    final XFile? selected = await _picker.pickImage(
      source: source,
      imageQuality: 95,
    );

    if (selected == null) {
      return;
    }

    setState(() {
      _slipImage = selected;
    });
  }

  void _confirmPayment(BuildContext context) {
    if (_slipImage == null) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('ยืนยันการชำระเงินเรียบร้อย')),
    );
  }

  Widget _buildActionButton({
    required String label,
    required VoidCallback? onTap,
  }) {
    final bool enabled = onTap != null;
    return SizedBox(
      width: 230,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
            colors: enabled
                ? [Color(0xFF006E72), Color(0xFF39D27A)]
                : [Color(0xFF78989A), Color(0xFF9FB5A8)],
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(28),
            onTap: onTap,
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _calculateTotalPrice(WidgetRef ref) {
    final booking = ref.watch(bookingProvider);
    final docId = booking.docId;
    if (docId == null || docId.isEmpty) {
      return 0;
    }

    final item = ref.watch(sportItemSingleProvider(docId));
    if (item is! Facility) {
      return 0;
    }

    final start = booking.startTime;
    final end = booking.endTime;
    if (start == null || end == null || end <= start) {
      return 0;
    }

    final durationHours = end - start;
    return (durationHours * item.pricePerHour * booking.quantity).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final totalPrice = _calculateTotalPrice(ref);

    return Scaffold(
      body: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 48),
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        
        child: Column(
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                onPressed: () {
                  Navigator.popUntil(
                    context,
                    (route) => route.settings.name == '/info',
                  );
                },
                icon: Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 36,
                ),
              ),
            ),
            SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ยอดชำระเงิน',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2D2D2D),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '฿ ${totalPrice.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 20,
                      color: Color(0xFF2D2D2D),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 28),
            Container(
              width: 330,
              height: 330,
              padding: EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Image.asset(
                'assets/images/payment.jpg',
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(height: 28),
                _buildActionButton(
                  label: 'View full image',
                  onTap: _showFullPaymentImage,
                ),
            SizedBox(height: 14),
                _buildActionButton(
                  label: _slipImage == null ? 'Upload image' : 'Uploaded',
                  onTap: _showImageSourceActionSheet,
                ),
            SizedBox(height: 14),
            _buildActionButton(
              label: 'Confirm',
              onTap: _slipImage == null ? null : () => _confirmPayment(context),
            ),
          ],
        ),
      ),
    );
  }
}
