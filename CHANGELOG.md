# Changelog

## [0.5.0] — 2026-12-26
### Added
- iOS deployment target remains iOS 16.0, covering devices on iOS 27.2.1 and later supported releases.
- Live canvas effect previews: Soft Blur, Glow, Monochrome, Warm, and Dream, with adjustable intensity.
- Settings page with persistent language selection, haptic feedback, and reduced-motion preferences.
- Interface localization foundation for English, Russian, Ukrainian, German, French, Spanish, and Turkish.

### Improved
- Main navigation and project creation copy localized.
- Editor preview labels and effect controls localized.
- Reduced-motion preference shortens selected transitions.


## [0.4.0] — 2026-12-26
### Added
- Custom SwiftUI vector icon set replacing SF Symbol image usage throughout the interface.
- Local project library persistence using an atomic JSON file.
- Editor document autosave for layers, visibility, lock state, transforms, and keyframes.
- Photo library import for image layers, with media copied into app storage.
- Smooth ease-in-out interpolation between keyframes.
- Spring-based selection and navigation transitions.

### Notes
- The editor supports imported still images. Video import, audio, live effects, and video export remain in development.


## [0.3.0] — 2026-12-26
### Added
- Keyframe data model for animated layer properties.
- Timeline playback at the project frame rate with looping.
- Animated position, scale, rotation, and opacity.
- Keyframe markers in the timeline.
- Layer properties panel with direct controls.
- Quick add actions for shape, text, and image placeholder layers.

### Notes
- Image layers are still placeholders. Media import, effects processing, audio, and video export are planned for later milestones.

## [0.2.0] — 2026-12-26
### Added
- Full-screen motion editor opened from recent projects and immediately after project creation.
- Canvas preview with live layer visibility.
- Timeline with layer clips, time ruler, playhead, and scrubber.
- Playback controls and timecode display.
- Add shape, text, image, and background layers.
- Layer inspector with visibility and lock toggles.
- Editor tool dock: Move, Shape, Text, Image, Effects.
- Export entry point with a clear not-yet-available notice.

## [0.1.0] — 2026-12-26
### Added
- Initial SwiftUI iOS app scaffold.
- OLED-black interface with orange accent color.
- Main Projects dashboard and recent-project cards.
- Bottom dock navigation: Projects, Templates, Assets, Settings.
- New project sheet with project name, canvas presets, and 24/30/60 FPS options.
- Changelog sheet.
- XcodeGen project configuration.
- GitHub Actions workflow for building an unsigned IPA artifact.
