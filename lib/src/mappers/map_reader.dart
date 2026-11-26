/// Typed reads from the untyped maps that the platform channel returns.
///
/// Every read checks the type and throws a [FormatException] that names the
/// key, instead of a [TypeError] from a cast.
extension MapReader on Map<Object?, Object?> {
  /// Returns the value of [key], which must be a non-null [T].
  T requireField<T extends Object>(String key) {
    final value = this[key];
    if (value is T) return value;
    throw FormatException(
        'Expected "$key" to be $T, got ${value?.runtimeType ?? 'null'}');
  }

  /// Returns the value of [key], which must be a [T] or null.
  T? optionalField<T extends Object>(String key) {
    final value = this[key];
    if (value == null || value is T) return value as T?;
    throw FormatException(
        'Expected "$key" to be $T or null, got ${value.runtimeType}');
  }
}

/// Casts a value from the platform channel to a map.
Map<Object?, Object?> asChannelMap(Object? value) {
  if (value is Map<Object?, Object?>) return value;
  throw FormatException('Expected a map, got ${value?.runtimeType ?? 'null'}');
}
