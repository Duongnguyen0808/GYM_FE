class PackageTypeTranslator {
  static String translate(String packageType) {
    switch (packageType.toUpperCase()) {
      case 'GYM_ACCESS':
        return 'Truy cập phòng gym';
      case 'PT_SESSION':
        return 'Buổi tập PT';
      case 'PER_VISIT':
        return 'Theo lượt';
      default:
        return packageType;
    }
  }
}

