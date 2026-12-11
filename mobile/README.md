# SASA mobile (Flutter)

The field app for SASA: Today, Grievances, Stakeholders, Engagements and
Commitments, and logging grievances, engagements and stakeholders. It talks to
the same API as the web app; by default the live one at
`https://api.sasacompliance.com/api/v1`.

The Expo app in `../app` is separate and unchanged.

## Run

```bash
flutter pub get
flutter run                                   # against the live API
flutter run --dart-define=SASA_API_URL=http://127.0.0.1:8020/api/v1   # against a local API
```

## Build

```bash
flutter build apk --release        # build/app/outputs/flutter-apk/app-release.apk
flutter build appbundle --release  # for Google Play (needs your own upload key)
flutter build ipa --release        # for the App Store (needs your Apple team in Xcode)
```

The Android release is signed with the debug key until a release key is set up
in `android/app/build.gradle.kts`. That is fine for installing directly on a
phone. Google Play needs a real key.

## End-to-end test

Signs in as a seeded test account, walks every tab, checks form validation,
logs a real anonymous grievance and screenshots each screen into
`build/screens/`. Run it against a local, seeded API, never production:

```bash
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/app_test.dart \
  --dart-define=SASA_API_URL=http://127.0.0.1:8020/api/v1
```

## Rules it keeps

- Says "Saved to SASA" only once the server has the record.
- Anonymous grievances send no identity fields at all.
- Tabs and actions follow the signed-in user's permissions.
- Colours come from `lib/theme.dart`, in a dark and a light palette.
