enum IssueSeverity { error, warning }

/// A single problem found while reading a content file.
class ValidationIssue {
  const ValidationIssue(this.severity, this.path, this.message);

  const ValidationIssue.error(this.path, this.message)
    : severity = IssueSeverity.error;
  const ValidationIssue.warning(this.path, this.message)
    : severity = IssueSeverity.warning;

  final IssueSeverity severity;

  /// JSON location, e.g. `steps[2].strokes[0].points[5]`. Empty for the root.
  final String path;
  final String message;

  bool get isError => severity == IssueSeverity.error;

  @override
  String toString() =>
      '${severity.name}: ${path.isEmpty ? '<root>' : path}: $message';
}

/// Outcome of parsing a content file.
///
/// [value] is non-null only when there are no errors. Warnings (e.g. missing
/// translations) never block loading.
class ParseResult<T> {
  const ParseResult({
    this.value,
    this.issues = const [],
    this.unsupportedSchema = false,
  });

  final T? value;
  final List<ValidationIssue> issues;

  /// The file declares a schema version this build does not understand. The
  /// app must hide such content silently instead of failing.
  final bool unsupportedSchema;

  bool get isOk => value != null;
  Iterable<ValidationIssue> get errors => issues.where((i) => i.isError);
  Iterable<ValidationIssue> get warnings => issues.where((i) => !i.isError);

  @override
  String toString() => isOk
      ? 'ParseResult.ok(${issues.length} warnings)'
      : 'ParseResult.failed(${unsupportedSchema ? 'unsupported schema' : issues.join('; ')})';
}
