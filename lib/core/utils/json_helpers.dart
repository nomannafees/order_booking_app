double jsonDouble(dynamic value) => double.tryParse('$value') ?? 0;

String jsonText(dynamic value) => value?.toString() ?? '';

// The first value found under any of these keys (null if none)
dynamic firstValue(Map json, List<String> keys) {
  for (final key in keys) {
    if (json[key] != null) return json[key];
  }
  return null;
}