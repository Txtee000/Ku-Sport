import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ku_sport/providers/sport_item_provider.dart';

void showEditImageDialog(
  BuildContext context, {
  // required String name,
  required String docId,
  required String image,
}) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return EditImageDialogWidget(docId: docId, image: image);
    },
  );
}

class EditImageDialogWidget extends ConsumerStatefulWidget {
  final String image;
  final String docId;

  const EditImageDialogWidget({
    super.key,
    required this.docId,
    required this.image,
  });

  @override
  ConsumerState<EditImageDialogWidget> createState() =>
      _EditImageDialogWidgetState();
}

class _EditImageDialogWidgetState extends ConsumerState<EditImageDialogWidget> {
  File? selectedImage;

  @override
  Widget build(BuildContext context) {
    return StatefulBuilder(
      builder: (context, setState) {
        return AlertDialog(
          title: const Text('Change Image'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: selectedImage != null
                        ? Image.file(
                            selectedImage!,
                            height: 150,
                            width: 150,
                            fit: BoxFit.cover,
                          )
                        : !widget.image.isEmpty
                        ? Image.network(
                            widget.image,
                            height: 150,
                            width: 150,
                            fit: BoxFit.cover,
                          )
                        : Image.asset(
                            "assets/images/categoryPlaceholder.png",
                            height: 150,
                            width: 150,
                            fit: BoxFit.cover,
                          ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.camera_alt, color: Colors.white),
                    onPressed: () async {
                      final picker = ImagePicker();
                      final pickedFile = await picker.pickImage(
                        source: ImageSource.gallery,
                      );

                      if (pickedFile != null) {
                        setState(() {
                          selectedImage = File(pickedFile.path);
                        });
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              onPressed: () {
                if (selectedImage != null) {
                  ref
                      .watch(sportItemNotifierProvider.notifier)
                      .updateItemImage(
                        file: selectedImage!,
                        docId: widget.docId,
                      );
                }
                Navigator.pop(context);
              },
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
