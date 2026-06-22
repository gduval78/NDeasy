# NDeasy — Project Rules for Claude

**Naming:** internal project/code name is `NDeasy` (no space — required for Swift identifiers, bundle ID `com.gerardduval.NDeasy`, folders). The **App Store display name is "ND Easy" (with a space)** — set via `CFBundleDisplayName` in `Info.plist` and `PRODUCT_NAME` in `project.yml`. Use "ND Easy" in any user-facing or ASO copy; use `NDeasy` in code/file/folder references.

## Language
**Write all UI string literals in English** — this is the source language and the xcstrings key. Translations for French (`fr`), German (`de`), Spanish (`es`), Italian (`it`), Portuguese (`pt`), Chinese Simplified (`zh-Hans`), and Russian (`ru`) live in `NDeasy/Resources/Localizable.xcstrings`. The user communicates in French, but English is always the code-level string.

When adding a new user-facing string:
1. Write the English literal directly in the Swift code (SwiftUI `Text`, `Label`, `Button`, etc. auto-localize string literals).
2. For `String`-returning contexts (computed properties, ViewModels), use `String(localized: "…")`.
3. Add FR / DE / ES / IT / PT / ZH-HANS / RU translations to `Localizable.xcstrings`.
4. Also add translations to `InfoPlist.xcstrings` for any plist-level strings (`NSCameraUsageDescription`, `NSLocationWhenInUseUsageDescription`, etc.).

**Every feature extension must include full localization.** Never ship a new view or string without its 7 translations.

### LanguageManager — critical localization rules

The app uses a custom `LanguageManager` (`NDeasy/Modules/LanguageManager.swift`) that swizzles `Bundle.main` with `LanguageBundle` to intercept `localizedString(forKey:value:table:)`. This works for most cases but has **known limitations** (same as PhotoVideoBackup, which pioneered this pattern):

**`String(localized: key, locale: someLocale)` does NOT reliably bypass `LanguageBundle`** — the `locale:` parameter is often ignored; the result depends on `LanguageManager.selectedCode`, not the locale passed.

**The only reliable way to respect the selected language in a View** is `Text(LocalizedStringKey)` — SwiftUI's `Text` uses `.environment(\.locale, languageManager.currentLocale)` (set at the root in `NDeasyApp`) and bypasses the `LanguageBundle` issue entirely.

**Rules for localized strings in Views:**
- Prefer `Text("key")` (LocalizedStringKey literal) over `String(localized: "key")` wherever possible.
- **Never embed a numeric/dynamic interpolation inside a localized `Text` literal** (e.g. `Text("Stops needed: \(value)")`) — Xcode's xcstrings format-placeholder spelling for interpolated arguments is fragile to hand-author and easy to get subtly wrong across 7 languages. Instead split into a plain `LocalizedStringKey` label (no interpolation) + a separate `Text(verbatim:)` for the dynamic value, composed in an `HStack`. See `NDResultView.labeledValue(_:_:)` and `CPLView`'s azimuth/heading rows for the pattern.
- When a ternary picks between two string literals for a `Text`/`.navigationTitle`, write it as `condition ? Text("A") : Text("B")`, not `Text(condition ? "A" : "B")` — the latter can resolve to the `String` (verbatim) overload instead of `LocalizedStringKey` depending on type inference, silently breaking localization for that string.
- For verbatim (user-provided or brand-name) strings — camera/device model names, filter labels like "ND8" — use `Text(verbatim: value)` to prevent SwiftUI from treating them as localization keys.
- `CPLCalculator.Effectiveness.labelKey` returns a `LocalizedStringKey` for use in SwiftUI `Text`, mirroring PhotoVideoBackup's `FolderOrganization.labelKey` pattern — add a `labelKey` computed property to any new `enum` whose cases are shown as `Text` instead of using `.rawValue` directly.

The app language follows the iPhone system language by default. Users can override it in Settings → Language (in-app picker powered by `LanguageManager`).

## App Concept
NDeasy measures ambient light through the iPhone camera (used as a light meter) and recommends, among the ND filters the user actually owns, which one to mount on their camera/drone — without requiring them to understand exposure stops.

**Differentiation:** PhotoPills, ND Filters, Long Exposure Calculator, and discontinued PolarPro all require manual ISO/shutter input — no automatic camera measurement.

⚠️ **Direct competitor confirmed (2026-06):** **ND Meter by Camera Butter** (free, iOS + Android) already does camera-based automatic light measurement and recommends ND strength + shutter + ISO, explicitly targeting drones/action cams/GoPro — the same audience as ND Easy. Camera Butter also sells DJI/FPV ND filters, giving them a product-line tie-in we don't have. Remaining differentiation to validate/lean into: per-model camera profiles with real aperture/base ISO (not generic), recommending only among filters the user actually owns (not a theoretical range), and the CPL solar-orientation module — confirm Camera Butter doesn't already cover these before finalizing ASO copy.

