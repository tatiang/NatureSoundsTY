# Nature Sounds TY iOS changelog

## 2.0.1 development candidate (unreleased)
- Integrated the native SwiftUI app in an independent iOS directory. The existing
  web app and its deployment files are unchanged.
- Preserved the welcome sheet, neutral name, original long-press gesture, and
  About → Resources access. The About screen now reads the installed version.
- Kept ambient playback offline and configured background audio; improved
  control hit areas and neutral app-switching behavior.
- Added a dependency-free Xcode project, bundled privacy manifest, and
  simulator regression tests.
- Made the private ZIP import reproduce the original media bytes without
  committing those files. Added a checked production archive gate.
