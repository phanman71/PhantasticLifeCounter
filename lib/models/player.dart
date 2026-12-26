import 'commander.dart';

const poisonToLose = 10;
const commanderDamageToLose = 21;

/// One player's numbers.
class Player {
  Player({required this.life});

  Player.fromJson(Map<String, dynamic> json)
    : life = json['life'] as int,
      poison = json['poison'] as int {
    (json['commander'] as Map<String, dynamic>).forEach((key, damage) {
      commanderDamage[CommanderId(int.parse(key))] = damage as int;
    });
  }

  int life;
  int poison = 0;

  /// Damage taken from each opposing commander.
  final Map<CommanderId, int> commanderDamage = {};

  int damageFrom(CommanderId commander) => commanderDamage[commander] ?? 0;

  bool get isOut =>
      life <= 0 ||
      poison >= poisonToLose ||
      commanderDamage.values.any((d) => d >= commanderDamageToLose);

  Map<String, dynamic> toJson() => {
    'life': life,
    'poison': poison,
    'commander': {
      for (final MapEntry(:key, :value) in commanderDamage.entries)
        '${key.key}': value,
    },
  };
}
