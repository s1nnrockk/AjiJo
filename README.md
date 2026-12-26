# AjiJo

AjiJo is an original iOS motion-design editor built around a simple creative workflow.

The interface uses OLED-black surfaces, vivid orange accents, clear labels, and compact controls. The goal is to keep everyday editing approachable while building a capable animation engine underneath.

## Current stage
- Live canvas effect previews with adjustable intensity (blur, glow, monochrome, warm, dream)
- App settings for language, haptics, and reduced motion
- Interface localization: English, Russian, Ukrainian, German, French, Spanish, Turkish
- iOS 16.0 deployment target for compatibility with iOS 27.2.1
- Local project library and editor document autosave
- Photo library import for image layers
- Custom vector icon set and spring-based UI transitions
- Smooth eased keyframe interpolation
- Projects dashboard and project creation
- Full-screen canvas preview
- Layer stack and timeline
- Timeline playback with looping
- Keyframe animation for position, scale, rotation, and opacity
- Layer properties panel with direct controls
- Keyframe markers and time scrubber
- Bottom dock: Projects, Templates, Assets, Settings
- Changelog screen

## In development
- Full effect stack per layer and persistent effect presets
- Import video
- Bezier curve editor and per-keyframe easing controls
- Real-time effects and transitions
- Audio tracks
- Render and export video

## Build
The Xcode project is generated from `project.yml` with XcodeGen. GitHub Actions builds an unsigned iOS package and uploads the artifact. Installing it on a device requires a suitable signing method.

```bash
brew install xcodegen
xcodegen generate
xcodebuild -project AjiJo.xcodeproj -scheme AjiJo -sdk iphoneos -configuration Release CODE_SIGNING_ALLOWED=NO
```

## Design direction
- OLED black background
- AjiJo orange accent
- Simple controls with advanced properties kept in a focused inspector
- Project-first workflow

## License
MIT


### Media and rendering (0.6.0)
- Import still photos from Photos.
- Import video and audio files through the iOS Files picker.
- Export a 10-second animated composition to MP4, with selected effects rendered into the frames.
- Mix the first imported audio layer into the exported MP4.
- Additional effects: Sepia, Invert, Vignette, Sharpen, Contrast, Fade, Cool, and Vintage.

Current limits: video export is capped at 30 FPS and 1280 px per dimension. The timeline is still a 10-second prototype; clip trimming, multiple audio tracks, and detailed media waveform editing are not implemented yet.


### Timeline and layer controls (0.7.0)
- Imported videos play in the editor preview, synchronized with the editor transport.
- Multiple imported audio layers can play together and are mixed into MP4 exports; audio embedded in imported video files is included too.
- Video and audio layers have source IN/OUT trim controls; clip duration is reflected in the timeline.
- Each visual layer can have its own effect and intensity, persisted in the project and included in export.

Current timeline limits: imported clips currently begin at composition time zero. Moving clips to arbitrary timeline positions, splitting clips, waveform display, and audio volume automation are still in development.
