import 'package:material_ui/material_ui.dart';

import '../models/game_settings.dart';
import '../models/seating.dart';
import '../theme/colors.dart';
import '../widgets/icons/seating_icon.dart';

/// What the settings dialog closed with. Cancelling gives null.
sealed class SettingsResult {}

class SettingsSaved extends SettingsResult {
  SettingsSaved(this.settings);

  final GameSettings settings;
}

class RestartRequested extends SettingsResult {}

class SettingsDialog extends StatefulWidget {
  const SettingsDialog({super.key, required this.current});

  final GameSettings current;

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  late GameSettings _settings = widget.current;
  int _colorPlayer = 1; // The player whose colour is being picked.

  void _update(GameSettings settings) => setState(() => _settings = settings);

  /// [_colorPlayer], kept in range if the number of players has dropped.
  int get _pickingFor => _colorPlayer.clamp(1, _settings.playerCount);

  Widget _section(String title, Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text(title), const SizedBox(height: 8), child],
    ),
  );

  Widget _chips(List<Widget> chips) =>
      Wrap(spacing: 8, runSpacing: 8, children: chips);

  Widget get _seatingPicker => SegmentedButton<Seating>(
    showSelectedIcon: false,
    style: SegmentedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
    ),
    segments: [
      for (final seating in Seating.values)
        ButtonSegment(
          value: seating,
          tooltip: seating.label,
          icon: SeatingIcon(seating, playerCount: _settings.playerCount),
        ),
    ],
    selected: {_settings.seating},
    onSelectionChanged: (choice) =>
        _update(_settings.copyWith(seating: choice.single)),
  );

  Widget get _playerCountPicker => _chips([
    for (var n = minPlayers; n <= maxPlayers; n++)
      ChoiceChip(
        label: Text('$n'),
        selected: _settings.playerCount == n,
        onSelected: (_) => _update(_settings.copyWith(playerCount: n)),
      ),
  ]);

  Widget get _startingLifePicker => _chips([
    for (final life in startingLifeChoices)
      ChoiceChip(
        label: Text('$life'),
        selected: _settings.startingLife == life,
        onSelected: (_) => _update(_settings.copyWith(startingLife: life)),
      ),
  ]);

  Widget get _partnerPicker => _chips([
    for (var n = 1; n <= _settings.playerCount; n++)
      FilterChip(
        label: Text('P$n'),
        tooltip: 'Player $n has partners',
        selected: _settings.partnerPlayers.contains(n),
        onSelected: (on) => _update(_settings.withPartner(n, on)),
      ),
  ]);

  // Pick a player, then a colour for them.
  Widget get _colorPicker {
    final current = _settings.colorIndexes[_pickingFor - 1];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _chips([
          for (var n = 1; n <= _settings.playerCount; n++)
            ChoiceChip(
              label: Text('P$n'),
              avatar: CircleAvatar(
                backgroundColor:
                    playerColors[_settings.colorIndexes[n - 1]].color,
              ),
              showCheckmark: false,
              selected: n == _pickingFor,
              onSelected: (_) => setState(() => _colorPlayer = n),
            ),
        ]),
        const SizedBox(height: 8),
        Wrap(
          children: [
            for (final (i, (:name, :color)) in playerColors.indexed)
              IconButton(
                tooltip: name,
                icon: Icon(
                  current == i ? Icons.check_circle : Icons.circle,
                  color: color,
                  size: 32,
                ),
                onPressed: () => _update(_settings.withColor(_pickingFor, i)),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Settings'),
      scrollable: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _section('Seating', _seatingPicker),
          _section('Players', _playerCountPicker),
          _section('Starting life', _startingLifePicker),
          _section('Has partner commanders', _partnerPicker),
          const Text('Colours'),
          const SizedBox(height: 8),
          _colorPicker,
        ],
      ),
      actions: [
        TextButton.icon(
          icon: const Icon(Icons.refresh),
          label: const Text('Restart game'),
          onPressed: () => Navigator.pop(context, RestartRequested()),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, SettingsSaved(_settings)),
          // Only the player count and starting life need a fresh game.
          child: Text(
            _settings.needsNewGame(widget.current) ? 'Start new game' : 'Save',
          ),
        ),
      ],
    );
  }
}
