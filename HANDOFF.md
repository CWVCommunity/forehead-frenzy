# Handoff

Written for the next person or session picking this up. Everything known about the project is in this file and this repository.

## What this is

Forehead Frenzy is a pass-the-phone party guessing game. One player holds the phone to their forehead with the screen facing out. Teammates give clues. The player tilts the phone down for a correct guess or up to pass, and scores as many cards as possible before the clock runs out.

The same page holds a second game, Odd One Out, a bluffing game for 3 to 10 players with the phone held upright. A "Pick a game" row on the home screen switches between them. Forehead Frenzy is the one that shows first. See "Odd One Out" below.

Both are original games in familiar genres. They do not use the name, artwork, sounds or card lists of any existing app or board game, and anything published should keep it that way.

## Stack and how to run it

A static web app. No framework, no build step, no server code, no accounts, and no network calls once it has loaded.

| File | What it does |
| --- | --- |
| `index.html` | Both games: styles, decks and logic in one file. |
| `sw.js` | Service worker. Saves every file on the phone so the game plays offline. Serves the saved copy first and refreshes it in the background. |
| `manifest.webmanifest`, `icons/` | Make it installable to a home screen. |
| `fonts/` | Barlow Condensed (700, 800) and Figtree (variable). Both SIL Open Font License, self-hosted so nothing loads from outside. |
| `decks.json` | The decks as data, exported from `index.html` by `tools/export-decks.mjs`. The web app does not read it. It is there for a native build. |
| `ios/` | The iPhone app: a small native shell that shows the same `index.html`. See "On an iPhone" below. |

Run it locally from the repository root:

    python3 -m http.server 8000

Then open `http://localhost:8000`.

Motion sensors and the service worker need a secure context, which means `https://` or `localhost`. Opening `index.html` as a file gives neither tilt nor offline play.

## What is built

This list is Forehead Frenzy and what the two games share. Odd One Out has its own section next.

- Eighteen decks, 1,334 cards. The first six: Christmas (96), Bible Stories (65), Act It Out (65), Animals (70), Movie Night (70), Arizona (62). Twelve were added on 2026-12-21: Famous Faces (80), Good Eats (75), Game Day (75), On the Job (75), Around the House (75), Around the World (75), Storybook (75), Hum That Tune (70), Throwback (75), Great Outdoors (75), Science & Space (76), Little Ones (80).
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

## Odd One Out

Added on 2026-12-21. The phone stays upright and the stage is never turned.

How a round goes:

1. Pick 3 to 10 players, names if wanted, a deck, and a talk timer (off, 1 or 2 minutes).
2. The phone goes around. Each player presses and holds to see their card and lets go to hide it. Everyone gets the same word except one player, whose card says Odd One Out.
3. Each player gives a one-word clue: twice around with 3 or 4 players, once with more.
4. Talk it over. A player who forgot their card can peek again.
5. On three, everyone points. Someone taps whoever got the most fingers and locks it in.
6. The answer shows. A caught odd one out gets one chance to name the word out loud. Then the scores, and "Play again" deals a new word and a new odd one out.

Rules, and why:

- Scoring is in `ODD.pts`. Caught: 1 point to everyone else. Caught but names the word: 1 to the odd one out instead. Not caught: 2 to the odd one out.
- There is one vote, out loud, instead of passing the phone around again, which would double the slowest part. The player who started decides a tie, even when that player is the odd one out.
- The group rules on the spoken guess. There is no list of choices, because a list would give the word away.
- The first starter is random, then the start moves one seat each round.
- Act It Out and Hum That Tune are left out (`ODD.skip`): acting prompts and tunes make poor secret words. The other sixteen decks are offered.
- Three players works but is thin, since each player has only two suspects. The setup screen says so. It plays best with 4 to 8.
- Used words are tracked for this game separately, and do not repeat until a deck runs out.
- Two players with the same name become "Mia" and "Mia 2".

How the secret is kept:

- The odd one out is drawn with `crypto.getRandomValues`, evenly across every seat.
- Both cards are built the same way: same color, same plate, same line of small print, and one type size for the whole round. Striped bars fill the plate on both sides of the word. An early version set the card in large type, and the shape of "Odd One Out" could be told from a word at a distance. Do not go back to large type.
- Every player gets the same hold time, haptic and app messages.
- The word is written to the page only while the card is held. It is removed on release, on a cancelled touch, and when the page loses focus or is hidden.
- The round lives in memory only. A reload drops it and returns to the home screen, and its word still counts as used.

For the next change:

