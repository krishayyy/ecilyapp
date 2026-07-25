# Ecily

An iOS app that teaches personal finance to teenagers through decisions they can actually lose.

Most financial literacy apps explain concepts and then quiz you on the explanation. Ecily instead puts you in situations with real stakes — you commit to a choice, the math runs against you, and you feel the cost. The lesson is the consequence, not the paragraph before it.

## What's in it

- **Worlds and lessons** — a structured curriculum with prerequisites, spaced review (Leitner), and mastery tracking, rather than a flat list of articles.
- **Decision beats** — each lesson turns on a commitment you can get wrong, with the arithmetic computed from your own inputs.
- **Life simulator** — a longitudinal sim where money decisions compound against energy and wellbeing, and burnout is a real end state.
- **Paper trading** — a portfolio you manage against real market data, with a generated daily briefing that attributes moves to actual headlines rather than inventing causes.
- **Cily** — a conversational coach, with an on-device private mode on supported hardware.

## Stack

| Layer | Tech |
|---|---|
| App | Swift 5, SwiftUI, iOS 17+ (206 source files) |
| Tests | Swift Testing — 152 cases across 10 suites |
| Backend | Firebase (Auth, Firestore) with hardened security rules |
| Services | Cloudflare Worker for state data; Firebase Functions for trading |

## Building

Requires Xcode 15 or newer.

```bash
open ecily.xcodeproj
```

API keys live in `ecily/Secrets.swift`, which is gitignored. Create it from your own credentials before running — see `.gitignore` for the expected path.

`GoogleService-Info.plist` is committed intentionally: it contains only public client identifiers, and the API key it holds is restricted per bundle ID in Google Cloud.

## Repository layout

```
ecily/              App source
ecilyTests/         Test suites
functions/          Firebase Functions (trading)
cloudflare-worker/  State data service
docs/               Design and content reports
.campaign/          Lesson content specs and world definitions
DESIGN.md           Design system and visual register
PRODUCT.md          Product direction
```
