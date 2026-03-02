import 'package:ku_sport/models/sport_item.dart';

class Equipment extends SportItem {
  final String _itemId;
  final String _category;
  final String _name;
  final String _image;
  final int _quantity;
  final String _noun;

  final String _location = "กองกีฬาศิลปะและวัฒนธรรม KU";
  final int _openTime = 9;
  final int _closeTime = 20;

  Equipment(
    this._itemId,
    this._category,
    this._name,
    this._image,
    this._quantity,
    this._noun,
  );

  @override
  String get itemId => _itemId;
  @override
  String get category => _category;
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
  int get quantity => _quantity;

  String get noun => _noun;

  factory Equipment.fromMap(Map<String, dynamic> data) {
    return Equipment(
      data['item_id'] ?? '',
      data['category'] ?? '',
      data['name'] ?? '',
      data['image'] ?? '',
      data['quantity']?.toInt() ?? 0,
      data['noun'] ?? '',
    );
  }
}
