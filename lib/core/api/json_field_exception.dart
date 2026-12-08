class JsonFieldException implements Exception {
  const JsonFieldException(this.field, this.expected, this.actual);

  final String field;
  final String expected;
  final Object? actual;

  @override
  String toString() =>
      '$field: expected $expected, got ${actual.runtimeType} ($actual)';
}
