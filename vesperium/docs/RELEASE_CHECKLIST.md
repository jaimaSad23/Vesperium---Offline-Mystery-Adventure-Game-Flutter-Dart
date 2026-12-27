# Release checklist

Google decides whether an app is approved. Nothing here guarantees it.

## 1. Decisions that cannot be changed later

- [ ] The name. Search Google Play and trademark registers: another *Vesperium* exists
- [ ] The application ID, now `com.vesperiumgame.vesperium` in `android/app/build.gradle.kts`. Permanent after the first upload
- [ ] The licence of the code, and of the story, art and sound

## 2. Your details and the signing key, once

- [ ] `powershell -ExecutionPolicy Bypass -File tool\setup_release.ps1` asks for your name and email, fills in the credits and the privacy policy, and makes the key in `E:\Keys`
- [ ] Two copies of `vesperium-upload.jks` and its password in two safe places
- [ ] Neither the key nor `android/key.properties` is in Git: `git status --short` must not show them

## 3. Website and direct download

- [ ] GitHub, Settings, Pages: Source is GitHub Actions
- [ ] A release on GitHub with `release\vesperium.apk` attached under exactly that name
- [ ] The button on the website downloads it, and it installs on a phone
- [ ] Android will accept apps from registered developers only in more and more countries. Register the app before relying on direct downloads
- [ ] The app from the website and the one from Google Play must have the same key, or neither can update the other. In Play Console, choose to provide a copy of your own key before the first open or production release

## 4. Test

- [ ] Everything in `docs/TEST_PLAN.md`, with results written down

## 5. Build

- [ ] `powershell -ExecutionPolicy Bypass -File tool\build_release.ps1`
- [ ] The results are `release\vesperium.apk` for the website and `release\vesperium.aab` for Google Play

## 6. Play Console

- [ ] Developer account, with identity verified
- [ ] Create the app: English, Game, Free
- [ ] Accept Play App Signing
- [ ] Store listing: the texts in `store/listing/en-US`, the graphics in `store/graphics`
- [ ] Screenshots: `powershell -ExecutionPolicy Bypass -File tool\screenshots.ps1`, then choose at least three
- [ ] App content: the answers in `store/declarations.md`
- [ ] Internal testing: upload the bundle, install it from Google Play on two phones
- [ ] Read the pre-launch report and fix what it finds
- [ ] Closed testing: personal accounts made after 13 November 2023 need at least 12 testers, opted in for 14 days in a row. Aim for 20
- [ ] Apply for production, describing the test honestly
- [ ] Release to part of the users first, then to all

## 7. Afterwards

- [ ] Tag the version in Git: `git tag v1.0.0`
- [ ] For every update, raise the number after `+` in `pubspec.yaml`
- [ ] Keep the debug symbols of each version
