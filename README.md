# AjiJo

AjiJo is an original iOS motion-design editor built around a simple creative workflow.

The interface uses OLED-black surfaces, vivid orange accents, clear labels, and compact controls. The goal is to keep everyday editing approachable while building a capable animation engine underneath.

## Current stage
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
