class SportCategory {
  final String _docId;
  final String _categoryName;
  final String _image;

  SportCategory({
    required String docId,
    required String categoryName,
    required String image,
  }) : _docId = docId,
       _categoryName = categoryName,
       _image = image;

  String get docId => _docId;
  String get categoryName => _categoryName;
  String get image => _image;

  factory SportCategory.fromMap(Map<String, dynamic> map, String documentId) {
    return SportCategory(
      docId: documentId,
      categoryName: map['name'] as String? ?? 'Unknown',
      image: map['image'] as String? ?? '',
    );
  }
}
