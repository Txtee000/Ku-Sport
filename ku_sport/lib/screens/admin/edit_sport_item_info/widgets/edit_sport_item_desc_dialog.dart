import 'package:flutter/material.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_sport/providers/sport_item_provider.dart';

void showEditDescriptionDialog(
  BuildContext context, {
  required String description,
  required String docId,
}) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return EditDescriptionDialogWidget(
        description: description,
        docId: docId,
      );
    },
  );
}

class EditDescriptionDialogWidget extends ConsumerStatefulWidget {
  final String description;
  final String docId;

  const EditDescriptionDialogWidget({
    super.key,
    required this.description,
    required this.docId,
  });

  @override
  ConsumerState<EditDescriptionDialogWidget> createState() =>
      _EditDescriptionDialogWidgetState();
}

class _EditDescriptionDialogWidgetState
    extends ConsumerState<EditDescriptionDialogWidget> {
  late TextEditingController descController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    descController = TextEditingController(text: widget.description);
  }

  @override
  void dispose() {
    descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      title: const Text('Edit Description'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: descController,
          maxLines: 5,
          maxLength: 300,
          decoration: const InputDecoration(
            labelText: 'Description',
            alignLabelWithHint: true,
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value != null && value.length > 300) {
              return 'Description cannot exceed 300 characters';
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
        // Assuming your notifier has an updateDescription method
        ref
            .read(sportItemNotifierProvider.notifier)
            .updateItemFields(
              docId: widget.docId,
              updates: {'description': descController.text.trim()},
            );

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}
