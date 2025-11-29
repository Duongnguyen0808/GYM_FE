class AvailableTimeSlot {
  final String timeSlot;
  final String displayName;
  final String startTime;
  final String endTime;
  final bool available;

  AvailableTimeSlot({
    required this.timeSlot,
    required this.displayName,
    required this.startTime,
    required this.endTime,
    required this.available,
  });

  factory AvailableTimeSlot.fromJson(Map<String, dynamic> json) {
    return AvailableTimeSlot(
      timeSlot: json['timeSlot']?.toString() ?? '',
      displayName: json['displayName']?.toString() ?? '',
      startTime: json['startTime']?.toString() ?? '',
      endTime: json['endTime']?.toString() ?? '',
      available: json['available'] as bool? ?? false,
    );
  }
}


