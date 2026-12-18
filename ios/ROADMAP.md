# Nature Sounds TY iOS roadmap

Target: obtain Apple’s approval of the update to the existing Nature Sounds TY
listing by the December 27, 2026 removal deadline. Upload and submission alone
do not satisfy the published notice.
The current web build is independent and is not changing in this milestone.

## Native candidate
- Build with the verified existing App Store identity, keeping signing changes
  local to this app.
- Run the iPhone simulator regressions for welcome persistence, audio controls,
  both resource entry routes and navigation, large text, and blocking
  accidental handoff to external resources.
- Check current links and make all features discoverable to App Review.

## Before Apple validation
- Obtain redistribution clearance or use documented replacements for each
  audio and artwork file. Confirm exact, square, opaque AppIcon identity.
- Test sound quality and looping by ear, hardware screen lock, Control Center,
  real interruption and VoiceOver behavior on an iPhone; verify iPad layout if
  iPad remains supported.
- Review iOS privacy, content and age rating, accessibility and any applicable
  availability settings. Version the policy and remove the old build’s Bugsnag
  claim for this native release only. Add appropriate privacy/support URLs, screenshots,
  review notes and contact information to the existing listing.
- Produce a distribution archive only after media clearance, verify bundle
  metadata and signature, then run App Store Connect validation. Do not
  create a new listing.
