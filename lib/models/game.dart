import 'dart:ui' show Color;

import '../theme/colors.dart';
import 'commander.dart';
import 'game_settings.dart';
import 'life_event.dart';
import 'player.dart';
import 'seating.dart';

/// A game in progress: the settings, each player's numbers and the history.
/// Players are numbered from 1.
class Game {
  Game({required this.settings, required this.players, required this.history});

  Game.fresh(this.settings)
    : players = List.generate(
        settings.playerCount,
        (_) => Player(life: settings.startingLife),
      ),
      history = [];

  /// Reads a saved game. Throws if it can't be understood.
  factory Game.fromJson(Map<String, dynamic> json) {
    final players = [
      for (final player in json['totals'] as List)
        Player.fromJson(player as Map<String, dynamic>),
    ];
    if (players.length < minPlayers || players.length > maxPlayers) {
      throw const FormatException('Wrong number of players');
    }

    // Settings added after the first version may be missing.
    const defaults = GameSettings();
    final partners = json['partners'];
    final colors = json['colors'];
    final validColors =
        colors is List &&
        colors.length == maxPlayers &&
        colors.toSet().length == maxPlayers &&
        colors.every((c) => c is int && c >= 0 && c < playerColors.length);

    return Game(
      settings: GameSettings(
        playerCount: players.length,
        startingLife: json['startingLife'] as int,
        seating: json['endSeats'] != true
            ? json['sideways'] == true
                  ? Seating.sideBySideTurned
                  : Seating.sideBySide
            : json['endsLeftRight'] == true
            ? Seating.endsLeftRight
            : Seating.endsTopBottom,
        colorIndexes: validColors ? colors.cast<int>() : defaults.colorIndexes,
        partnerPlayers: partners is List
            ? partners.whereType<int>().toSet()
            : defaults.partnerPlayers,
      ),
      players: players,
      history: [
        for (final event in (json['history'] as List?) ?? const [])
          LifeEvent.fromJson(event as Map<String, dynamic>),
      ],
    );
  }

  GameSettings settings;
  final List<Player> players;
  final List<LifeEvent> history; // Oldest first.

  Player player(int number) => players[number - 1];

  Color colorOf(int number) =>
      playerColors[settings.colorIndexes[number - 1]].color;

  /// The commanders that can damage [number]. A partner stays listed while it
  /// has done damage, even if the setting is turned off.
  List<OpposingCommander> opponentsOf(int number) => [
    for (var owner = 1; owner <= players.length; owner++)
      if (owner != number)
        if (settings.partnerPlayers.contains(owner) ||
            player(number).damageFrom(CommanderId.partner(owner)) > 0) ...[
          (id: CommanderId.first(owner), tag: 'A'),
          (id: CommanderId.partner(owner), tag: 'B'),
        ] else
          (id: CommanderId.first(owner), tag: ''),
  ];

  Map<String, dynamic> toJson() => {
    'startingLife': settings.startingLife,
    'endSeats': settings.seating.hasTableEnds,
    'endsLeftRight': settings.seating == Seating.endsLeftRight,
    // Only written when used, so that other saves keep their format.
    if (settings.seating == Seating.sideBySideTurned) 'sideways': true,
    'colors': settings.colorIndexes,
    'partners': settings.partnerPlayers.toList(),
    'totals': players,
    'history': history,
  };
}
