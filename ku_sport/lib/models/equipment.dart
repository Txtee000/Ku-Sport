import 'package:ku_sport/models/sport_item.dart';

class Equipment extends SportItem {
  final String noun;

  Equipment({
    required super.docId,
    required super.category,
    required super.name,
    required super.image,
    required super.description,
    required super.quantity,
    required this.noun,
  }) : super(
         location: "กองกีฬาศิลปะและวัฒนธรรม KU",
         openTime: 9,
         closeTime: 20,
       );

  factory Equipment.fromMap(Map<String, dynamic> data, String documentId) {
    return Equipment(
      docId: documentId,
      category: data['category'] ?? '',
      name: data['name'] ?? '',
      image: data['image'] ?? '',
      quantity: data['quantity']?.toInt() ?? 0,
      noun: data['noun'] ?? '',
      description: data['description'] ?? '',
    );
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'type': 'equipment',
      'category': category,
      'name': name,
      'image': image,
      'quantity': quantity,
      'noun': noun,
      'description': description,
    };
  }
}