AutoND (camera-based graduated ND calculator for landscape photography, dynamic-range driven) is a weaker/adjacent competitor — different niche (static landscape photography vs. drone/action video), no fps/180°-rule logic, no camera profiles. Low overlap risk.

**Target audience:** not expert videographers who already know how to calculate ND — the general public who bought a drone/camera with a filter kit included (e.g. Fly More kit) and doesn't know which one to use.

NDeasy is a separate app from PhotoVideoBackup (no merge): different usage moments (before/during shooting vs. after, for backup), isolated risk (the live camera module is younger and shouldn't affect PhotoVideoBackup's stable reviews), and two distinct ASO listings. Cross-promotion is planned between the two apps once published (in-app cross-links only, no shared code).

**Monetization:** one-time purchase or free — no subscription, consistent with competing utility apps.

## Documentation
- User-facing documentation is in `docs/` at the repo root — published via GitHub Pages directly from this same repo (Settings → Pages → branch `main`, path `/docs`; GitHub Pages only allows `/` or `/docs` as the source path, not arbitrary folder names)
- GitHub repo: `git@github.com:gduval78/NDeasy.git` — same repo as the app code, no submodule
- Live site: `https://gduval78.github.io/NDeasy/`
- To publish: commit and push `docs/` changes like any other file in this repo
- Internal documentation (not published) is in `Documentation/UserGuide.md` — keep it in sync with `docs/index.md`
- Screenshots are in `docs/images/`

## AppConstants
`App/AppConstants.swift` centralises app-wide constants:
```swift
enum AppConstants {
    static let supportEmail = "supportndeasy@gmail.com"
    static let documentationURL = "https://gduval78.github.io/NDeasy/"
}
```
Use `AppConstants.supportEmail` / `AppConstants.documentationURL` everywhere needed (Settings → Support). Never hardcode either inline.

## Versioning
- **Always increment the version before any App Store delivery**, without waiting to be asked.
- Version numbers are in `NDeasy.xcodeproj/project.pbxproj` (both Debug and Release configurations).
- Rules:
  - Bug fix or minor change → increment patch: `1.0.0` → `1.0.1`
  - New feature → increment minor: `1.0.1` → `1.1.0`
  - Major redesign → increment major: `1.1.0` → `2.0.0`
- Always increment `CURRENT_PROJECT_VERSION` (build number) by 1 at the same time.

## Codebase
- iOS app written in Swift / SwiftUI
- Minimum target: iOS 17
- Architecture: `@Observable` view models, no Combine
- IAP via StoreKit 2 if monetization needed (one-time unlock, no subscription)

## Core Features

### 1. ND Filter Recommendation (primary feature)
- Open an `AVCaptureSession` with `AVCaptureDevice` in `.continuousAutoExposure`
- Wait for auto-exposure to stabilize (`exposureTargetOffset` near 0)
- Read ISO, `exposureDuration` (shutter speed), and the iPhone lens' fixed aperture
- Compute scene EV (device-independent):
  `EV = log2(N²/t) − log2(ISO/100)`
- Compute the target EV for the user's real camera (its fixed aperture + base ISO) at the desired video shutter speed (180° rule: `1/(2×fps)`)
- Stops of ND needed = difference in stops between scene EV and target EV
- Compare this requirement against the filters the user actually owns (a discrete list, not a continuous calculation) → recommend the closest match, show the actual shutter speed obtained with that filter

### 2. Camera/Lens Profiles
- Profile granularity is per optical module (fixed aperture + base ISO per module), not per device as a whole — some devices (e.g. Insta360 Luna Ultra) expose multiple modules with different specs
- One-time setup: user picks their model from a preloaded list (aperture/ISO already known); the standard filter kit is suggested automatically based on the model (e.g. Mini 5 Pro → ND8/32/128 by default), editable
- Field usage: select an existing profile → point the iPhone → result. No input needed at this point
- Fallback: camera not in the database → manual aperture + base ISO entry

### 3. CPL (Polarizer) Orientation Module — secondary feature, separate tool
- CPL effectiveness depends on sun/viewing-axis geometry, not on ambient brightness — not a duplicate of the ND module, uses different inputs (compass/GPS/clock instead of camera/AE)
- Compute solar azimuth/elevation from GPS position + time (standard solar position formula)
- Read device heading via `CoreLocation` (`CLHeading`)
- Angular difference between viewing axis and sun → effectiveness rating: strong / weak / none (max effect ~90° from the sun, null facing/away from the sun)
- Must subtract the CPL's light loss (~1–1.5 stop) from the ND calculation when both filters are stacked
- No known competitor offers this solar-orientation calculation for CPL — additional product angle

