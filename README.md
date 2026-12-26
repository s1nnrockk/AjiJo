# AjiJo

AjiJo is an original, open-source iOS motion-design editor inspired by the creative workflow of mobile animation apps.

The goal is to build a capable editor with a deliberately simple interface: OLED-black surfaces, vivid orange accents, and a compact bottom dock.

## Current stage
- Main workspace and project dashboard
- Full-screen editor with canvas preview, layers, timeline, transport, and tool dock
- New-project sheet with canvas presets, frame rate, and project naming
- Layer creation and basic visibility/lock inspector
- Bottom dock: Projects, Templates, Assets, Settings
- Changelog screen
- Initial iOS SwiftUI app scaffold

## Build
The Xcode project is generated from `project.yml` with XcodeGen. The GitHub Actions workflow builds an unsigned iOS app package and uploads the IPA artifact. Installing it on a device requires a suitable signing method.

```bash
brew install xcodegen
xcodegen generate
xcodebuild -project AjiJo.xcodeproj -scheme AjiJo -sdk iphoneos -configuration Release CODE_SIGNING_ALLOWED=NO
```

## Design direction
- OLED black (#050505) background
- AjiJo orange accent (#FF7A1A)
- Minimal typography and clear hierarchy
- Project-first workflow; advanced editing tools will be added in later stages

## License
MIT
