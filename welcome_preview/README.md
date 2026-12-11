# Easy English Welcome Preview

A standalone Flutter app for comparing six welcome-page layouts with Easy
English's onboarding copy and illustrations. The Welcome content selector
updates every layout to use the same slide. The sign-in button is a visual sample.

Run the preview in Chrome from the mobile repository:

```sh
cd welcome_preview
flutter pub get
flutter run -d chrome
```

Select a preview in the gallery to open it at a larger scale. Use the arrows to
switch between layouts, and the back button to return to the gallery. For an
Android or iOS preview, use `flutter devices` and pass the device ID to `flutter run -d`.

The layouts are defined in [`lib/welcome_layout.dart`](lib/welcome_layout.dart).
The copy in [`lib/welcome_sample.dart`](lib/welcome_sample.dart) comes from the
mobile app's login screen. The preview bundles copies of the welcome
illustrations from the main app's `assets/` directory so it can run on its own.
