class AustriaHolidays {
  static bool isPublicHoliday(DateTime date) {
    final month = date.month;
    final day = date.day;

    if (month == 1 && day == 1) return true;
    if (month == 1 && day == 6) return true;
    if (month == 5 && day == 1) return true;
    if (month == 8 && day == 15) return true;
    if (month == 10 && day == 26) return true;
    if (month == 11 && day == 1) return true;
    if (month == 12 && day == 25) return true;
    if (month == 12 && day == 26) return true;

    return false;
  }

  static bool isHalfDay(DateTime date) {
    if (date.month == 12 && date.day == 24) return true;
    if (date.month == 12 && date.day == 31) return true;
    return false;
  }

  static String? getHolidayName(DateTime date) {
    final month = date.month;
    final day = date.day;

    if (month == 1 && day == 1) return 'Neujahr';
    if (month == 1 && day == 6) return 'Heilige Drei Konige';
    if (month == 5 && day == 1) return 'Staatsfeiertag';
    if (month == 8 && day == 15) return 'Maria Himmelfahrt';
    if (month == 10 && day == 26) return 'Nationalfeiertag';
    if (month == 11 && day == 1) return 'Allerheiligen';
    if (month == 12 && day == 25) return 'Weihnachten';
    if (month == 12 && day == 26) return 'Stefanitag';

    return null;
  }

  static List<Map<String, dynamic>> getHolidaysForYear(int year) {
    return [
      {'date': DateTime(year, 1, 1), 'name': 'Neujahr'},
      {'date': DateTime(year, 1, 6), 'name': 'Heilige Drei Konige'},
      {'date': DateTime(year, 5, 1), 'name': 'Staatsfeiertag'},
      {'date': DateTime(year, 8, 15), 'name': 'Maria Himmelfahrt'},
      {'date': DateTime(year, 10, 26), 'name': 'Nationalfeiertag'},
      {'date': DateTime(year, 11, 1), 'name': 'Allerheiligen'},
      {'date': DateTime(year, 12, 25), 'name': 'Weihnachten'},
      {'date': DateTime(year, 12, 26), 'name': 'Stefanitag'},
    ];
  }
}
