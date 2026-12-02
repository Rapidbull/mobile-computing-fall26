# Split Tracker

Split Tracker helps runners set a finish-time goal, calculate kilometer splits, find upcoming races and check race-location weather. Sign in to save a split goal or next race. Provider shares the selected distance, goal, race and request state across screens. Firebase Authentication identifies the account and Firestore stores its saved data under its user ID.

## Try the pacing review

Choose 5K, enter a 25-minute goal and calculate the splits. Open **Review my kilometer splits**, enter **5:20**, **5:10**, **5:00**, **4:50** and **4:40**, then tap **Analyze pacing**. The expected estimate is **Getting faster** and an average matching goal pace. On Android, **Read review aloud** uses the device speech engine.

The offline AI uses one-nearest-neighbor classification. It compares pace changes across three equal-distance sections of the whole race with labeled examples of steady, quickening, slowing and uneven pacing. The examples are hand-labeled and illustrative. Each kilometer contributes to the review, including the remaining meters at the end of a half marathon or marathon. The average and goal comparison are calculated directly. The pacing feature needs no AI service or API key.

## Run

Use the existing Firebase configuration and see FIREBASE_SETUP.md for authentication and database setup. From the Flutter project directory run `flutter pub get`, then `flutter run`. Run `flutter test` for automated checks and `flutter build apk --release` for the Android release file.
