# NDAuto — Project Rules for Claude

## Language
**All app UI strings must be in English.** This includes error messages, labels, subtitles, placeholders, alerts, and button titles. The user communicates in French but the app itself is entirely in English.

## App Concept
TBD — to be filled in once the feature spec is provided.

## Documentation
- User-facing documentation goes in `docs-publish/` — separate git repository published on GitHub Pages
- Internal documentation (not published) in `Documentation/UserGuide.md`
- GitHub repo: TBD

## Versioning
- **Always increment the version before any App Store delivery**, without waiting to be asked.
- Version numbers are in `NDAuto.xcodeproj/project.pbxproj` (both Debug and Release configurations).
- Rules:
  - Bug fix or minor change → increment patch: `1.0.0` → `1.0.1`
  - New feature → increment minor: `1.0.1` → `1.1.0`
  - Major redesign → increment major: `1.1.0` → `2.0.0`
- Always increment `CURRENT_PROJECT_VERSION` (build number) by 1 at the same time.

## Codebase
- iOS app written in Swift / SwiftUI
- Minimum target: iOS 17
- Architecture: `@Observable` view models, no Combine

## Core Features
TBD

## Module Architecture (planned)
```
NDAuto/
  App/
    NDAutoApp.swift
    ContentView.swift
  Modules/
  Views/
  Resources/
```

## Build Command
To verify compilation before reporting a fix as done, always run:
```bash
xcodebuild -project NDAuto.xcodeproj -scheme NDAuto \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build \
  2>&1 | grep -E "error:|warning:|BUILD SUCCEEDED|BUILD FAILED"
```
- **BUILD SUCCEEDED** = good to go
- LSP diagnostics in the editor (e.g. "No such module 'UIKit'") are often false positives — trust `xcodebuild`, not LSP

## Version Changelog
| Version | Build | Date | Type | Description |
|---------|-------|------|------|-------------|
| 1.0.0 | 1 | TBD | Initial | Initial release |
