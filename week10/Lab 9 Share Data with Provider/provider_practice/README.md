# Lab 9 — Share Data with Provider

Open this folder in VS Code or Android Studio. From its terminal, run:

```sh
flutter pub get
flutter run
```

Use `flutter run -d chrome` for a browser preview. Tap **+**, enter a name, and tap **Save**. Use the trash icon beside an item to delete it.

The app starts in `lib/main.dart`. A single `ChangeNotifierProvider` shares the model across both screens. The home screen watches the model, and Save and Delete read it to update the list.
