# Nature Sounds TY iOS changelog

## Unreleased

- Make all five playback backgrounds more visible and the Now Playing card slightly translucent, while honoring Reduce Transparency and Increase Contrast. Home, resources, audio, and privacy behavior remain unchanged.

- Replace the Sounds info button with a theme-only Appearance control. Keep the one-second footer hold, a neutrally labeled accessibility action, and the automatic return to Sounds when backgrounded.

- Add Dusk (soft slate) and Midnight (the original deep-teal appearance) as optional themes. Daylight remains the default.

- Add Daylight, Meadow, and Lavender in About → Theme. Daylight stays the default, and the selected theme is saved on the device.

- Give Sounds, Now Playing, About, and Resources a daylight palette that stays bright in system Dark Mode. Keep onboarding, privacy cover, resource access, and playback unchanged.

## Next native beta

- Brighter soundscape colors, with a distinct accent for each sound and a warmer, color-coded resource hub. The approved welcome, discreet entry paths, privacy cover, and audio playback are unchanged.

## Family beta design refresh

- Modern soundscape browsing and explicit play/pause controls, using the original artwork.
- Redesigned LGBTQ+ resource hub with goal-based navigation, Dynamic Type reflow, persistent exit to Sounds, and named external website confirmation.
- Preserves the original welcome, long-press access, About access, and audio playback engine.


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

### Resource and soundscape refinement
- Boosted Rain and White Noise background texture and panel translucency, retaining a solid panel for Reduce Transparency and Increase Contrast.
- Privacy Policy now uses the same explicit browser-history confirmation as external resources.
- Reviewed youth resources against official organization pages (2026-12-18); prioritized youth-facing Trevor Project and Glisten guides, added Trans Lifeline (limited hours), and improved PFLAG/CenterLink/TLC destinations and crowdsourced-restroom caveats. 988 is general U.S. crisis support, not a specialized LGBTQ+ service.
- Added an approved plain-language Important Information notice to Appearance and the resource hub (not an agreement or acceptance gate). Keeps the sound home screen neutral.
