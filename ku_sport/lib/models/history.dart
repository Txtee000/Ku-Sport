class UsageHistory {
  final String _username;
  final String _date;
  final String _startTime;
  final String _endTime;

  UsageHistory(
    this._username,
    String this._date,
    String this._startTime,
    String this._endTime,
  );

  String get username => _username;
  String get starTime => _startTime;
  String get date => _date;
  String get endTime => _endTime;
}
