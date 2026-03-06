

import 'package:ku_sport/models/booking.dart';
import 'package:ku_sport/models/equipment.dart';
import 'package:ku_sport/models/facility.dart';
import 'package:ku_sport/models/sport_item.dart';
import '../data/mock_booking.dart';
import './sport_item_service.dart';
import '../providers/booking_provider.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_sport/providers/register_provider.dart';
import 'package:ku_sport/providers/user_provider.dart';
import 'dart:io';



List<Booking> bookings = bookingMockData;

List<Booking> getBookingList(String itemId, DateTime date) {
  final List<Booking> bookedTime = [];
  for (final b in bookings) {
    if (itemId == b.docId && date == b.date) {
      bookedTime.add(b);
    }
  }
  bookedTime.sort();
  return bookedTime;
}

List<int> getRangeBookedTime(String itemId, DateTime date) {
  final List<int> bookedTime = [];
  for (final b in bookings) {
    if (b.startTime == null || b.endTime == null || itemId != b.docId) continue;
    if (itemId == b.docId && date != b.date) continue;

    for (final h in rangeToSlots(b.startTime!, b.endTime!)) {
      if (!bookedTime.contains(h)) bookedTime.add(h);
    }
  }
  bookedTime.sort();
  return bookedTime;
}

// use for equipment
int getAvailableStock(String itemId, DateTime date) {
  int borrowed = 0;
  for (final b in bookings) {
    if (itemId == b.docId && date == b.date) {
      borrowed += b.quantity;
    }
  }
  return borrowed;
}

List<int> getAvailableTimeSlots(
  int start,
  int end,
  String itemId,
  DateTime date,
  int onPressedSectionTime,
  int? firstTimeSelected,
  int? lastTimeSelected,
) {
  final allTimeSlots = rangeToSlots(start, end);
  final bookedTime = getRangeBookedTime(itemId, date);

  // ถ้ากำลังเลือกเวลาเริ่มต้น
  if (onPressedSectionTime == 0) {
    // กรองเวลาที่ถูกจองออก (ห้ามเป็นเวลาเริ่ม)
    final notBookedSlots = allTimeSlots
        .where((time) => !bookedTime.contains(time))
        .toList();

    // ถ้ามีเวลาสิ้นสุดแล้ว
    if (lastTimeSelected != null) {
      // กรองเฉพาะเวลาที่ < เวลาสิ้นสุด
      final candidateSlots =
          notBookedSlots.where((t) => t < lastTimeSelected!).toList()..sort();

      // หาเวลาที่ติดกับเวลาสิ้นสุด
      final availableSlots = <int>[];
      for (int time in candidateSlots) {
        final rangeToCheck = List.generate(
          lastTimeSelected! - time - 1,
          (i) => time + 1 + i,
        );

        final hasBookedInBetween = rangeToCheck.any(
          (t) => bookedTime.contains(t),
        );

        if (!hasBookedInBetween) {
          availableSlots.add(time);
        }
      }
      return availableSlots;
    }

    return notBookedSlots;
  }
  // ถ้ากำลังเลือกเวลาสิ้นสุด
  else {
    // ถ้ามีเวลาเริ่มต้นแล้ว
    if (firstTimeSelected != null) {
      // กรองเฉพาะเวลาที่ > เวลาเริ่มต้น
      final candidateSlots =
          allTimeSlots.where((t) => t > firstTimeSelected).toList()..sort();

      // หาเวลาที่ติดกับเวลาเริ่มต้น
      final availableSlots = <int>[];
      for (int time in candidateSlots) {
        final rangeToCheck = List.generate(
          time - firstTimeSelected! - 1,
          (i) => firstTimeSelected! + 1 + i,
        );

        final hasBookedInBetween = rangeToCheck.any(
          (t) => bookedTime.contains(t),
        );

        if (!hasBookedInBetween) {
          availableSlots.add(time);
        }
      }
      return availableSlots;
    }

    // ถ้ายังไม่ได้เลือกเวลาเริ่ม
    // กรองเฉพาะเวลาที่สามารถเป็นเวลาสิ้นสุดได้ต้องมีเวลาว่างอย่างน้อย 1 ชั่วโมงก่อนหน้า
    final availableEndSlots = <int>[];

    for (int time in allTimeSlots) {
      // เช็คว่ามีเวลาว่างก่อนหน้าหรือไม่
      if (time == start) {
        // ถ้าเป็นเวลาแรกสุด เช็คว่าถูกจองหรือไม่
        if (!bookedTime.contains(time)) {
          // ถ้าไม่ถูกจอง หมายความว่ามีช่องว่างก่อนหน้า (สามารถจองได้)
          availableEndSlots.add(time);
        }
        // ถ้าถูกจอง ไม่เพิ่มเข้า list (ไม่แสดง)
      } else {
        // ถ้าไม่ใช่เวลาแรก เช็คว่าเวลาก่อนหน้าว่างหรือไม่
        final prevTime = time - 1;
        if (!bookedTime.contains(prevTime)) {
          // มีเวลาว่างก่อนหน้า → เลือกเป็นเวลาสิ้นสุดได้
          availableEndSlots.add(time);
        }
      }
    }
    return availableEndSlots;
  }
}


