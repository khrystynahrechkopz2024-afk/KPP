import 'package:cloud_firestore/cloud_firestore.dart';

/// Перетворює значення дати з Firestore (Timestamp) або з коду (DateTime).
DateTime readDate(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.parse(value);
  return DateTime.fromMillisecondsSinceEpoch(0);
}