- `GAMES` lists the games on the picker. A home section marked `data-game` shows for that game only.
- The save gained two fields, `game` and `odd`. Older saves still load.
- A tap within 450 ms of an Odd One Out screen change is ignored (`SETTLE`), so a double tap cannot skip a screen.
- In the app the page does not zoom, on any screen. A double tap used to zoom it and push Quit out of reach. The website still allows pinch zoom.
- Arizona uses a slightly darker shade in this game (`ODD.bg`) so the small print is readable.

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

Added on 2026-12-20, from the owner's Mac:

- The same checks were repeated on the current files in headless Chrome, through both tilt paths (browser orientation events and the app's `ffTilt`), plus a full 60 second round that ended on its own, team turns, an offline reload and the fonts. No errors.
- The messages the page sends the app were checked one by one: screen color, haptic and screen-awake, for a round start, got it, pass, time up and the results screen.
- The app was built for the simulator and, signed, for a real iPhone. In the simulator, with the scripted tilt (`-ffTiltDemo`, debug builds only), a full round scored 17 with got it and pass alternating, the results list matched, and the strips beside the notch followed the screen color in portrait and landscape.
- The app's Swift was read against the contract above and built in Debug and Release with no warnings. Three findings were fixed: the screen-awake flag is reset when the app leaves the foreground or the page restarts, the audio session is switched back on after an interruption, and the haptics are warmed up at the start of a round. After the fixes a round was sent to the background and brought back in the simulator, and it carried on.
- Every file the service worker saves is served by the live site.
- The signed app was installed on the owner's iPhone. He tried it and reported that the tilt works. The `TILT` numbers are unchanged from the first guess.

Added on 2026-12-21, with the twelve new decks:

- Each new deck was checked for repeated cards, stray spaces and characters outside plain ASCII, so the two bundled fonts cover every card.
- Text against background is at least 5.9 to 1 on every new deck.
- In headless Chrome at 390 by 844 the picker shows all 18 decks in two columns with nothing clipped, no sideways scroll, and the start button still pinned to the bottom. At 844 by 390 and 667 by 375 every one of the 1,334 cards was fitted on the round screen; the smallest came out at 72 pixels tall (Rumpelstiltskin, on the smaller screen).
- A round on a new deck (Hum That Tune, tap mode) was started, scored one got it and one pass, ended, and the results list matched. The picked deck and its seen cards survived a reload. No console errors.
- QA reviewed the new decks and gave ready with notes, with no blockers. On its advice 34 cards were swapped before release: two pairs of songs that share one tune, cards that repeated another card's words, and a few that were obscure or a poor fit for a family party. The Famous Faces color was changed to a light one so the dark pass flash stands out on it. Deck names on the picker now shrink with their tile, and fit at 320, 375, 390 and 430 wide. The cache name in `sw.js` was raised to v2.
- In the simulator the rebuilt app showed all 18 decks, and a round on Science & Space opened in the deck's color with the strips beside the notch matching.
- Not checked for the new decks: play with a real group, and the time-up flash on each new color (the colors were compared, the flash was not watched).

Added on 2026-12-21, with Odd One Out:

- 1,046 scripted checks passed in headless Chrome on the released page. They cover full rounds with 3, 5 and 10 players and every outcome, play again, a reload at four stages, every way the card hides, double taps, damaged and older saves, layout at eight screen sizes, and a Forehead Frenzy round in tap mode and through `ffTilt`. No console errors.
- The draw was run 300,000 times, and 900 full deals were made at each of 3, 5 and 10 players. Every seat came up evenly, first and last included.
- The two cards were compared as seen from across a room, by shrinking screenshots, on all sixteen decks. QA compared their layout for 1,199 words at 13 sizes and found no difference.
- QA first said not ready: a double tap could skip the results. That and four smaller findings were fixed, and QA checked again and gave ready with notes. The notes left as they are: on very small screens (320 by 454, 480 by 320) a few names sit behind "Lock it in" until scrolled, a long name can break mid-word in landscape on the smallest phones, and typing "Mia 2", "Mia", "Mia" gives two players called "Mia 2".
- In the simulator, a full three-player round was played in the app before the QA fixes. On the released page, dealing, a double tap and Quit were checked in the app, a Forehead Frenzy round scored by the scripted tilt, and another was ended with its End button. Dealing, a double tap and a four second hold were checked in the simulator's Safari.
- In the simulator, on a very busy computer, a tap about three seconds after opening the app was ignored. The version before this one did the same.
- The signed app was installed on the owner's iPhone.

Not tested:

- Odd One Out on a real phone, or with a real group: haptics, sound by ear, vibration on Android, and screen readers.
- The tilt on the website in a phone's browser. Only the app has been tried on a real phone.
- Sound on a real iPhone, in Safari or in the app, including the silent-switch workaround described below.
- The iPhone motion permission prompt in Safari.
- Installing to a home screen on either platform.
- In the app on a real phone: haptics, the screen staying awake, and where swipes land around the notch.

## Decisions

From the owner, during the first build session:

- He wanted a forehead-guessing game playable on his iPhone or Android phone by the quickest path.
- He asked for a Christmas pack plus a few others of the builder's choosing.
- Speed mattered more than cost for this build.
- After playing the first version he reported three problems: tap answers misfired too often, a bar at the top of the viewer got in the way of one side, and there was no clear sound for right and wrong. He asked for gestures and for sound effects.
- He then asked for a real app on his phone, built the way the organization's other mobile apps are built, with motion, sounds, every pack, and no internet needed.
- He created this repository as public.
- On 2026-12-21 the owner picked Odd One Out as a second game, in the same app behind a game picker. Don't Wake the Bear and Hot Potato are ideas for later and have not been started.

Not discussed: pricing, a store release, accounts, more packs, the name.

Chosen by the builder and not ruled on by the owner, so all of it is open to change:

- The name Forehead Frenzy.
- The eighteen decks, their colors and every card in them. Everything is family-friendly. The owner asked for more decks on a variety of topics and left the topics to the builder.
- Round lengths, team count and turn order.
- Scoring: one point per correct card. A pass costs nothing. The card on screen when time runs out is not scored.
- Tilt as the default answer, and the tilt thresholds.
- The Odd One Out rules listed above: scoring, the single vote, who breaks a tie, the timers and the two decks left out.
- The look: a deep spruce green home screen with cream, gold and a candy-stripe rule. Each deck plays on its own full-bleed color. Barlow Condensed for display type, Figtree for text.
- `noindex` on the page, so search engines leave it alone until the owner decides otherwise.
- The app's home screen name (Frenzy) and its bundle id.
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

## On an iPhone

There are two ways to play, and both are in place.

**1. The website.** GitHub Pages serves `main` from the root at `https://cwvcommunity.github.io/forehead-frenzy/`. Open it in Safari, tap Share, then Add to Home Screen. That gives an icon, full screen, tilt, sound and offline play. A push to `main` republishes it in about a minute.

**2. The app, in `ios/`.** A SwiftUI app with one web view that shows the same `index.html`. The Xcode project copies `index.html`, `fonts/` and `icons/` from the repository root when it builds, so there is one copy of the game. The app:

- sets `window.FF_NATIVE = true` before the page runs, which is how the page knows it is inside the app;
- reads the motion sensor with Core Motion and calls `window.ffTilt(z)` 30 times a second, with `z = -gravity.z`;
- takes messages from the page on `window.webkit.messageHandlers.ff`: `{bg:"#rrggbb"}` colors the strips beside the notch, `{buzz:"got"|"pass"|"time"}` plays a haptic, and `{awake:true|false}` keeps the screen on during a round;
- sets its audio session to playback. Whether that alone gives sound with the silent switch on has not been checked on a real phone. The page's own workaround still runs.

Odd One Out uses the same three messages and ignores the tilt.

Inside the app the page hides its "Keep it on this phone" section and registers no service worker.

The app is named Frenzy on the home screen. Bundle id `com.sedonatechsolutions.foreheadfrenzy`, iPhone only, iOS 16 or later, portrait and both landscapes, version 0.1.0.

Build and install from the repository root. The team id is read from `ios/Config/Local.xcconfig`, which is not tracked (`README.md` shows its one line).

    xcodebuild -project ios/ForeheadFrenzy.xcodeproj -scheme ForeheadFrenzy -configuration Release -destination 'generic/platform=iOS' -derivedDataPath ios/build -allowProvisioningUpdates build
    xcrun devicectl list devices
    xcrun devicectl device install app --device <device id> ios/build/Build/Products/Release-iphoneos/ForeheadFrenzy.app
    xcrun devicectl device process launch --device <device id> com.sedonatechsolutions.foreheadfrenzy

The phone must be unlocked for the install and the launch. The app carries its own copy of the game, so rebuild and reinstall it after `index.html` changes.

An earlier copy of the game also exists as a private page in the owner's Claude account. It has swipe and tap only, because that viewer blocks motion sensors.

## Next steps

1. Play full rounds with a group and tune `TILT` if tilts misfire or get missed. The two trigger thresholds are the likeliest to need it. Try the website on a phone too.
2. Confirm the sounds play with the silent switch on, in both.
3. In the app, confirm the haptics and that the screen stays awake through a round.
4. Play Odd One Out with a real group and see whether the scoring and the single vote feel right.
5. Then decide whether a store release is wanted. If so, settle the name and check it for conflicts, and decide pricing.
