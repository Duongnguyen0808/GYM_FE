class WeekdayTranslator {
  static const Map<String, String> _weekdayMap = {
    'MON': 'Thứ 2',
    'TUE': 'Thứ 3',
    'WED': 'Thứ 4',
    'THU': 'Thứ 5',
    'FRI': 'Thứ 6',
    'SAT': 'Thứ 7',
    'SUN': 'Chủ nhật',
  };

  /// Chuyển đổi chuỗi allowedWeekdays (ví dụ: "MON,WED,FRI") thành danh sách tên tiếng Việt
  static List<String> translateWeekdays(String? allowedWeekdays) {
    if (allowedWeekdays == null || allowedWeekdays.trim().isEmpty) {
      return [];
    }
    
    return allowedWeekdays
        .split(',')
        .map((day) => day.trim().toUpperCase())
        .where((day) => _weekdayMap.containsKey(day))
        .map((day) => _weekdayMap[day]!)
        .toList();
  }

  /// Chuyển đổi chuỗi allowedWeekdays thành chuỗi hiển thị (ví dụ: "Thứ 2, Thứ 4, Thứ 6")
  static String translateWeekdaysToString(String? allowedWeekdays) {
    final days = translateWeekdays(allowedWeekdays);
    if (days.isEmpty) return '';
    return days.join(', ');
  }
}


