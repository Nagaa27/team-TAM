import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// One id per inspection; reuse the same id when retrying that inspection.
String newRequestId() => _uuid.v4();
