# Flashcard Quiz - Mini Flutter App (Quiz-3)

This small Flutter app demonstrates:

- A scrollable list of flashcards (questions shown on cards).
- Swipe a card (right-to-left) to mark it as "learned" (dismissible with animation).
- Pull down to refresh and load a new quiz set.
- Tap a card to reveal its answer (AnimatedCrossFade).
- A collapsing `SliverAppBar` that shows progress (e.g. "3 of 10 learned") and a progress bar.
- Add a new question dynamically via `AnimatedList` insertion (FAB -> dialog -> insert).

Files created:

- `pubspec.yaml` - minimal manifest.
- `lib/main.dart` - main app source.
- `README.md` - this file with run instructions.

How to run (Windows PowerShell):

1. Ensure Flutter SDK is installed and on PATH.
2. From the project root (`c:\Users\HP\Desktop\last quiz mad`) run:

```powershell
flutter pub get
flutter run
```

Notes & contract:

- Inputs: user interactions (pull-to-refresh, swipe-to-dismiss, tap-to-reveal, add via dialog).
- Outputs: visual UI updates, AnimatedList insertion/removal animations.
- Error modes: If Flutter SDK not installed, `flutter` commands will fail. The app uses only core Flutter widgets so no extra packages required.

Edge cases considered:

- Empty list: progress shows `0 of 0 learned` and progress bar remains empty.
- Dismissing while animation in progress: uses `AnimatedList.removeItem` to animate removal; index can differ during animation but code guards using identity lookup.
- Adding cards with empty fields is prevented by simple trimming.

Possible improvements (follow-ups):

- Persist learned cards locally (shared_preferences).
- Add undo for dismiss (Snackbar with Undo).
- Add unit/widget tests.

Enjoy! 
