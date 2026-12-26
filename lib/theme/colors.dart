import 'dart:ui' show Color;

/// The colours a player can pick. All are dark enough for white text, and the
/// first six are the defaults. Saved games refer to them by position, so add
/// new ones at the end.
const playerColors = [
  (name: 'Red', color: Color(0xFFB3261E)),
  (name: 'Blue', color: Color(0xFF1565C0)),
  (name: 'Green', color: Color(0xFF2E7D32)),
  (name: 'Purple', color: Color(0xFF6A1B9A)),
  (name: 'Amber', color: Color(0xFFB45309)),
  (name: 'Teal', color: Color(0xFF00695C)),
  (name: 'Pink', color: Color(0xFFAD1457)),
  (name: 'Indigo', color: Color(0xFF283593)),
  (name: 'Brown', color: Color(0xFF5D4037)),
  (name: 'Slate', color: Color(0xFF455A64)),
];

const poisonColor = Color(0xFF33691E);

/// A player who is out of the game.
const outColor = Color(0xFF333333);
