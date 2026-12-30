# How Celio is built

One green card and one plate move between every screen. Whatever is on the card is what the other person reads or hears. The ivory side is yours.

| Screen | On the card | Around it |
| --- | --- | --- |
| Opening | The plate alone. Its rings are laid one by one. | |
| Welcome | What Celio does, and Get started | |
| Home | What the card says, in English | Present card, card language, share a note |
| Card | The full message for staff, read out loud | Language, Brighten, Questions |
| Questions | One question at a time, read out loud | Three answers to tap |
| What they told you | The title | Their answers as plain statements |
| Note | The note, in their language or in English | Who it's for, your name, Share, Copy |

## Where things are
- `Content/` holds what Celio says. `Phrases.json` has the words in five languages and when each recorded word starts. `Questions.swift` has the three questions and what each answer means.
- `Exchange/` runs the conversation. `Exchange` knows which screen is open and what staff said. `StageLayout` works out where the card and plate go. `StageView` moves them. `Voice` plays the recordings, and `Wheel` turns the rings.
- `Features/` has one file per screen. Each screen leaves a `CardGap` where the card should land.
- `Design/` has the colors, type, buttons, motion, and the plate.
- `Resources/` has the 20 recordings, the display fonts with their licenses, and the page in iPhone's Settings.

## Why it's like this
- **One card.** Each screen used to draw its own. Now a single card changes size and place, so nothing jumps and a tap halfway through a move bends it to the new spot.
- **The plate is drawn once.** The ring lettering is a picture that gets turned and scaled, which keeps movement smooth.
- **A small UIKit shell.** The clock and battery turn white on the green card. SwiftUI has no setting for that.
- **Haptics are in iPhone's Settings app**, under Celio.
- **Upright only.** The card is made to be held up to someone.

## What's saved
Welcome completed, card language, and the haptics setting. Answers are forgotten when you tap Done, and your name when the app closes.

## Taking pictures
In a Debug build, add launch arguments such as `-startAt answers -exchangeLanguage fr`. The names are in `Rehearsal.swift`. On `claude/` branches, GitHub builds the app and saves a picture of every screen, plus a film of the whole flow (Actions, then the newest run, then Artifacts). `-startAt tour` walks through every screen by itself.

