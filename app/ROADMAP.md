# Quint roadmap

## 1.1

### iPad layout
- Let the app run on iPad (today it's iPhone only: `TARGETED_DEVICE_FAMILY = 1`).
- Use a fixed-size board centered on the plain background, instead of stretching the tray to fill the screen.
  (Tried on phones in Dec 2026 and kept the stretched tray there; a fixed board fits iPad better.)
- Support both orientations on iPad, and check the home screen, scorecard and dialogs at iPad sizes.

### Optional player names for online games
- A small optional "Your name" field in the online dialog, up to 12 characters.
- Remembered after the first time, and editable in Settings.
- Both phones swap names when they connect, so your friend sees your name instead of "Opponent".
- Blank name: shows "Opponent" like today.
- Your own screen still says "You".
- Not Game Center names: most are taken handles and too long for the player card.

### Option to hide scoring hints
- A Settings switch to turn off the faded numbers that fill the empty scorecard boxes after each throw.
- On by default, so nothing changes for new players.
- With hints off, empty boxes stay blank after a throw. The app still does all the math; it just doesn't show every option up front.
- First tap on a box fills in what it would score (highlighted). Tap the same box again to lock it in, or tap another box to check that one instead. (Today one tap scores right away, which is fine when every number is visible.)
- Maybe later: a middle setting that lights up the boxes worth points without showing the numbers.
- Applies to your own scorecard only; the CPU and online play are unaffected.

### Version
- Set Version to 1.1 in Xcode before uploading the first 1.1 build (the build number can start over).
