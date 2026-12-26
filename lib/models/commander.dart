const _partnerOffset = 10;

/// Identifies one opposing commander.
///
/// [key] is how it is saved: the owner's player number, plus 10 for the second
/// of two partner commanders.
extension type const CommanderId(int key) {
  CommanderId.first(int owner) : key = owner;
  CommanderId.partner(int owner) : key = owner + _partnerOffset;

  /// The number of the player whose commander this is.
  int get owner => key % _partnerOffset;

  bool get isPartner => key > _partnerOffset;
}

/// A commander that can damage a player, as listed on their panel.
/// [tag] is "A" or "B" to tell partners apart, and otherwise empty.
typedef OpposingCommander = ({CommanderId id, String tag});
