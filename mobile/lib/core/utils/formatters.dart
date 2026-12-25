import 'package:flutter/widgets.dart';

import '../config/app_config.dart';

class AppFormatters {
  const AppFormatters._();

  static const List<String> _weekdaysAr = <String>[
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> _monthsAr = <String>[
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static String price(num amount) {
    final int rounded = amount.round();
    final String str = rounded.toString();
    final StringBuffer buf = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final int posFromEnd = str.length - i;
      buf.write(str[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1 && str[i] != '-') {
        buf.write(',');
      }
    }
    return '$buf ${AppConfig.currency}';
  }

  static String duration(int minutes) {
    if (minutes < 60) return '$minutes د';
    final int hours = minutes ~/ 60;
    final int rem = minutes % 60;
    if (rem == 0) return '$hours س';
    return '$hours س $rem د';
  }

  static String distance(double km) {
    return '${km.toStringAsFixed(1)} كم';
  }

  static String rating(double value) {
    return value.toStringAsFixed(1);
  }

  static String countdown(int totalSeconds) {
    final int safe = totalSeconds < 0 ? 0 : totalSeconds;
    final String m = (safe ~/ 60).toString().padLeft(2, '0');
    final String s = (safe % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  static String weekdayShort(DateTime date) {
    return _weekdaysAr[date.weekday - 1];
  }

  static String shortDate(DateTime date) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime target = DateTime(date.year, date.month, date.day);
    final int diff = target.difference(today).inDays;
    if (diff == 0) return 'اليوم';
    if (diff == 1) return 'غداً';
    if (diff == -1) return 'أمس';
    return '${date.day} ${_monthsAr[date.month - 1]}';
  }

  static String fullDate(DateTime date) {
    return '${_weekdaysAr[date.weekday - 1]}، ${date.day} ${_monthsAr[date.month - 1]} ${date.year}';
  }

  static String time12(DateTime dt) {
    final int hour24 = dt.hour;
    final String period = hour24 >= 12 ? 'م' : 'ص';
    final int hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final String min = dt.minute.toString().padLeft(2, '0');
    return '$hour12:$min $period';
  }

  static String timeRange(DateTime start, DateTime end) {
    return '${time12(start)} - ${time12(end)}';
  }

  static String relativeTime(DateTime dt) {
    final Duration diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} د';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} س';
    if (diff.inDays == 1) return 'أمس';
    return 'منذ ${diff.inDays} أيام';
  }

  static String initials(String name) {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'ب';
    if (parts.length == 1) return parts.first.characters.take(2).toString();
    return '${parts.first.characters.first}${parts[1].characters.first}';
  }
}
