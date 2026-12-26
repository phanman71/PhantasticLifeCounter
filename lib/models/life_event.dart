import 'commander.dart';

enum ChangeKind { life, poison, commander }

/// One entry in the history. Quick taps in a row are folded into one.
class LifeEvent {
  LifeEvent({
    required this.player,
    required this.kind,
    required this.commander,
    required this.before,
    required this.after,
    required this.time,
  });

  LifeEvent.fromJson(Map<String, dynamic> json)
    : player = json['player'] as int,
      kind = ChangeKind.values.byName(json['kind'] as String),
      commander = json['source'] == 0
          ? null
          : CommanderId(json['source'] as int),
      before = json['before'] as int,
      after = json['after'] as int,
      time = DateTime.fromMillisecondsSinceEpoch(json['time'] as int);

  final int player;
  final ChangeKind kind;
  final CommanderId? commander; // Only for commander damage.
  final int before; // A life total, or for poison the number of counters.
  int after;
  final DateTime time;

  int get change => after - before;

  Map<String, dynamic> toJson() => {
    'player': player,
    'kind': kind.name,
    'source': commander?.key ?? 0,
    'before': before,
    'after': after,
    'time': time.millisecondsSinceEpoch,
  };
}
