import 'life_event.dart';

/// Changes starting this soon after a row's first one can share the row.
const sameRowWindow = Duration(seconds: 10);

/// Splits a history, oldest first, into the rows of the history table. Players
/// who changed at about the same time share a row. A player has at most one
/// change in each row, so none is hidden.
List<List<LifeEvent>> groupIntoRows(List<LifeEvent> history) {
  final rows = <List<LifeEvent>>[];
  for (final event in history) {
    final row = rows.lastOrNull;
    if (row != null &&
        event.time.difference(row.first.time) <= sameRowWindow &&
        row.every((other) => other.player != event.player)) {
      row.add(event);
    } else {
      rows.add([event]);
    }
  }
  return rows;
}
