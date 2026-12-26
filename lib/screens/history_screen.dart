import 'package:material_ui/material_ui.dart';

import '../models/game.dart';
import '../models/history_rows.dart';
import '../models/life_event.dart';
import '../widgets/history/history_cells.dart';

/// Everyone's life over the game, as a table with the latest at the bottom.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.game});

  final Game game;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

/// One line of the table: the changes made at about the same time (none for the
/// start of the game) and everyone's life as it stood after them.
typedef _Row = ({List<LifeEvent> events, List<int> life});

class _HistoryScreenState extends State<HistoryScreen> {
  int? _player; // The player being shown. Null shows everyone.

  Game get _game => widget.game;

  /// Newest first, worked out backwards from the current totals.
  List<_Row> _buildRows() {
    final life = [for (final player in _game.players) player.life];
    final rows = <_Row>[];
    for (final events in groupIntoRows(_game.history).reversed) {
      rows.add((events: events, life: [...life]));
      for (final event in events) {
        if (event.kind != ChangeKind.poison) {
          life[event.player - 1] = event.before;
        }
      }
    }
    rows.add((events: const [], life: life));
    return rows;
  }

  String _describe(LifeEvent event) {
    switch (event.kind) {
      case ChangeKind.life:
        return 'Life';
      case ChangeKind.poison:
        return 'Poison counters';
      case ChangeKind.commander:
        final commander = event.commander!;
        final tag = commander.isPartner
            ? ' (partner B)'
            : _game.settings.partnerPlayers.contains(commander.owner)
            ? ' (partner A)'
            : '';
        return 'Commander damage from P${commander.owner}$tag';
    }
  }

  Widget get _filter => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: const Text('Everyone'),
          selected: _player == null,
          onSelected: (_) => setState(() => _player = null),
        ),
        for (var n = 1; n <= _game.players.length; n++)
          ChoiceChip(
            label: Text('P$n'),
            avatar: CircleAvatar(backgroundColor: _game.colorOf(n)),
            showCheckmark: false,
            selected: _player == n,
            onSelected: (_) => setState(() => _player = n),
          ),
      ],
    ),
  );

  Widget _headings(List<int> columns) => HistoryLine(
    time: const Text('Time'),
    cells: [
      for (final n in columns)
        HistoryCell(
          color: _game.colorOf(n),
          child: Text(
            'P$n',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      // A single player leaves room to say what caused each change.
      if (_player != null) const HistoryCell(child: Text('Cause')),
    ],
  );

  Widget _line(BuildContext context, _Row row, List<int> columns) {
    final (:events, :life) = row;
    LifeEvent? eventFor(int n) =>
        events.where((e) => e.player == n).firstOrNull;
    final selected = _player;
    final cause = selected == null ? null : eventFor(selected);
    return HistoryLine(
      time: Text(
        events.isEmpty
            ? 'Start'
            : TimeOfDay.fromDateTime(events.first.time).format(context),
      ),
      cells: [
        for (final n in columns)
          if (eventFor(n) case final event?)
            ChangedCell(
              key: ValueKey('changed-$n'),
              event: event,
              color: _game.colorOf(n),
            )
          else
            HistoryCell(
              child: Text(
                '${life[n - 1]}',
                style: const TextStyle(color: Colors.white54, fontSize: 18),
              ),
            ),
        if (selected != null)
          HistoryCell(
            shrink: false,
            child: Text(
              cause == null ? '' : _describe(cause),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  Widget _table() {
    final selected = _player;
    final columns = selected != null
        ? [selected]
        : [for (var n = 1; n <= _game.players.length; n++) n];
    final rows = [
      for (final row in _buildRows())
        if (selected == null ||
            row.events.isEmpty ||
            row.events.any((e) => e.player == selected))
          row,
    ];
    return Column(
      children: [
        // The headings stay put while the rows scroll.
        _headings(columns),
        Expanded(
          // Reversed, so a long game opens on the latest change at the bottom.
          // Shrink-wrapping keeps a short one under the headings.
          child: Align(
            alignment: Alignment.topCenter,
            child: ListView.builder(
              reverse: true,
              shrinkWrap: true,
              itemCount: rows.length,
              itemBuilder: (context, i) => _line(context, rows[i], columns),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _filter,
            if (_player case final n?)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Text(
                  'Started at ${_game.settings.startingLife}, '
                  'now ${_game.player(n).life}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            const SizedBox(height: 12),
            Expanded(
              child: _game.history.isEmpty
                  ? const Center(child: Text('No changes yet.'))
                  : _table(),
            ),
          ],
        ),
      ),
    );
  }
}
