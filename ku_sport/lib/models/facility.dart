import 'package:ku_sport/models/sportItem.dart';

class Facility extends SportItem{
  final String _id;
  final String _sportId;
  final String _name;
  final int _pricePerHour;
  final int _openTime;
  final int _closedTime;
  final String _image;
  final String _location;
  int _status; // 0 = ปิดให้บริการ, 1 = เปิดให้บริการ
  final List<int> _bookedTime = []; // เก็บเวลาที่ถูกจองแล้วในรูปเเบบ ชั่วโมง เช่น 9 = 9:00-10:00

  Facility(this._id, this._sportId, this._name, this._pricePerHour, this._openTime, this._closedTime, this._image, this._location, {int status = 1}) : _status = status;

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
  int get closeTime => _closedTime;
  @override
  List<int> get bookedTime => _bookedTime;
  int get pricePerHour => _pricePerHour;
  int get status => _status;


  set status(int value) {
    _status = value;
  }

  bool isOpen() {
    return _status == 1;
  }
  void openFacility() {
    _status = 1;
  }

  void closeFacility() {
    _status = 0;
  }


  // หากสถานที่ปิดให้บริการ จะไม่สามารถจองได้
  @override
  bool checkBookRange(int start, int end) {
    if (!isOpen()) return false;
    return super.checkBookRange(start, end);
  }

}
