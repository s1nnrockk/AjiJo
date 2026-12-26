# Changelog

## [0.7.0] — 2026-12-26
### Added
- Actual AVPlayer-based video playback in the editor preview, synchronized to play and pause.
- Imported audio playback during timeline preview, with multiple audio layers supported.
- Source IN and OUT trimming controls for imported video and audio clips.
- Trimmed clip lengths reflected visually on the timeline.
- Per-layer effect selection and intensity, saved with the project and rendered during MP4 export.
- MP4 export mixes every imported audio layer plus the audio embedded in imported videos, respecting each source trim range.

### Notes
- Media clips currently start at composition time zero; moving clips to arbitrary timeline positions is the next timeline milestone.
- Video preview uses native AVPlayer. Export remains a frame-render pipeline, capped at 30 FPS and 1280 px per dimension.
- The editor timeline is still a 10-second composition prototype. Audio volume automation, waveform visualization, clip splitting, and multi-position clip placement are not implemented yet.


## [0.6.0] — 2026-12-26
### Added
- Import photos from the photo library and store them in the project media folder.
- Import video and audio files through the iOS Files picker; imported assets become timeline layers.
- MP4 export rendered from the animated composition at up to 30 FPS, with selected canvas effects baked into the output.
- Imported video frames are rendered into the exported composition; the first audio layer is mixed into the MP4.
- Export progress and the iOS share sheet for saving or sharing the rendered video.
- Expanded live and export effects: Sepia, Invert, Vignette, Sharpen, Contrast, Fade, Cool, and Vintage.

### Notes
- Video export renders the current 10-second composition. Imported audio is mixed from the beginning and trimmed to the composition duration.
- Video import is currently file-based; imported video is represented by its frames during export. Multiple audio tracks, clip trimming, and full media waveform editing are future work.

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
- The editor supports still-image layers, video/audio imports, and MP4 export.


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
