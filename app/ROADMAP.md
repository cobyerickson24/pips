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
- With hints off, empty boxes stay blank and you work out the score yourself. Tapping a box still scores it, so show the points it will give before it's locked in (for example in the confirm step), so nobody scores a box by mistake.
- Applies to your own scorecard only; the CPU and online play are unaffected.

### Version
- Set Version to 1.1 in Xcode before uploading the first 1.1 build (the build number can start over).
