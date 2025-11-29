class TimeSlotTranslator {
  /// Translate TimeSlot enum value to Vietnamese display text
  static String translateTimeSlot(String? timeSlot) {
    if (timeSlot == null || timeSlot.isEmpty) return '';
    
    switch (timeSlot.toUpperCase()) {
      case 'MORNING':
        return 'Sáng (9h - 11h)';
      case 'AFTERNOON_1':
        return 'Chiều 1 (13h - 15h)';
      case 'AFTERNOON_2':
        return 'Chiều 2 (16h - 18h)';
      case 'EVENING':
        return 'Tối (19h - 21h)';
      default:
        return timeSlot; // Return original if unknown
    }
  }
  
  /// Get short display name (without time range)
  static String getShortName(String? timeSlot) {
    if (timeSlot == null || timeSlot.isEmpty) return '';
    
    switch (timeSlot.toUpperCase()) {
      case 'MORNING':
        return 'Sáng';
      case 'AFTERNOON_1':
        return 'Chiều 1';
      case 'AFTERNOON_2':
        return 'Chiều 2';
      case 'EVENING':
        return 'Tối';
      default:
        return timeSlot;
    }
  }
}

