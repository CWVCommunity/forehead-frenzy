# Forehead Frenzy

Two pass-the-phone party games, Forehead Frenzy (the default) and Odd One Out, in one web page (`index.html`) served by GitHub Pages, plus an iPhone app in `ios/` that shows the same page. Read `HANDOFF.md` first. It holds what is built, what is tested, what is not, and which choices the owner has not ruled on yet.

Both are original games. Never add the name, art, sounds or card lists of an existing app or board game.

## Commands

Run from the repository root.

    # Play it locally (tilt and offline need localhost or https, not a file)
    python3 -m http.server 8000

    # After changing the decks in index.html
    node tools/export-decks.mjs

    # iPhone app, simulator build
    xcodebuild -project ios/ForeheadFrenzy.xcodeproj -scheme ForeheadFrenzy -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath ios/build CODE_SIGNING_ALLOWED=NO build

    # iPhone app, signed build and install (the phone must be unlocked)
    xcodebuild -project ios/ForeheadFrenzy.xcodeproj -scheme ForeheadFrenzy -configuration Release -destination 'generic/platform=iOS' -derivedDataPath ios/build -allowProvisioningUpdates build
    xcrun devicectl device install app --device <device id> ios/build/Build/Products/Release-iphoneos/ForeheadFrenzy.app

In a debug build, launching with `-ffTiltDemo` feeds a scripted tilt (calm, down, calm, up) so scoring can be checked in the simulator.

## Rules of the code

- One copy of the game. The app bundles `index.html`, `fonts/` and `icons/` from the root. Do not copy them into `ios/`.
- The page and the app talk through a small contract, described in `README.md` and `HANDOFF.md`: `window.FF_NATIVE`, `window.ffTilt(z)`, and the `ff` message handler (`bg`, `buzz`, `awake`). Change both sides together.
- In Odd One Out nothing may differ by role: not the card's color, layout, type size, timing, haptic or sound, and nothing sent to the app. Keep the round out of `localStorage`, so a reload never shows the secret.
- No network calls, no analytics, no accounts. Fonts are self-hosted.
- The repository is public. No team id, name, email or home path in tracked files. The team id lives in `ios/Config/Local.xcconfig`, which is ignored.
- A pre-commit secret scanner on the owner's machines flags a constant named like `KEY`, `TOKEN` or `SECRET` that is given a string. Name such constants for what they hold instead (`SAVE_NAME`).

## Definition of done

- The page's script passes a syntax check and a round plays through in a browser with no console errors.
- If the decks changed, `decks.json` is refreshed.
- If a file was added to or removed from the site, `SHELL` in `sw.js` matches and `CACHE` is raised.
- If `index.html` changed, the iPhone app is rebuilt, because it carries its own copy.
- QA has given a readiness verdict, with what was run.
- `HANDOFF.md` still tells the truth about what is tested and what is not.
- Committed on `main` and pushed. A push to `main` publishes the website.
