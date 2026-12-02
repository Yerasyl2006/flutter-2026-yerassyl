abstract final class JsonFields {
  static T read<T>(Map<String, dynamic> json, String field, String resource) {
    try {
      return json[field] as T;
    } on TypeError {
      throw FormatException('$resource.$field: неверный тип JSON');
    }
  }

  static Map<String, dynamic> object(Object? value, String path) {
    if (value is Map<String, dynamic>) return value;
    throw FormatException('$path: ожидается объект JSON');
  }

  static DateTime date(
    Map<String, dynamic> json,
    String field,
    String resource,
  ) {
    final raw = read<String>(json, field, resource);
    try {
      return DateTime.parse(raw);
    } on FormatException {
      throw FormatException('$resource.$field: неверная дата ISO 8601');
    }
  }
}
