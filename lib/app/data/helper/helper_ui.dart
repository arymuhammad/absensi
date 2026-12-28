import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

List<String> parseLampiran(String? value) {
  if (value == null || value.trim().isEmpty) {
    return [];
  }

  final text = value.trim();

  try {
    final decoded = jsonDecode(text);

    if (decoded is List) {
      return decoded.map((e) => e.toString()).toList();
    }

    if (decoded is String) {
      return [decoded];
    }
  } catch (_) {
    // bukan JSON
  }

  return [text];
}

Color getStatusColor(String status) {
  switch (status) {
    case 'approved':
      return Colors.green;
    case 'pending':
      return Colors.orange;
    case 'rejected':
      return Colors.red;
    case 'expired':
      return Colors.grey;
    default:
      return Colors.grey;
  }
}

IconData getIcon(String name) {
  switch (name) {
    case 'folder_shared':
      return Icons.folder_shared;

    case 'health_and_safety_rounded':
      return Icons.health_and_safety_rounded;

    case 'notifications':
      return Icons.notifications;

    case 'bug_report':
      return Icons.bug_report;

    case 'sync':
      return Icons.sync;

    case 'map':
      return Icons.map;

    case 'access_time_sharp':
      return Icons.access_time_sharp;

    case 'groups_sharp':
      return Icons.groups_sharp;

    case 'leave_bags_at_home_sharp':
      return Icons.leave_bags_at_home_sharp;

    case 'assignment_ind_outlined':
      return Icons.assignment_ind_outlined;

    case 'brightness_6':
      return Icons.brightness_6;

    case 'wifi_off_outlined':
      return Icons.wifi_off_outlined;

    case 'info_outlined':
      return Icons.info_outlined;

    case 'content_paste':
      return Icons.content_paste;

    case 'data_saver_off_sharp':
      return Icons.data_saver_off_sharp;

    case 'receipt_long':
      return Icons.receipt_long;

    case 'timer_sharp':
      return Icons.timer_sharp;

    case 'assignment_ind_rounded':
      return Icons.assignment_ind_rounded;

    case 'refresh_rounded':
      return Icons.refresh_rounded;

    case 'draw_rounded':
      return Icons.draw_rounded;

    case 'history':
      return Icons.history;

    case 'upload_file':
      return Icons.upload_file;

    case 'warning_rounded':
      return Icons.warning_rounded;

    default:
      return Icons.info;
  }
}

IconData getStatusIcon(String status) {
  switch (status) {
    case 'approved':
      return Icons.check_circle;
    case 'pending':
      return Icons.access_time;
    case 'rejected':
      return Icons.cancel;
    default:
      return Icons.help;
  }
}

String getDuration(String startDate, String start, String endDate, String end) {
  try {
    DateTime parseDateTime(String date, String time) {
      final parsedDate = DateTime.parse(date);
      final normalizedTime = time.trim().toUpperCase();

      int hour;
      int minute;

      if (normalizedTime.contains('AM') || normalizedTime.contains('PM')) {
        // Format 12 jam: 05:00 PM atau 05:30:00 PM
        final parts = normalizedTime.split(RegExp(r'\s+'));
        final timeParts = parts[0].split(':');

        hour = int.parse(timeParts[0]);
        minute = int.parse(timeParts[1]);

        final period = parts[1];

        if (period == 'PM' && hour != 12) {
          hour += 12;
        } else if (period == 'AM' && hour == 12) {
          hour = 0;
        }
      } else {
        // Format 24 jam: 17:00 atau 17:00:00
        final timeParts = normalizedTime.split(':');

        hour = int.parse(timeParts[0]);
        minute = int.parse(timeParts[1]);
      }

      return DateTime(
        parsedDate.year,
        parsedDate.month,
        parsedDate.day,
        hour,
        minute,
      );
    }

    final startTime = parseDateTime(startDate, start);
    final endTime = parseDateTime(endDate, end);

    final diff = endTime.difference(startTime);

    if (diff.isNegative) return '-';

    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;

    return '${hours}j ${minutes}m';
  } catch (e) {
    // print('ERROR GET DURATION: $e');
    return '-';
  }
}

String dayName(DateTime date) {
  const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  return days[date.weekday % 7];
}

String monthName(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  if (date.month < 1 || date.month > 12) return '';
  return months[date.month - 1];
}

String timeStamp(String date) {
  final parsedDate = DateTime.parse(date);
  return DateFormat('yyyy-MM-dd HH:mm:ss').format(parsedDate);
}
