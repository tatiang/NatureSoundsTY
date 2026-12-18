# Native App Store privacy preparation

- Publish the reviewed `privacy-ios.html` to the GitHub Pages publishing branch as `privacy-ios.html`, separate from the policy for v1.9. Verify it is reachable over HTTPS before shipping a build that links to it.
- Set the App Store Connect policy URL to `https://tatiang.github.io/NatureSoundsTY/privacy-ios.html`. Confirm the App Privacy answers against the exact signed binary, including the absence of app-controlled analytics and crash reporting SDKs.
- In reviewer notes: No account required. Play any ambient sound. From Sounds, press and hold the area beneath the sound buttons for about one second to reach Resources, or use VoiceOver and activate More options. Home returns to Sounds. Switching away also returns to Sounds. The visible Appearance page contains themes and the Privacy Policy link.
- Build 9 was a TestFlight upload; it lacks the in-app policy link. Prepare a new numbered signed build after policy publication. Do not submit or release without Tatian’s approval and media clearance.
