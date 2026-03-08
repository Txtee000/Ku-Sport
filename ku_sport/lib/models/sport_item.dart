import 'equipment.dart';
import 'facility.dart';

abstract class SportItem implements Comparable<SportItem> {
  final String docId;
  final String category;
  final String name;
  final String image;
  final String location;
  final String description;
  final int openTime;
  final int closeTime;
  final int quantity;

  SportItem({
    required this.docId,
    required this.category,
    required this.name,
    required this.image,
    required this.location,
    required this.description,
    required this.openTime,
    required this.closeTime,
    required this.quantity,
  });

  // THE ROUTER: Looks at the database document and builds the correct subclass!
  factory SportItem.fromMap(Map<String, dynamic> data, String documentId) {
    final type = data['type'] as String?;

    if (type == 'facility') {
      return Facility.fromMap(data, documentId);
    } else if (type == 'equipment') {
      return Equipment.fromMap(data, documentId);
    } else {
      throw Exception('Unknown or missing SportItem type: $type');
    }
  }

  Map<String, dynamic> toMap();

  @override
  int compareTo(SportItem other) {
    if (this is Facility && other is Equipment) return -1;
    if (this is Equipment && other is Facility) return 1;
    return name.toLowerCase().compareTo(other.name.toLowerCase());
  }
}
