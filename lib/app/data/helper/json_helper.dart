String jsonString(dynamic value, [String defaultValue = '']) {
  return value?.toString() ?? defaultValue;
}

String? jsonNullableString(dynamic value) {
  return value?.toString();
}

bool jsonBool(dynamic value) {
  if (value == null) return false;

  if (value is bool) return value;

  return value.toString() == '1' || value.toString().toLowerCase() == 'true';
}

int jsonInt(dynamic value, [int defaultValue = 0]) {
  if (value == null) return defaultValue;

  if (value is int) return value;

  if (value is num) return value.toInt();

  return int.tryParse(value.toString()) ?? defaultValue;
}

double jsonDouble(dynamic value, [double defaultValue = 0]) {
  if (value == null) return defaultValue;

  if (value is double) return value;

  if (value is num) return value.toDouble();

  return double.tryParse(value.toString()) ?? defaultValue;
}