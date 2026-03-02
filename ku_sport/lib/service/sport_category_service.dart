import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ku_sport/models/sport_category.dart';

class SportCategoryService {
  final database = FirebaseFirestore.instance;

  Stream<List<SportCategory>> fetchStreamSportCategory() {
    return database
        .collection('category')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => SportCategory.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }
}
