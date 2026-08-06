# NDeasy — Project Rules for Claude

**Naming:** internal project/code name is `NDeasy` (no space — required for Swift identifiers, bundle ID `gduvalsc.NDEasy`, folders). The **App Store display name is "ND Easy" (with a space)** — set via `CFBundleDisplayName` in `Info.plist` and `PRODUCT_NAME` in `project.yml`. Use "ND Easy" in any user-facing or ASO copy; use `NDeasy` in code/file/folder references.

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
    static let supportEmail = "supportndeasy@icloud.com"
    static let documentationURL = "https://gduval78.github.io/NDeasy/"
    static let supportAppName = "NDeasy"        // routing token for the support agent
    // + supportMetaBlock() / supportMailtoURL() : structured Contact-Support mail
}
```
Use `AppConstants.supportEmail` / `AppConstants.documentationURL` everywhere needed (Settings → Support). Never hardcode either inline. The Settings "Contact Support" button opens `AppConstants.supportMailtoURL()`.

## Versioning
- **Always increment the version before any App Store delivery**, without waiting to be asked.
- Version numbers are in `NDeasy.xcodeproj/project.pbxproj` (both Debug and Release configurations).
- Rules:
  - Bug fix or minor change → increment patch: `1.0.0` → `1.0.1`
  - New feature → increment minor: `1.0.1` → `1.1.0`
  - Major redesign → increment major: `1.1.0` → `2.0.0`
- Always increment `CURRENT_PROJECT_VERSION` (build number) by 1 at the same time.
- **Support agent — shipped in 1.1.0 (2026-08-06):** `AppConstants` now
  composes a **structured Contact-Support email** — subject `[Support:NDeasy]` +
  a `SUPPORT-META` block (app/version/build/device/iOS/language) via
  `supportMetaBlock()` / `supportMailtoURL()` — so a shared support agent can
  auto-triage and draft replies. Bumped to `1.1.0` (build 2). (Same change
  shipped in PhotoVideoBackup 2.4.0 and in Qroko.)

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
- **`AVCaptureSession` needs an output to actually stream frames.** An input-only session (no `AVCaptureVideoDataOutput`/preview layer) does not keep the ISP running — `device.iso`/`exposureDuration` stay frozen at their initial value regardless of real scene brightness. `ExposureMeter` adds an unused `AVCaptureVideoDataOutput` (with an empty sample buffer delegate) purely to keep metering live.
- **Release the camera session when the app leaves the foreground.** iOS kills the app (signal 9, `FigCaptureSourceRemote` errors in the console) if it holds `AVCaptureSession` open while backgrounded/locked. `NDMeasureView` watches `\.scenePhase` and calls `meter.stop()` on any non-`.active` phase.
- **A `List` row that is itself a `Button` containing another `Button` breaks `.swipeActions`.** `ProfilePickerView.profileRow` used to wrap the whole row in a `Button` (for tap-to-select) with a nested pencil `Button` — swipe-to-delete silently stopped working. Fix: make the row a plain `HStack` with `.contentShape(Rectangle()).onTapGesture { ... }` for selection, keep only the one real `Button` (the pencil) inside.
- **`.decimalPad` shows the device locale's decimal separator** (e.g. `,` in French) but `Double(String)` only parses `.`. Any free-text numeric `TextField` with `.keyboardType(.decimalPad)` must normalize (`text.replacingOccurrences(of: ",", with: ".")`) before parsing — see `ProfileEditView.parsedDouble(_:)`.

## Data Model

```swift
struct CameraProfile: Identifiable, Codable, Hashable {
    let id: UUID
    var deviceName: String       // e.g. "DJI Mini 5 Pro"
    var lensLabel: String?       // e.g. "Wide", "Tele" — nil if single lens
    var aperture: Double         // fixed f-number, e.g. 2.8
    var baseISO: Double          // base ISO, e.g. 100
    var ownedFilters: [NDFilter] // filters the user actually owns — empty when added from catalog, user adds their own via the edit sheet
}

struct NDFilter: Identifiable, Codable, Hashable {
    let id: UUID
    var stops: Double            // e.g. ND8 = 3 stops, ND32 = 5 stops, ND128 = 7 stops
    var label: String            // e.g. "ND8"
}
// NDFilter.theoreticalScale: full ND2…ND1024 scale, independent of ownership —
// used to show the "ideal theoretical filter" alongside the owned-filter recommendation.

