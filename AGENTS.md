# Celio development guidance

Build cleanly and modularly, with clear separation of concerns. Do not bolt features onto unsuitable code. If a substantial refactor is needed, explain the reason and affected components before proceeding. Prefer small working slices over speculative architecture.

## Product boundaries
- Native iPhone app, iOS 26+, SwiftUI. Exchange is the central communication experience.
- Celio is a portfolio piece and will never be released (decided December 30, 2026). The voice and translations are made with AI for that reason.
- V1 focuses on celiac disease. Initial languages: English, Spanish, Portuguese, French, German.
- Core communication is offline and local. No accounts, analytics, or backend.
- No native speaker or clinician has reviewed the wording or the recordings. Every build must say the translations are AI-made: on the card for staff, in the language sheet, and in Settings. If Celio is ever released, professional review comes first. Never silently substitute another language.
- Staff answers are statements, never safety guarantees. Responses remain reversible and in memory.
- Follow system appearance, Reduce Motion, Reduce Transparency, and Increase Contrast. Staff text stays still on solid backgrounds.
- Audio only plays when someone presses play. It uses the recordings in the app, never live speech synthesis. New wording needs a new recording and new timings in `Phrases.json`.
- Staff should never have to touch the phone. Celio asks out loud, they answer out loud, and the owner taps what they hear.

## Collaboration
Explain major changes briefly before implementation and describe verification afterward. Tie short practical teaching to the actual code. Do not claim device, accessibility, offline, or content validation that has not happened.

Keep checkpoints in Git. Preserve user changes. Do not push unreviewed work or destructively replace files without explaining the impact.
