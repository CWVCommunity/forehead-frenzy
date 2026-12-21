# Handoff

Written for the next person or session picking this up. Everything known about the project is in this file and this repository.

## What this is

Forehead Frenzy is a pass-the-phone party guessing game. One player holds the phone to their forehead with the screen facing out. Teammates give clues. The player tilts the phone down for a correct guess or up to pass, and scores as many cards as possible before the clock runs out.

It is an original game in the forehead-guessing genre. It does not use the name, artwork, sounds or card lists of any existing app, and anything published should keep it that way.

## Stack and how to run it

A static web app. No framework, no build step, no server code, no accounts, and no network calls once it has loaded.

| File | What it does |
| --- | --- |
| `index.html` | The whole game: styles, decks and logic in one file. |
| `sw.js` | Service worker. Saves every file on the phone so the game plays offline. Serves the saved copy first and refreshes it in the background. |
| `manifest.webmanifest`, `icons/` | Make it installable to a home screen. |
| `fonts/` | Barlow Condensed (700, 800) and Figtree (variable). Both SIL Open Font License, self-hosted so nothing loads from outside. |
| `decks.json` | The decks as data, exported from `index.html` by `tools/export-decks.mjs`. The web app does not read it. It is there for a native build. |

Run it locally from the repository root:

    python3 -m http.server 8000

Then open `http://localhost:8000`.

Motion sensors and the service worker need a secure context, which means `https://` or `localhost`. Opening `index.html` as a file gives neither tilt nor offline play.

## What is built

- Six decks, 428 cards: Christmas (96), Bible Stories (65), Act It Out (65), Animals (70), Movie Night (70), Arizona (62).
- Rounds of 60, 90 or 120 seconds.
- Solo play, or 2 to 4 teams taking turns with a running scoreboard.
- A 3-2-1 countdown, then a results list after every round showing each card as got it, passed or out of time.
- Three ways to answer:
  - Tilt, the default: down for got it, up for pass.
  - Swipe: down for got it, up for pass. Swipes also work in tilt mode as a backup.
  - Tap: a quick tap on the left half for got it, the right half for pass. The two ends of the screen ignore touches so a grip does not count.
- Sounds for got it, pass, the countdown, the last five seconds and time up. Vibration on Android.
- The play screen always reads in landscape. If the screen stays portrait because of rotation lock, the stage is turned a quarter turn in CSS.
- The screen stays awake during a round. On Android the round also goes full screen and locks to landscape where the browser allows it.
- Settings, scores and seen cards are kept in `localStorage`. Cards do not repeat until a deck runs out.
- Installable, and playable offline after the first load.

## How it was tested, and what was not

Tested in headless Chromium at a phone-sized viewport:

- Every screen renders, a full round plays, and the scores add up.
- Tilt, with simulated orientation events:
  - A full tilt down scores and a full tilt up passes.
  - A half tilt does nothing.
  - A phone lying flat when the round starts does nothing.
  - Holding the tilt scores once, not repeatedly.
- Swipe and tap, with simulated pointer input. A plain tap does nothing in swipe mode, and a tap on the grip ends does nothing in tap mode.
- Offline: the page, fonts, icons and manifest all load with the network switched off.

Not tested:

- **No real phone has run the tilt code.** The thresholds are a first guess.
- Sound on a real iPhone, including the silent-switch workaround described below.
- The iPhone motion permission prompt.
- Installing to a home screen on either platform.

## Decisions

From the owner, during the first build session:

- He wanted a forehead-guessing game playable on his iPhone or Android phone by the quickest path.
- He asked for a Christmas pack plus a few others of the builder's choosing.
- Speed mattered more than cost for this build.
- After playing the first version he reported three problems: tap answers misfired too often, a bar at the top of the viewer got in the way of one side, and there was no clear sound for right and wrong. He asked for gestures and for sound effects.
- He then asked for a real app on his phone, built the way the organization's other mobile apps are built, with motion, sounds, every pack, and no internet needed.
- He created this repository as public.

Not discussed: pricing, a store release, accounts, more packs, the name.

Chosen by the builder and not ruled on by the owner, so all of it is open to change:

- The name Forehead Frenzy.
- The six decks and every card in them. Everything is family-friendly.
- Round lengths, team count and turn order.
- Scoring: one point per correct card. A pass costs nothing. The card on screen when time runs out is not scored.
- Tilt as the default answer, and the tilt thresholds.
- The look: a deep spruce green home screen with cream, gold and a candy-stripe rule. Each deck plays on its own full-bleed color. Barlow Condensed for display type, Figtree for text.
- `noindex` on the page, so search engines leave it alone until the owner decides otherwise.
- No analytics, no accounts, no network calls.

## How tilt works

The game needs one number, `z`: how far the screen faces the sky (+1), the horizon (0) or the floor (-1). In the browser it comes from the `deviceorientation` event:

    z = cos(beta) * cos(gamma)

That is the vertical part of the screen's normal, so it does not depend on which way the phone is turned sideways.

`feedTilt(z)` in `index.html` takes that number and does the rest:

- It smooths the value, half old and half new.
- It arms only after `z` has stayed between -0.4 and 0.6 for 180 ms. That is a phone held upright on a forehead.
- Once armed, `z <= -0.68` is got it and `z >= 0.84` is pass. It then disarms until the phone is upright again.
- The up threshold is the higher one because a forehead leans the phone back a little at rest.
- Arming resets when a round starts, so a phone still being lifted does not score.

The four numbers live in `TILT`, at the top of the tilt section of the script.

On an iPhone the browser asks for motion permission. The page requests it from the tap on the Start button. If no motion arrives within 1.5 seconds, the game says so on the ready screen and uses swipes.

## Sound

Every sound is synthesized with Web Audio, so there are no audio files. They are pitched high and use bright waveforms because phone speakers lose low tones.

An iPhone mutes Web Audio when its silent switch is on. The page works around that in two ways: it sets `navigator.audioSession.type = "playback"` where that exists, and it loops a silent `<audio>` clip during a round. Neither has been checked on a real iPhone. One side effect to expect is that music playing from another app on the same phone may pause.

## Notes for getting it onto an iPhone

Two routes, fastest first.

**1. Home screen web app.** Serve this folder over HTTPS, open it in Safari, tap Share, then Add to Home Screen. That gives an icon, full screen, tilt, sound and offline play with no build. GitHub Pages from `main` at the root would put it at `https://cwvcommunity.github.io/forehead-frenzy/`. Check Settings, then Pages, to see whether it is switched on.

**2. A native shell around this folder.** Load `index.html` in a web view and keep everything else. None of the following has been verified:

- `deviceorientation` events may not reach a web view that loads local files. If they do not, read the phone's motion natively and call `feedTilt(z)` in the page a few dozen times a second. With Core Motion, `z = -gravity.z`, because gravity reads (0, 0, -1) when the phone lies face up. Whatever the source, check the sign on a real phone: face up on a table must read +1.
- The web view must allow inline media playback without a user gesture, or the sounds will not play.
- The service worker is not needed in a native shell. The page copes without it.
- Locking the app to landscape is fine. The stage handles either orientation.

A full native rewrite would take its cards from `decks.json` and its rules from this file.

An earlier copy of the game also exists as a private page in the owner's Claude account. It has swipe and tap only, because that viewer blocks motion sensors.

## Next steps that were planned

1. Turn on hosting and open the game on the owner's phone.
2. Play a real round and tune `TILT` from what happens. The two trigger thresholds are the likeliest to need it.
3. Confirm the sounds play with the silent switch on.
4. Then decide whether a store app is wanted. If so, settle the name and check it for conflicts, and decide pricing.
