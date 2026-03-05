import 'package:ku_sport/models/sport_item.dart';

class Facility extends SportItem {
  final int pricePerHour;

  Facility({
    required super.docId,
    required super.category,
    required super.name,
    required super.image,
    required super.location,
    required super.description,
    required super.openTime,
    required super.closeTime,
    required super.quantity, // 0 = closed, 1 = open
    required this.pricePerHour,
  });

  // Helper getter (no need for a full method)
  bool get isOpen => quantity >= 1;

  factory Facility.fromMap(Map<String, dynamic> data, String documentId) {
    return Facility(
      docId: documentId, // INJECTED from Firebase!
      category: data['category'] ?? '',
      name: data['name'] ?? '',
      pricePerHour: (data['price_per_hour'] ?? 0).toInt(),
      openTime: data['open_time']?.toInt() ?? 0,
      closeTime: data['close_time']?.toInt() ?? 0,
      image: data['image'] ?? '',
      location: data['location'] ?? '',
      description: data['description'] ?? '',
      quantity: data['quantity']?.toInt() ?? 1,
    );
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'type': 'facility', // The discriminator for Firebase
      'category': category,
      'name': name,
      'price_per_hour': pricePerHour,
      'open_time': openTime,
      'close_time': closeTime,
      'image': image,
      'location': location,
      'description': description,
      'quantity': quantity,
    };
  }
}
