# Nature Sounds TY design and QA

## UI decisions

- Now Playing: original artwork is 70% opaque in Daylight/Meadow/Lavender and 55% in Dusk/Midnight, with a fading top scrim for status and navigation. The panel is 84% opaque (solid when Reduce Transparency or Increase Contrast is enabled) so artwork remains visible but text and playback controls retain contrast. Home and Resources are unchanged.

- [Calm’s soundscapes](https://support.calm.com/hc/en-us/articles/360016390734-Using-Calm-s-Content-to-Fall-Asleep) and [BetterSleep](https://apps.apple.com/us/app/bettersleep-relax-and-sleep/id314498713): emphasize one-tap starting, a clear Play/Pause control and sound names over a large feature inventory. Retain the five recordings and original nature artwork.
- [The Trevor Project Resource Center](https://www.thetrevorproject.org/resources/): organize support by user goal. Give immediate support top placement, without turning the learning and community pages into a crisis interface.
- [Apple accessibility guidance](https://developer.apple.com/design/human-interface-guidelines/accessibility): semantic text styles and colors, distinct labels, 44-point or larger controls, and vertical reflow at accessibility sizes.

## Privacy and accessibility checks

1. Dismiss the welcome sheet. A tap at the bottom of Sounds does nothing; a one-second hold opens the resources. With VoiceOver or Switch Control, activate the footer labeled More options. Appearance provides only themes and never leads to Resources.
2. On portrait iPhone and landscape iPad, test standard and largest text sizes. Ensure Sounds stays available while content scrolls, and that VoiceOver can open the original access area and announce controls.
3. Open Talk to Someone, tap a link and cancel. Verify the site hostname is shown before a second affirmative action; no call or site opens automatically. Background the app while in resources and verify return to sounds, including when the confirmation is open. Check Switcher privacy on the device; in-app protections do not erase browser or network records.
4. Play, pause, resume, and leave each of the five sounds. Check lock-screen audio and remote controls on a phone. Audio engine, source filenames, looping and background audio configuration were not edited.
5. Before public review, list both access paths and the safety/exit behavior in review notes. The internal audio provenance notes and public-release rights check are separate from this visual work.
