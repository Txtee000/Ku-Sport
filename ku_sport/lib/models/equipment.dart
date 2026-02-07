class Equipment {
  final String _id;
  final String _sportId;
  final String _name;
  final String _image;
  final int _stock;
  final String _noun;

  Equipment(this._id, this._sportId, this._name, this._image, this._stock, this._noun);

  String get id => _id;
  String get sportId => _sportId;
  String get name => _name; 
  String get image => _image;
  int get stock => _stock;
  String get noun => _noun;
}
