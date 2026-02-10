import 'package:ku_sport/models/sport_item.dart';

class Facility extends SportItem {
  final String _id;
  final String _sportId;
  final String _name;
  final int _pricePerHour;
  final int _openTime;
  final int _closedTime;
  final String _image;
  // พิดกัดใช้สำหรับ google map
  final String _location;
  final double _lat;
  final double _lng;

  Facility(
    this._id,
    this._sportId,
    this._name,
    this._pricePerHour,
    this._openTime,
    this._closedTime,
    this._image,
    this._location,
    this._lat,
    this._lng,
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

  int get pricePerHour => _pricePerHour;
  int get openTime => _openTime;
  int get closedTime => _closedTime;
  double get lat => _lat;
  double get lng => _lng;
}
