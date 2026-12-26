import 'dart:async';

import 'commander.dart';
import 'life_event.dart';

typedef _EntryId = ({int player, ChangeKind kind, CommanderId? commander});

/// Adds changes to a history, folding quick taps in a row into one entry.
class HistoryRecorder {
  static const mergeWindow = Duration(seconds: 2);

  /// Long games stay quick to save.
  static const maxEvents = 1000;

  // Entries still being added to, each with the timer that closes it.
  final Map<_EntryId, (LifeEvent, Timer)> _open = {};

  void record(
    List<LifeEvent> history, {
    required int player,
    required ChangeKind kind,
    required int before,
    required int after,
    CommanderId? commander,
  }) {
    final id = (player: player, kind: kind, commander: commander);

    // A different kind of change to this player ends their other entries.
    for (final other in _open.keys.toList()) {
      if (other != id && other.player == player) {
        _open.remove(other)?.$2.cancel();
      }
    }

    var event = _open[id]?.$1;
    _open.remove(id)?.$2.cancel();
    if (event == null) {
      event = LifeEvent(
        player: player,
        kind: kind,
        commander: commander,
        before: before,
        after: after,
        time: DateTime.now(),
      );
      history.add(event);
      if (history.length > maxEvents) history.removeAt(0);
    } else {
      event.after = after;
    }

    // A mistake that was tapped straight back leaves no entry.
    if (event.change == 0) {
      history.remove(event);
    } else {
      _open[id] = (event, Timer(mergeWindow, () => _open.remove(id)));
    }
  }

  /// Stops adding to any entry.
  void closeAll() {
    for (final (_, timer) in _open.values) {
      timer.cancel();
    }
    _open.clear();
  }
}
