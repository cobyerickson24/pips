# Game Center setup

The app already has the code (`ios/App/App/GameCenterPlugin.swift`, the Game Center entitlement, and the calls in
`index.html`). Game Center only works once the leaderboards and achievements below exist in App Store Connect with
exactly these IDs. Until then, sign-in works and score submissions are ignored.

## 1. Xcode (once)

Open `ios/App/App.xcodeproj` > target **App** > **Signing & Capabilities**. **Game Center** should already be listed,
because the entitlement is in `App.entitlements`. If Xcode shows a warning there, click **+ Capability** > **Game Center**.

## 2. App Store Connect > your app > Features > Game Center

Turn Game Center on for the app version, then add:

### Leaderboards

| Leaderboard ID | Name | Type | Score format | Sort |
|---|---|---|---|---|
| `quint.best` | High Score | Classic (or Recurring: weekly) | Integer | High to low |
| `quints.quints` | Most Quints | Classic | Integer | High to low |
| `quint.streak` | Best Win Streak vs CPU | Classic | Integer | High to low |

`quint.best` as a **Recurring weekly** leaderboard gives everyone a fresh race each week, so lots of people with the
same all-time score matters less. The ID stays the same either way.

### Achievements (max 100 points each, 1000 total)

| Achievement ID | Title | Description (earned) | Points |
|---|---|---|---|
| `quint.ach.first_game` | First Game | Finish your first game. | 10 |
| `quint.ach.first_quint` | Quint! | Roll five of a kind. | 25 |
| `quint.ach.joker` | Joker | Score a bonus Quint. | 50 |
| `quint.ach.upper_bonus` | Upper Hand | Earn the +35 upper bonus. | 25 |
| `quint.ach.score_250` | 250 Club | Score 250 in a game. | 50 |
| `quint.ach.score_300` | 300 Club | Score 300 in a game. | 75 |
| `quint.ach.score_350` | Legendary | Score 350 in a game. | 100 |
| `quint.ach.beat_cpu` | Beat the CPU | Win a game against the CPU. | 25 |
| `quint.ach.streak_5` | On a Roll | Win 5 games in a row against the CPU. | 75 |
| `quint.ach.online_win` | Friendly Rivalry | Win an online game. | 50 |
| `quint.ach.clean_card` | Clean Card | Finish a game with no zeros on your card. | 100 |
| `quint.ach.games_50` | Regular | Finish 50 games. | 50 |
| `quint.ach.days_7` | Daily Roller | Finish a game 7 days in a row. | 50 |

Each achievement also needs an image (512x512 or 1024x1024 PNG) and a "pre-earned" description, which can say the
same thing. Mark none of them hidden.

## 3. Testing

Game Center works in TestFlight builds with your normal Apple Account (sandbox is automatic). Finish a game, then
open Stats > **Game Center** to see your scores and achievements.
