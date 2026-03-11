import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ku_sport/models/equipment.dart';
import 'package:ku_sport/models/facility.dart';
import 'package:ku_sport/models/sport_item.dart';
import 'package:ku_sport/providers/sport_item_provider.dart';
import 'package:ku_sport/screens/admin/edit_sport_item_info/widgets/change_image.dart';
import 'package:ku_sport/screens/admin/edit_sport_item_info/widgets/number_edit_dialog.dart';
import 'package:ku_sport/screens/admin/edit_sport_item_info/widgets/text_edit_dialog.dart';
import 'package:ku_sport/screens/admin/edit_sport_item_info/widgets/edit_sport_item_desc_dialog.dart';
import 'package:ku_sport/service/block_date_service.dart';
import 'package:table_calendar/table_calendar.dart';

class EditSportItemInfo extends ConsumerStatefulWidget {
  final String docId;
  const EditSportItemInfo({super.key, required this.docId});

  @override
  ConsumerState<EditSportItemInfo> createState() => _EditSportItemInfoState();
}

class _EditSportItemInfoState extends ConsumerState<EditSportItemInfo> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;

  bool _isSuspended = false;

  final blockDateService = BlockDateService();

  List<DateTime> _disabledDates = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
    _selectedDay = _focusedDay;

    _loadDisabledDatesForMonth(_focusedDay);
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadDisabledDatesForMonth(DateTime month) async {
    setState(() => _isLoading = true);

    List<DateTime> fetchedDates = await blockDateService
        .getDisabledDatesUsingTimestamp(widget.docId, month.year, month.month);

    setState(() {
      _disabledDates = fetchedDates;
      _isLoading = false;
    });
  }

  bool _isDayDisabled(DateTime day) {
    return _disabledDates.any((disabledDay) => isSameDay(disabledDay, day));
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(sportItemSingleProvider2(widget.docId));

    return Scaffold(
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: Text('An error occurred: $error')),
        data: (sportItem) {
          return Column(
            children: [
              SizedBox(
                // header part
                height: 200,
                width: double.infinity,
                child: Stack(
                  children: [
                    Image.asset(
                      "assets/images/categoryPlaceholder.png",
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Container(
                      // ทำให้ภาพมืิดลง
                      color: const Color.fromARGB(160, 0, 0, 0),
                    ),
                    Padding(
                      padding: EdgeInsetsGeometry.only(
                        left: 24,
                        right: 32,
                        top: 60,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Icon(Icons.arrow_back),
                            iconSize: 40,
                            color: Colors.white,
                          ),
                          Expanded(
                            child: Text(
                              "${sportItem.name}",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                              ),
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // body part
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.all(15),
                        child: Column(
                          spacing: 10,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 10,
                              children: [
                                _changeImage(sportItem.docId, sportItem.image),
                                Expanded(
                                  child: Column(
                                    spacing: 10,
                                    children: [
                                      _customTextEdit(
                                        label: 'Name',
                                        text: sportItem.name,
                                        onPress: () {
                                          showTextEditDialog(
                                            context: context,
                                            title: 'Edit sport item name',
                                            labelText: 'Item name',
                                            initialValue: sportItem.name,
                                            onConfirm: (value) => ref
                                                .read(
                                                  sportItemNotifierProvider
                                                      .notifier,
                                                )
                                                .updateItemFields(
                                                  docId: sportItem.docId,
                                                  updates: {'name': value},
                                                ),
                                          );
                                        },
                                      ),

                                      if (sportItem is Facility)
                                        _customTextEdit(
                                          label: 'Price per hour',
                                          text: (sportItem as Facility)
                                              .pricePerHour
                                              .toString(),
                                          onPress: () {
                                            showNumberEditDialog(
                                              context: context,
                                              isTime: false,
                                              title: 'Edit sport item price',
                                              labelText: 'Price per hour',
                                              initialValue: sportItem
                                                  .pricePerHour
                                                  .toString(),
                                              onConfirm: (value) => ref
                                                  .read(
                                                    sportItemNotifierProvider
                                                        .notifier,
                                                  )
                                                  .updateItemFields(
                                                    docId: sportItem.docId,
                                                    updates: {
                                                      'price_per_hour':
                                                          int.parse(value),
                                                    },
                                                  ),
                                            );
                                          },
                                        ),

                                      if (sportItem is Equipment) ...[
                                        _customTextEdit(
                                          label: 'Noun',
                                          text: (sportItem as Equipment).noun
                                              .toString(),
                                          onPress: () {
                                            showTextEditDialog(
                                              context: context,
                                              title: 'Edit sport item noun',
                                              labelText: 'Noun',
                                              initialValue: sportItem.noun,
                                              onConfirm: (value) => ref
                                                  .read(
                                                    sportItemNotifierProvider
                                                        .notifier,
                                                  )
                                                  .updateItemFields(
                                                    docId: sportItem.docId,
                                                    updates: {'noun': value},
                                                  ),
                                            );
                                          },
                                        ),

                                        _customTextEdit(
                                          label: 'Quantity',
                                          text: (sportItem as Equipment)
                                              .quantity
                                              .toString(),
                                          onPress: () {
                                            showNumberEditDialog(
                                              context: context,
                                              isTime: false,
                                              title: 'Change quantity',
                                              labelText: 'Quantity',
                                              initialValue: sportItem.quantity
                                                  .toString(),
                                              onConfirm: (value) => ref
                                                  .read(
                                                    sportItemNotifierProvider
                                                        .notifier,
                                                  )
                                                  .updateItemFields(
                                                    docId: sportItem.docId,
                                                    updates: {
                                                      'quantity': int.parse(
                                                        value,
                                                      ),
                                                    },
                                                  ),
                                            );
                                          },
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            if (sportItem is Facility)
                              Row(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                spacing: 10,
                                children: [
                                  Expanded(
                                    child: _customTextEdit(
                                      label: 'open time',
                                      text: sportItem.openTime.toString(),
                                      onPress: () {
                                        showNumberEditDialog(
                                          context: context,
                                          isTime: true,
                                          title: 'Change open time',
                                          labelText: 'Open time',
                                          initialValue: sportItem.openTime
                                              .toString(),
                                          onConfirm: (value) => ref
                                              .read(
                                                sportItemNotifierProvider
                                                    .notifier,
                                              )
                                              .updateItemFields(
                                                docId: sportItem.docId,
                                                updates: {
                                                  'open_time': int.parse(value),
                                                },
                                              ),
                                        );
                                      },
                                    ),
                                  ),
                                  Expanded(
                                    child: _customTextEdit(
                                      label: 'close time',
                                      text: sportItem.closeTime.toString(),
                                      onPress: () {
                                        showNumberEditDialog(
                                          context: context,
                                          isTime: true,
                                          title: 'Change close time',
                                          labelText: 'Close time',
                                          initialValue: sportItem.closeTime
                                              .toString(),
                                          onConfirm: (value) => ref
                                              .read(
                                                sportItemNotifierProvider
                                                    .notifier,
                                              )
                                              .updateItemFields(
                                                docId: sportItem.docId,
                                                updates: {
                                                  'close_time': int.parse(
                                                    value,
                                                  ),
                                                },
                                              ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),

                            Container(
                              padding: EdgeInsets.all(5),
                              color: Colors.grey.shade200,
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('Description'),
                                      IconButton(
                                        iconSize: 18,
                                        onPressed: () {
                                          showEditDescriptionDialog(
                                            context,
                                            description: sportItem.description,
                                            docId: sportItem.docId,
                                          );
                                        },
                                        icon: Icon(
                                          Icons.edit,
                                          color: Colors.green.shade600,
                                        ),
                                      ),
                                    ],
                                  ),

                                  Text(sportItem.description),
                                ],
                              ),
                            ),

                            _isLoading
                                ? Center(child: CircularProgressIndicator())
                                : TableCalendar(
                                    firstDay: DateTime.utc(2010, 10, 16),
                                    lastDay: DateTime.utc(2030, 3, 14),
                                    focusedDay: _focusedDay,
                                    rowHeight: 55,
                                    daysOfWeekVisible: false,
                                    selectedDayPredicate: (day) {
                                      return isSameDay(_selectedDay, day);
                                    },
                                    onDaySelected: (selectedDay, focusedDay) {
                                      setState(() {
                                        _selectedDay = selectedDay;
                                        _focusedDay =
                                            focusedDay; // Up// date focusedDay to keep the month visible
                                        _focusedDay = _selectedDay;

                                        if (_isDayDisabled(selectedDay)) {
                                          _isSuspended = true;
                                        } else {
                                          _isSuspended = false;
                                        }
                                      });
                                    },
                                    onPageChanged: (focusedDay) {
                                      _focusedDay = focusedDay;
                                      _loadDisabledDatesForMonth(
                                        focusedDay,
                                      ); // Fetch new data when swiping months
                                    },
                                    headerStyle: HeaderStyle(
                                      formatButtonVisible: false,
                                    ),
                                    calendarBuilders: CalendarBuilders(
                                      defaultBuilder:
                                          (context, day, focusedDay) {
                                            if (_isDayDisabled(day)) {
                                              return _redDayWidget(day);
                                            }
                                            return _dayWidget(day);
                                          },
                                      todayBuilder: (context, day, focusedDay) {
                                        if (_isDayDisabled(day)) {
                                          return _redDayWidget(day);
                                        }
                                        return _dayWidget(day);
                                      },
                                      selectedBuilder: (context, day, focusedDay) {
                                        bool isRedDay = _isDayDisabled(day);

                                        return Padding(
                                          padding: const EdgeInsets.all(5),
                                          child: Container(
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: const Color.fromRGBO(
                                                  41,
                                                  41,
                                                  41,
                                                  1,
                                                ),
                                                width: 1.5,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              color: isRedDay
                                                  ? Colors.red
                                                  : Colors.green,
                                            ),
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Column(
                                                children: [
                                                  Text(
                                                    '${DateFormat('E').format(day)}',
                                                    style: TextStyle(
                                                      color: isRedDay
                                                          ? Colors.white
                                                          : Colors.black,
                                                    ),
                                                  ),
                                                  Text(
                                                    '${day.day}',
                                                    style: TextStyle(
                                                      color: isRedDay
                                                          ? Colors.white
                                                          : Colors.black,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                          ],
                        ),
                      ),
                      if (_isLoading) ...[
                        SizedBox.shrink(),
                      ] else ...[
                        _isSuspended
                            ? ElevatedButton(
                                onPressed: () async {
                                  await blockDateService.removeDisabledDate(
                                    widget.docId,
                                    _selectedDay,
                                  );

                                  await _loadDisabledDatesForMonth(_focusedDay);

                                  setState(() {
                                    _isSuspended = false;
                                  });
                                },
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.only(left: 30, right: 30),
                                  elevation: 0,
                                  backgroundColor: Colors.green.shade300,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text(
                                  'Resume',
                                  style: TextStyle(color: Colors.white),
                                ),
                              )
                            : ElevatedButton(
                                onPressed: () async {
                                  await blockDateService.addDisabledDate(
                                    widget.docId,
                                    _selectedDay,
                                  );

                                  await _loadDisabledDatesForMonth(_focusedDay);
                                  setState(() {
                                    _isSuspended = true;
                                  });
                                },
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.only(left: 30, right: 30),
                                  elevation: 0,
                                  backgroundColor: Colors.red.shade300,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text(
                                  'Suspend',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _dayWidget(DateTime day) {
    return Padding(
      padding: EdgeInsets.all(5),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: Color.fromRGBO(41, 41, 41, 1), width: 1.5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            // mainAxisSize: MainAxisSize.min,
            children: [
              Text('${DateFormat('E').format(day)}'),
              Text('${day.day}'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _redDayWidget(DateTime day) {
    return Padding(
      padding: EdgeInsets.all(5),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: Color.fromRGBO(41, 41, 41, 1), width: 1.5),
          borderRadius: BorderRadius.circular(10),
          color: Colors.red.shade300,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            // mainAxisSize: MainAxisSize.min,
            children: [
              Text('${DateFormat('E').format(day)}'),
              Text('${day.day}'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _customTextEdit({
    required String label,
    required String text,
    required Function onPress,
  }) {
    return Container(
      // height: 50,
      padding: EdgeInsets.all(5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color.fromRGBO(41, 41, 41, 1), width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 10)),
              Text(text, overflow: TextOverflow.ellipsis),
            ],
          ),
          IconButton(
            iconSize: 18,
            onPressed: () {
              onPress();
            },
            icon: Icon(Icons.edit, color: Colors.green.shade600),
          ),
        ],
      ),
    );
  }

  Widget _changeImage(String docId, String image) {
    return Stack(
      alignment: AlignmentDirectional.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: !image.isEmpty
              ? Image.network(image, height: 125, width: 125, fit: BoxFit.cover)
              : Image.asset(
                  "assets/images/categoryPlaceholder.png",
                  height: 125,
                  width: 125,
                  fit: BoxFit.cover,
                ),
        ),
        IconButton(
          onPressed: () {
            showEditImageDialog(context, docId: docId, image: image);
          },
          icon: Opacity(opacity: 0.7, child: Icon(Icons.photo)),
          iconSize: 30,
        ),
      ],
    );
  }
}
