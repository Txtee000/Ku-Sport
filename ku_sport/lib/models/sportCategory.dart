class SportCategory {
  final String _categoryName;
  final String _image;
  final List<String> _types = [];

  SportCategory(this._categoryName, this._image);

  String get categoryName => _categoryName;
  String get image => _image;
  List<String> get types => _types;
}
