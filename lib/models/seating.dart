/// How the players sit around the screen.
enum Seating {
  sideBySide('Side by side, facing top and bottom'),
  sideBySideTurned('Side by side, facing left and right'),
  endsTopBottom('Table ends at top and bottom', hasTableEnds: true),
  endsLeftRight('Table ends at left and right', hasTableEnds: true);

  const Seating(this.label, {this.hasTableEnds = false});

  final String label;

  /// Whether someone sits at the end of the table.
  final bool hasTableEnds;

  /// Whether the layout is given a quarter turn on the screen.
  bool get isTurned => this == sideBySideTurned || this == endsLeftRight;
}
