import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Required for inputFormatters

void showNumberEditDialog({
  required BuildContext context,
  required String title,
  required String labelText,
  required String initialValue,
  required void Function(String newValue) onConfirm,
  required bool isTime,
}) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return NumberEditDialogWidget(
        title: title,
        labelText: labelText,
        initialValue: initialValue,
        onConfirm: onConfirm,
        isTime: isTime,
      );
    },
  );
}

class NumberEditDialogWidget extends StatefulWidget {
  final String title;
  final String labelText;
  final String initialValue;
  final void Function(String newValue) onConfirm;
  final bool isTime;

  const NumberEditDialogWidget({
    super.key,
    required this.title,
    required this.labelText,
    required this.initialValue,
    required this.onConfirm,
    required this.isTime,
  });

  @override
  State<NumberEditDialogWidget> createState() => _NumberEditDialogWidgetState();
}

class _NumberEditDialogWidgetState extends State<NumberEditDialogWidget> {
  late TextEditingController textController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    textController = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: textController,
          // 1. Show number keyboard
          keyboardType: TextInputType.number,

          // 2. Block non-number characters
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],

          decoration: InputDecoration(
            labelText: widget.labelText,
            border: const OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a number';
            }
            // Extra safety check to ensure it's a valid number
            if (int.tryParse(value.trim()) == null) {
              return 'Invalid number format';
            }

            final int? number = int.tryParse(value);

            if (number != null && number <= 0) {
              return 'Number cant be negative';
            }

            if (widget.isTime) {
              if (number != null && (number < 1 || number > 24)) {
                return 'Number must be between 1 and 24';
              }
            }

            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green.shade600,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            elevation: 0,
          ),
          onPressed: _handleConfirm,
          child: const Text('Confirm', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Future<void> _handleConfirm() async {
    if (_formKey.currentState!.validate()) {
      try {
        // Pass the string back. You can parse it to int in your Riverpod logic.
        widget.onConfirm(textController.text.trim());

        // Close the dialog
        Navigator.pop(context);
      } catch (e) {
        // Show error and keep dialog open
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}
