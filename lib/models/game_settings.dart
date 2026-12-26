import '../theme/colors.dart';
import 'seating.dart';

const minPlayers = 2;
const maxPlayers = 6;
const startingLifeChoices = [20, 25, 30, 40];

/// Everything chosen in the settings dialog. Players are numbered from 1.
class GameSettings {
  const GameSettings({
    this.playerCount = 4,
    this.startingLife = 40,
    this.seating = Seating.sideBySide,
    this.colorIndexes = const [0, 1, 2, 3, 4, 5],
    this.partnerPlayers = const {},
  });

  final int playerCount;
  final int startingLife;
  final Seating seating;

  /// Each player's place in [playerColors], for all [maxPlayers] seats. No two
  /// share one.
  final List<int> colorIndexes;

  /// The players who have two partner commanders.
  final Set<int> partnerPlayers;

  /// Whether changing from [other] to these settings needs a fresh game.
  bool needsNewGame(GameSettings other) =>
      playerCount != other.playerCount || startingLife != other.startingLife;

  GameSettings copyWith({
    int? playerCount,
    int? startingLife,
    Seating? seating,
    List<int>? colorIndexes,
    Set<int>? partnerPlayers,
  }) => GameSettings(
    playerCount: playerCount ?? this.playerCount,
    startingLife: startingLife ?? this.startingLife,
    seating: seating ?? this.seating,
    colorIndexes: colorIndexes ?? this.colorIndexes,
    partnerPlayers: partnerPlayers ?? this.partnerPlayers,
  );

  /// Gives [player] a colour. Taking someone else's colour gives them yours, so
  /// that commander badges stay tellable apart.
  GameSettings withColor(int player, int colorIndex) {
    final colors = [...colorIndexes];
    final owner = colors.indexOf(colorIndex);
    if (owner >= 0) colors[owner] = colors[player - 1];
    colors[player - 1] = colorIndex;
    return copyWith(colorIndexes: colors);
  }

  GameSettings withPartner(int player, bool hasPartner) => copyWith(
    partnerPlayers: hasPartner
        ? {...partnerPlayers, player}
        : partnerPlayers.difference({player}),
  );
}
