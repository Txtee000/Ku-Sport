import 'package:flutter/material.dart';
import 'package:ku_sport/models/booking.dart';

  ({String text, Color textColor, Color bgColor}) statusFilterView(int statusFilterIndex) {
    if (statusFilterIndex == 1) {
      return (
        text: 'Pending Payment',
        textColor: Colors.orange[900]!,
        bgColor: const Color.fromARGB(255, 255, 206, 131),
      );
    }
    if (statusFilterIndex == 2) {
      return (
        text: 'Inactive',
        textColor: Colors.grey[800]!,
        bgColor: Colors.grey[400]!,
      );      
    }
    if (statusFilterIndex == 3) {
      return (
        text: 'Confirmed',
        textColor: Colors.green[800]!,
        bgColor: Colors.green[300]!,
      );
    }
    if (statusFilterIndex == 4) {
      return (
        text: 'Checked in',
        textColor: Colors.blue[900]!,
        bgColor: Colors.blue[300]!,
      );
    }
    return (
      text: 'All',
      textColor: const Color.fromRGBO(70, 70, 70, 1),
      bgColor: const Color.fromRGBO(220, 220, 220, 1),
    );
  }





  // show status
  ({String text, Color textColor, Color bgColor}) bookingStatusView(
    Booking booking,
  ) {
    final now = DateTime.now();
    final d = booking.date!;
    final status = booking.status;
    final start = DateTime(d.year, d.month, d.day, booking.startTime!);
    final end = DateTime(d.year, d.month, d.day, booking.endTime!);

    if (status == "pending_payment") {
      return (
        text: 'Pending Payment',
        textColor: Colors.orange[900]!,
        bgColor: const Color.fromARGB(255, 255, 206, 131),
      );
    }
    if (status == "expired") {
      return (
        text: 'Expired',
        textColor: Colors.grey[800]!,
        bgColor: Colors.grey[400]!,
      );
    }
    if (status == "confirmed") {
      return (
        text: 'Confirmed',
        textColor: Colors.green[800]!,
        bgColor: Colors.green[300]!,
      );
    }
    if (status == "cancelled") {
      return (
        text: 'Cancelled',
        textColor: Colors.grey[800]!,
        bgColor: Colors.grey[400]!,
      );
    }
    if (status == "checked_in") {
      return (
        text: 'Checked in',
        textColor: Colors.blue[900]!,
        bgColor: Colors.blue[300]!,
      );
    }
    if (status == "complete") {
      return (
        text: 'Complete',
        textColor: Colors.grey[800]!,
        bgColor: Colors.grey[400]!,
      );
    }
    return (
      text: 'All',
      textColor: const Color.fromRGBO(70, 70, 70, 1),
      bgColor: const Color.fromRGBO(220, 220, 220, 1),
    );
  }
