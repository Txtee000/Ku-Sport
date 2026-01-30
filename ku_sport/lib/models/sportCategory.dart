class SportCategory {
  final String _categoryName;
  final String _image;

  SportCategory(String name, image) : _categoryName = name, _image = image;

  String get name => _categoryName;
  String get image => _image;
}