### 4. UV / Black Mist — informational only, no calculation
- **UV**: negligible optical effect on digital sensors. Static educational content only (lens protection, flare risk on bright point sources)
- **Black Mist / diffusion**: purely aesthetic, nothing to measure. Static educational content only

## Points of Caution
- Apple's auto-exposure algorithm optimizes for "a well-exposed photo," not for a neutral light-meter-style reading — calibration must be validated in the field (comparison against a real light meter)
- Handle ISO/shutter min-max bounds and behavior in very low light
- On multi-lens iPhones, correctly identify which camera/lens is active

## Data Model

```swift
struct CameraProfile: Identifiable, Codable {
    let id: UUID
    var deviceName: String       // e.g. "DJI Mini 5 Pro"
    var lensLabel: String?       // e.g. "Wide", "Tele" — nil if single lens
    var aperture: Double         // fixed f-number, e.g. 2.8
    var baseISO: Double          // base ISO, e.g. 100
    var defaultFilterKit: [NDFilter]
}

struct NDFilter: Identifiable, Codable, Hashable {
    let id: UUID
    var stops: Double            // e.g. ND8 = 3 stops, ND32 = 5 stops, ND128 = 7 stops
    var label: String            // e.g. "ND8"
}

struct CPLReading {
    var sunAzimuth: Double       // degrees
    var sunElevation: Double     // degrees
    var deviceHeading: Double    // degrees, compass
    var angularDifference: Double
    var effectiveness: Effectiveness

    enum Effectiveness { case strong, weak, none }
}
```

## Seed Camera Profiles (priority coverage)
| Device | Lens | Aperture | Base ISO | Default kit |
|---|---|---|---|---|
| DJI Mini 3 Pro | — | f/1.7 | 100 | ND8 / ND16 / ND32 |
| DJI Mini 5 Pro | — | f/1.7 | 100 | ND8 / ND32 / ND128 |
| Insta360 X5 | — (dual fisheye, identical specs) | f/2.2 | 100 | ND8 / ND16 / ND32 |
| Insta360 Luna Ultra | Wide | f/2.0 | 100 | ND8 / ND32 / ND128 |
| Insta360 Luna Ultra | Tele | f/2.0–2.8 (⚠️ unconfirmed, verify before shipping) | 100 | ND8 / ND32 / ND128 |

⚠️ **Unconfirmed before implementation:** Luna Ultra tele aperture spec, and whether the ND filter mounts per-module or on a single shared mount. Verify via Insta360's site / field test before finalizing the lens-selection UI.

The profile database is meant to grow over time from user feedback, the way PhotoPills grew its camera body database.

## Module Architecture (planned)
```
NDeasy/
  App/
    NDeasyApp.swift               — root scene, applies LanguageManager locale override
    ContentView.swift             — TabView: ND Meter / Polarizer / Profiles / Settings
    AppConstants.swift            — supportEmail, documentationURL
  Modules/
    LanguageManager.swift         — Bundle.main swizzle for app-language override (see Language section)
    Profiles/
      CameraProfile.swift
      NDFilter.swift
      ProfileStore.swift          — persistence (JSON/UserDefaults), seed data
    NDMeter/
      ExposureMeter.swift         — AVCaptureSession, AE stabilization, EV read
      NDCalculator.swift          — EV math, stops needed, filter matching
    CPL/
      SolarCalculator.swift       — azimuth/elevation from GPS + time
      HeadingProvider.swift       — CoreLocation heading
      CPLCalculator.swift         — angular diff, effectiveness rating
  Views/
    ProfilePickerView.swift
    ProfileEditView.swift         — manual aperture/ISO fallback, kit editing
    NDMeasureView.swift           — live camera view + measuring state
    NDResultView.swift            — recommended filter + resulting shutter speed
    CPLView.swift                 — compass-style orientation guidance
    SettingsView.swift            — Language picker, About, Support
  Resources/
    Localizable.xcstrings         — UI strings, 8 languages
    InfoPlist.xcstrings           — usage description strings, 8 languages
```

## Build Command
To verify compilation before reporting a fix as done, always run:
```bash
xcodebuild -project NDeasy.xcodeproj -scheme NDeasy \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build \
  2>&1 | grep -E "error:|warning:|BUILD SUCCEEDED|BUILD FAILED"
```
- **BUILD SUCCEEDED** = good to go
- LSP diagnostics in the editor (e.g. "No such module 'UIKit'") are often false positives — trust `xcodebuild`, not LSP
- Note: the camera/AE-stabilization logic in `ExposureMeter` cannot be meaningfully exercised in the Simulator (no real camera/exposure hardware) — verify that path on a physical device.

## PhotoVideoBackup Relationship
- Separate app, separate ASO listing, no shared code or dependency
- Cross-promotion planned via in-app links once both apps are published

## Version Changelog
| Version | Build | Date | Type | Description |
|---------|-------|------|------|-------------|
| 1.0.0 | 1 | TBD | Initial | Initial release |
