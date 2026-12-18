# Nature Sounds TY for iOS

This folder is the native SwiftUI 2.0.1 **development candidate** for the
existing Nature Sounds TY app. The web app remains in the repository root
and is not built from this folder. The checked-in Xcode project does not need
XcodeGen or any third-party Swift packages.

## Build on Mac

Open NatureSoundsTY.xcodeproj and select the **NatureSoundsTY** scheme.
The minimum deployment target is iOS 17, replacing the historical 1.9 listing’s
iOS 10 support. The project builds with an installed
Xcode SDK using:

~~~sh
xcodebuild -project ios/NatureSoundsTY.xcodeproj -scheme NatureSoundsTY \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath ios/Build/Derived CODE_SIGNING_ALLOWED=NO build
~~~

The public source build has neutral placeholder backgrounds and no audio.
That is intentional: the original recordings are not yet cleared for release
and the public repository does not distribute the candidate’s binary media. A developer who is authorized to use
the original candidate ZIP for **private simulator testing** can stage it locally:

~~~sh
ios/import-private-media.sh /absolute/path/to/NatureSoundsTY_iOS_v2.0.1.zip
~~~

The script verifies the candidate ZIP's SHA-256; all imported media and local
configuration remain ignored by Git. It intentionally holds the supplied
1094×1823 image outside the asset catalog. The existing listing needs a verified
original/approved 1024×1024 opaque icon, not that portrait file. The first-launch
welcome and app's main background still use their existing design locally.
Do not upload the original media to the public repository, Apple or another
recipient while rights are unverified.

For simulator UI tests, select an iPhone simulator you can use for QA:

~~~sh
xcodebuild -project ios/NatureSoundsTY.xcodeproj -scheme NatureSoundsTY \
  -destination 'id=SIMULATOR_UDID' \
  -derivedDataPath ios/Build/Derived -parallel-testing-enabled NO \
  CODE_SIGNING_ALLOWED=NO test
~~~

With no privately staged audio, skip the audio test by adding
\`-skip-testing:NatureSoundsTYUITests/NatureSoundsTYUITests/testAllFiveAudioControls\`.
The tests do not follow external links or contact support services.

## 2026-12-12 Mac verification

- Xcode 27.2 (27B52), iOS 27.2 SDK, iPhone 16 Pro simulator runtime iOS 27.0.
  The app and the four-test XCUITest runner built for arm64. The signed
  distribution build is not yet configured against the existing listing.
- The bundle contained all five locally staged MP3s, the privately cropped
  1024×1024 opaque icon, compiled artwork and a valid privacy manifest.
  Core Audio recognized each original clip as MP3.
- Runtime tests could not start: the Mac's boot volume ran out of space.
  Installing the app on the already-running simulator failed with the same
  storage error. No onboarding, audio, resource flow, or accessibility
  test is reported as passed. Free several gigabytes and rerun the suite.
  Device listening, lock screen, interruptions and an actual VoiceOver
  pass remain separate from simulator coverage.

## Review and privacy

The app offers five ambient sounds and LGBTQ+ support and learning resources.
The first welcome sheet explains how to press and hold the bottom of the main
screen for about one second. VoiceOver or Switch Control users can activate
the neutrally labeled **More options** accessibility action at the same footer.
The visible **Appearance** control offers themes and a neutral **Privacy Policy** link; it does not open the resource hub. Describe the resource
hub and how to open it in the store description and App Review notes. The hub includes a neutral Home exit; backgrounding
returns to the sound screen and closes pending external links. Before opening
any resource link, the app warns that external browsing may leave records.

No account, microphone permission, analytics SDK or app-controlled network
service is used. The welcome preference stays in the app's UserDefaults and is
declared by the bundled privacy manifest. External websites have their own
practices. The 1.9 listing’s crash-diagnostics label and linked Bugsnag wording describe
the old app, not this native target. Before submission, publish the native-only policy at
https://tatiang.github.io/NatureSoundsTY/privacy-ios.html and use that URL in
App Store Connect. Verify and update App Privacy answers for the exact bundle.
Do not change the policy for the legacy release or unrelated apps.

## Archive gate

Use the verified existing listing's bundle identifier and developer team.
Production archives are blocked unless the original/approved icon and all
twelve sound/background files are signed off and their exact bytes match a
private \`ios/MediaClearance.sha256\` allowlist. The format is one
\`sha256  NatureSoundsTY/…\` line per asset, relative to \`ios\`. Preserve dated
licensing evidence separately. A local, ignored \`PrivateMedia.xcconfig\` can
enable the approved AppIcon set with
\`ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon\`. The archive gate validates
the icon geometry and rejects unexpected files and symbolic links.

A technical QA-only archive may explicitly override the gate with
\`NATURE_SOUNDS_QA_ARCHIVE=YES\`; it is strictly private and must not be uploaded,
distributed, or used to validate with Apple. For production, perform local
bundle checks plus **Organizer → Validate App** against the existing listing
after rights are confirmed. Validation and submission are separate.

See [CHANGELOG.md](CHANGELOG.md), [ROADMAP.md](ROADMAP.md), and the
[release gate](https://github.com/tatiang/NatureSoundsTY/issues/1).

See [DESIGN.md](DESIGN.md) for the refreshed UI, comparative references, and device QA.
