import 'package:ku_sport/models/sport_item.dart';

class Facility extends SportItem {
  final String _itemId;
  final String _category;
  final String _name;
  final int _pricePerHour;
  final int _openTime;
  final int _closedTime;
  final String _image;
  final String _location;
  int _quantity; // 0 = ปิดให้บริการ, 1 = เปิดให้บริการ

  Facility(
    this._itemId,
    this._category,
    this._name,
    this._pricePerHour,
    this._openTime,
    this._closedTime,
    this._image,
    this._location, {
    int quantity = 1,
  }) : _quantity = quantity;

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
  int get closeTime => _closedTime;

  int get pricePerHour => _pricePerHour;
  int get quantity => _quantity;

  bool isOpen() {
    return _quantity == 1;
  }

  void openFacility() {
    _quantity = 1;
  }

  void closeFacility() {
    _quantity = 0;
  }

  factory Facility.fromMap(Map<String, dynamic> data) {
    return Facility(
      data['item_id'] ?? '',
      data['category'] ?? '',
      data['name'] ?? '',
      (data['price_per_hour'] ?? 0).toInt(),
      data['open_time']?.toInt() ?? 0,
      data['close_time']?.toInt() ?? 0,
      data['image'] ?? '',
      data['location'] ?? '',
    );
  }
}
