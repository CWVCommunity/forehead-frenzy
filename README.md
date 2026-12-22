# Forehead Frenzy

A pass-the-phone party guessing game. One player holds the phone to their forehead, the team shouts clues, and the player tilts the phone down for a correct guess or up to pass before the clock runs out.

The home screen also has a second game, Odd One Out, for 3 to 10 players. Everyone secretly sees the same word except one player. Each player gives a one-word clue, then the group votes on who is bluffing.

It is a plain web app with no build step and no server. Once opened, it is saved on the phone and plays without internet.

## Files

- `index.html` holds both games: styles, decks and logic.
- `sw.js` saves the game on the phone for offline play.
- `manifest.webmanifest` and `icons/` make it installable to the home screen.
- `fonts/` holds the two typefaces (Barlow Condensed and Figtree, both under the SIL Open Font License).
- `decks.json` is the decks as data, for a native build. The web app does not read it.
- `HANDOFF.md` records the state of the work: what is tested, what is not, and what was decided.
- `ios/` is the iPhone app: a small native shell that shows this same page. It copies `index.html`, `fonts/` and `icons/` from this folder when it is built, so there is one copy of the game.

## Run it

    python3 -m http.server 8000

Then open `http://localhost:8000`. Tilt and offline play need `https://` or `localhost`. Opening `index.html` as a file gives neither.

## Install on a phone

- iPhone: open the site in Safari, tap Share, then Add to Home Screen.
- Android: open the site in Chrome, open the menu, then tap Install app.

## Change the decks

The decks are the `DECKS` list near the top of the script in `index.html`. Each deck is one line of cards separated by `|`. After editing, run `node tools/export-decks.mjs` to refresh `decks.json`. Both games use the same decks. Odd One Out leaves out the ones listed in `ODD.skip`.

A phone picks up a published change on its second open: the first open refreshes the saved copy in the background. Raise the version in `CACHE` at the top of `sw.js` when files are added or removed.

## Answering in Forehead Frenzy

Tilt is the default. Swipe and tap are options on the home screen, and swiping always works as a backup. If a phone does not share its motion sensor, the game says so and uses swipes.

## The iPhone app

Open `ios/ForeheadFrenzy.xcodeproj` in Xcode, pick your team under Signing, and run it on a phone. To keep a team id out of the project file, put it in `ios/Config/Local.xcconfig`, which is not tracked:

    DEVELOPMENT_TEAM = YOURTEAMID

The page knows it is inside the app because the app sets `window.FF_NATIVE` before the page runs. The app then:

- reads the motion sensor itself and passes the tilt to the page through `window.ffTilt(z)`, where `z` is +1 when the screen faces the sky and -1 when it faces the floor;
- gives haptic taps for got it, pass and time up, and when a card shows in Odd One Out;
- keeps the screen awake during a round of either game;
- colors the strips beside the notch to match the screen.

The app picks up a change to the game the next time it is built.
