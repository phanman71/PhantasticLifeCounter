import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/commander.dart';
import '../models/player.dart';
import '../theme/colors.dart';
import 'counter_badge.dart';
import 'counters_overlay.dart';
import 'life_button.dart';
import 'life_total.dart';

/// One player's area of the screen.
class PlayerPanel extends StatefulWidget {
  const PlayerPanel({
    super.key,
    required this.number,
    required this.player,
    required this.color,
    required this.opponents,
    required this.colorOf,
    required this.onLifeChange,
    required this.onPoisonChange,
    required this.onCommanderDamage,
  });

  final int number;
  final Player player;
  final Color color;
  final List<OpposingCommander> opponents;
  final Color Function(int number) colorOf;
  final void Function(int by) onLifeChange;
  final void Function(int by) onPoisonChange;
  final void Function(CommanderId commander, int by) onCommanderDamage;

  @override
  State<PlayerPanel> createState() => _PlayerPanelState();
}

class _PlayerPanelState extends State<PlayerPanel> {
  static const _narrowWidth = 180.0;

  // Too narrow for the number to sit between the + and - signs.
  static const _veryNarrowWidth = 100.0;

  int _recentChange = 0; // Net change in life since the last pause.
  Timer? _recentTimer;
  bool _showCounters = false;

  @override
  void dispose() {
    _recentTimer?.cancel();
    super.dispose();
  }

  void _showRecent(int by) {
    setState(() => _recentChange += by);
    _recentTimer?.cancel();
    _recentTimer = Timer(const Duration(seconds: 2), () {
      setState(() => _recentChange = 0);
    });
  }

  void _changeLife(int by) {
    _showRecent(by);
    widget.onLifeChange(by);
  }

  void _changeCommanderDamage(CommanderId commander, int by) {
    _showRecent(-by);
    widget.onCommanderDamage(commander, by);
  }

  void _openCounters() => setState(() => _showCounters = true);

  List<Widget> get _badges => [
    if (widget.player.poison > 0)
      CounterBadge.poison(
        key: const ValueKey('badge-poison'),
        value: widget.player.poison,
      ),
    for (final (:id, :tag) in widget.opponents)
      if (widget.player.damageFrom(id) > 0)
        CounterBadge.commander(
          key: ValueKey('badge-commander-${id.key}'),
          owner: id.owner,
          tag: tag,
          color: widget.colorOf(id.owner),
          damage: widget.player.damageFrom(id),
        ),
  ];

  // The bottom strip. It sits outside the life buttons, so that tapping a badge
  // can't change life, and shrinks rather than crowding out the total.
  Widget _counterStrip(BoxConstraints panel) => ConstrainedBox(
    constraints: BoxConstraints(maxHeight: panel.maxHeight * 0.4),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: panel.maxWidth,
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 4,
          children: [
            for (final badge in _badges)
              GestureDetector(
                onTap: _openCounters,
                // Shrinks a badge that is wider than a very narrow panel.
                child: FittedBox(fit: BoxFit.scaleDown, child: badge),
              ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.black26,
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              onPressed: _openCounters,
              // Shrinks, so the word never breaks on a very narrow panel.
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('Counters'),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  // The life total, over a button on each half.
  Widget _lifeArea(BoxConstraints panel) {
    final narrow = panel.maxWidth < _narrowWidth;
    // The signs move to the bottom corners, leaving the number the full width.
    final veryNarrow = panel.maxWidth < _veryNarrowWidth;
    return Stack(
      fit: StackFit.expand,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LifeButton(
              label: 'Player ${widget.number} lose life',
              icon: Icons.remove,
              alignment: veryNarrow
                  ? Alignment.bottomLeft
                  : Alignment.centerLeft,
              compact: narrow,
              step: -1,
              onChange: _changeLife,
            ),
            LifeButton(
              label: 'Player ${widget.number} gain life',
              icon: Icons.add,
              alignment: veryNarrow
                  ? Alignment.bottomRight
                  : Alignment.centerRight,
              compact: narrow,
              step: 1,
              onChange: _changeLife,
            ),
          ],
        ),
        // Lets taps on the number fall through to the buttons.
        IgnorePointer(
          child: Padding(
            padding: veryNarrow
                // Stays clear of the signs underneath.
                ? const EdgeInsets.fromLTRB(4, 4, 4, 32)
                : EdgeInsets.symmetric(
                    // Narrow panels give the number more room.
                    horizontal: narrow ? 34 : 48,
                    vertical: 4,
                  ),
            child: LifeTotal(
              playerNumber: widget.number,
              life: widget.player.life,
              recentChange: _recentChange,
              isOut: widget.player.isOut,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: widget.player.isOut ? outColor : widget.color,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          LayoutBuilder(
            builder: (context, panel) => Column(
              children: [
                Expanded(child: _lifeArea(panel)),
                _counterStrip(panel),
                const SizedBox(height: 4),
              ],
            ),
          ),
          if (_showCounters)
            CountersOverlay(
              playerNumber: widget.number,
              player: widget.player,
              opponents: widget.opponents,
              colorOf: widget.colorOf,
              onPoisonChange: widget.onPoisonChange,
              onCommanderDamage: _changeCommanderDamage,
              onDone: () => setState(() => _showCounters = false),
            ),
        ],
      ),
    );
  }
}
