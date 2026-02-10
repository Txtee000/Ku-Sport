import 'package:ku_sport/models/sport_item.dart';

class Equipment extends SportItem {
  final String _id;
  final String _sportId;
  final String _name;
  final String _image;
  final int _stock;
  final String _noun;
  final String _location = "กองกีฬาศิลปะและวัฒนธรรม KU";

  Equipment(
    this._id,
    this._sportId,
    this._name,
    this._image,
    this._stock,
    this._noun,
  );

  @override
  String get id => _id;
  @override
  String get sportId => _sportId;
  @override
  String get name => _name;
  @override
  String get image => _image;
  @override
  String get location => _location;

  int get stock => _stock;
  String get noun => _noun;
}
