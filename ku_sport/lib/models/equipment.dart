import 'package:ku_sport/models/sportItem.dart';

class Equipment extends SportItem {
  final String _id;
  final String _sportId;
  final String _name;
  final String _image;
  final int _stock;
  final String _noun;

  final String _location = "กองกีฬาศิลปะและวัฒนธรรม KU";
  final int _openTime = 9;
  final int _closeTime = 20;
  
  final List<int> _bookedTime = []; 


  Equipment(this._id, this._sportId, this._name, this._image, this._stock, this._noun);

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
  @override
  int get openTime => _openTime;
  @override
  int get closeTime => _closeTime;
  @override
  List<int> get bookedTime => _bookedTime;

  int get stock => _stock;
  String get noun => _noun;
}
