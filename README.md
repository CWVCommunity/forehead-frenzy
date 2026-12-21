# Forehead Frenzy

A pass-the-phone party guessing game. One player holds the phone to their forehead, the team shouts clues, and the player tilts the phone down for a correct guess or up to pass before the clock runs out.

It is a plain web app with no build step and no server. Once opened, it is saved on the phone and plays without internet.

## Files

- `index.html` holds the whole game: styles, decks and logic.
- `sw.js` saves the game on the phone for offline play.
- `manifest.webmanifest` and `icons/` make it installable to the home screen.
- `fonts/` holds the two typefaces (Barlow Condensed and Figtree, both under the SIL Open Font License).
- `decks.json` is the decks as data, for a native build. The web app does not read it.
- `HANDOFF.md` records the state of the work: what is tested, what is not, and what was decided.

## Run it

    python3 -m http.server 8000

Then open `http://localhost:8000`. Tilt and offline play need `https://` or `localhost`. Opening `index.html` as a file gives neither.

## Install on a phone

- iPhone: open the site in Safari, tap Share, then Add to Home Screen.
- Android: open the site in Chrome, open the menu, then tap Install app.

## Change the decks

The decks are the `DECKS` list near the top of the script in `index.html`. Each deck is one line of cards separated by `|`. After editing, run `node tools/export-decks.mjs` to refresh `decks.json`.

A phone picks up a published change on its second open: the first open refreshes the saved copy in the background. Raise the version in `CACHE` at the top of `sw.js` when files are added or removed.

## Answering

Tilt is the default. Swipe and tap are options on the home screen, and swiping always works as a backup. If a phone does not share its motion sensor, the game says so and uses swipes.