struct CPLReading {
    var sunAzimuth: Double       // degrees
    var sunElevation: Double     // degrees
    var deviceHeading: Double    // degrees, compass
    var angularDifference: Double
    var effectiveness: Effectiveness

    enum Effectiveness: String { case strong, moderate, weak, none }
    // Effectiveness.labelKey: LocalizedStringKey for SwiftUI Text — never use .rawValue directly.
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

### Device builds via CLI — recurring signing issue
Every `xcodegen generate` rewrites `project.pbxproj` from scratch, which wipes any signing state Xcode had cached for the device destination. Building for the physical iPhone via `xcodebuild ... -allowProvisioningUpdates` right after a `xcodegen generate` reliably fails with `No Account for Team "734BTHL79S"` / `No profiles for 'gduvalsc.NDEasy' were found`, even though the same command worked minutes earlier. **Fix:** open `NDeasy.xcodeproj` in Xcode (`open NDeasy.xcodeproj`), select the NDeasy target → Signing & Capabilities, confirm the team `gduvalsc@gmail.com` is selected, and click Run (▶) once from Xcode itself. After that one GUI build, `xcodebuild` from the CLI works again until the next `xcodegen generate`. Installing/launching after a successful CLI build:
```bash
xcrun devicectl device install app --device <device-id> "<DerivedData path>/ND Easy.app"
xcrun devicectl device process launch --device <device-id> <bundle-id>
```
Note the **installed bundle ID may differ** from `PRODUCT_BUNDLE_IDENTIFIER` when signed with the free "iOS Team Provisioning Profile: *" — check the `bundleID:` field printed by `device install app` before calling `process launch`.

## PhotoVideoBackup Relationship
- Separate app, separate ASO listing, no shared code or dependency
- Cross-promotion planned via in-app links once both apps are published

## App Store delivery — what's done vs. still needed
Done:
- Bundle ID `gduvalsc.NDEasy`, display name "ND Easy", app icon, 8-language localization, privacy policy live at `https://gduval78.github.io/NDeasy/privacy-policy.html`.

Still needed before submission (none of this can be done by Claude alone — flag to the user):
- **App Store Connect listing**: create the app record, screenshots (per device size), ASO copy (title/subtitle/keywords/description) informed by the competitor analysis above, App Privacy questionnaire (camera + location usage, no data collected/transmitted per the privacy policy).
- **Apple Developer Program membership** — current builds are signed with the free "iOS Team Provisioning Profile: *", which cannot be submitted to the App Store; a paid Program membership + a real Distribution certificate/profile are required first.
- **Version bump** — per the Versioning rule above, increment `MARKETING_VERSION`/`CURRENT_PROJECT_VERSION` only when the user signals actual delivery readiness, not during this dev session.
- **Field calibration** — the "Points of Caution" auto-exposure caveat above is still unverified against a real light meter; worth doing before the first release, not just before every future change.
- **Insta360 Luna Ultra tele aperture** — still unconfirmed (see Seed Camera Profiles table) — verify before relying on it in ASO copy or screenshots.

## Version Changelog
| Version | Build | Date | Type | Description |
|---------|-------|------|------|-------------|
| 1.1.0 | 2 | 2026-08-06 | Feature | Structured Contact-Support email for the shared support agent — subject `[Support:NDeasy]` + `SUPPORT-META` block (app/version/build/device/iOS/language) via `AppConstants.supportMetaBlock()` / `supportMailtoURL()`. Also: support email changed to `supportndeasy@icloud.com` (app + docs + privacy policy); Base ISO footer hint on the profile edit sheet; corrected bundle ID casing to `gduvalsc.NDEasy` in docs. |
| 1.0.0 | 1 | TBD | Initial | Initial release. Renamed from NDAuto to NDeasy (display name "ND Easy"). Added: 8-language localization (en/fr/de/es/it/pt/zh-Hans/ru) with in-app language override; Settings tab (Language, About, Support); app icon; "ideal theoretical filter" shown alongside the owned-filter recommendation (ND2–ND1024 scale); continuous live light measurement (was a single-shot read); camera profiles editable post-creation (rename, change aperture/ISO, add/remove owned filters) with no default filter kit on catalog add; fixed swipe-to-delete on camera profiles; fixed decimal comma/dot parsing on the aperture field; public documentation site (`docs/`, GitHub Pages) and privacy policy. |
