# Phantastic Life Counter

A Magic: The Gathering life counter for web, iPhone and Android, built with
Flutter. It handles 2 to 6 players, commander and partner damage, poison, a
history table and a d20 for each player.

## Run it

```bash
flutter run -d chrome --web-port=5050
```

Keep the same port each time: a browser stores the saved game per address.

## Check a change

```bash
flutter analyze
flutter test
```

## Where things are

| Folder | What is in it |
| --- | --- |
| `lib/models` | The game and its rules. No widgets. |
| `lib/controllers` | `GameController`, the only place a game is changed. |
| `lib/data` | Saving and loading. |
| `lib/screens` | The main screen, settings, history and dice. |
| `lib/widgets` | The pieces the screens are made of, including the icons. |
| `lib/dice` | Die shapes, drawing and the path of a throw. |
| `lib/theme` | Colours. |
| `tool` | Draws the app icon: `flutter test tool/make_icons.dart`. |

## Common changes

| To change | Edit |
| --- | --- |
| Player colours | `lib/theme/colors.dart` (add new ones at the end) |
| Starting life choices or player limits | `lib/models/game_settings.dart` (more than 6 players also needs more default colours and a layout check) |
| Poison or commander damage limits | `lib/models/player.dart` |
| Where players sit | `lib/widgets/table_layout.dart`, and its picture in `lib/widgets/icons/seating_icon.dart` |

Saved games must keep loading: `test/saved_game_test.dart` holds the format.
