import 'package:flutter/material.dart';

void showTextEditDialog({
  required BuildContext context,
  required String title,
  required String labelText,
  required String initialValue,
  required void Function(String newValue) onConfirm,
}) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return TextEditDialogWidget(
        title: title,
        labelText: labelText,
        initialValue: initialValue,
        onConfirm: onConfirm,
      );
    },
  );
}

class TextEditDialogWidget extends StatefulWidget {
  final String title;
  final String labelText;
  final String initialValue;
  final void Function(String newValue) onConfirm;

  const TextEditDialogWidget({
    super.key,
    required this.title,
    required this.labelText,
    required this.initialValue,
    required this.onConfirm,
  });

  @override
  State<TextEditDialogWidget> createState() => _TextEditDialogWidgetState();
}

class _TextEditDialogWidgetState extends State<TextEditDialogWidget> {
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
          decoration: InputDecoration(
            labelText: widget.labelText,
            border: const OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a value';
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
        widget.onConfirm(textController.text.trim());

        // Just pop it.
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
