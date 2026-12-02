# NOOP+

A private iOS variant of NOOP that installs **beside** the official app.

| | NOOP | NOOP+ |
| --- | --- | --- |
| Bundle id | `com.noopapp.noop` | `de.feige.noop` |
| Home-screen name | NOOP | NOOP+ |
| Icon | green ring on dark | red ring with a plus on light |
| Widgets / Live Activities / watch app | yes | no (saves App IDs on a free Apple ID) |

## How it is built

Everything NOOP+-specific lives in this folder and is applied at build time, so merging upstream
`main` into this fork does not conflict with it:

- `apply.sh` — run before `xcodegen generate`: copies `BundleIdSecrets.xcconfig` (prefix `de.feige`)
  to `Config/` and replaces the primary iOS app icon with `icon_1024.png`.
- `package-ipa.sh` — run on the built `.app`: sets the display name to "NOOP+", removes the watch app
  and widget extension, ad-hoc signs with the HealthKit and App Group entitlements, and zips the `.ipa`.
- `.github/workflows/noop-plus-ios.yml` — runs both on every push to the `noop-plus` branch (or by hand)
  and publishes `NOOP-plus-v<version>.ipa` to the `noop-plus-latest` prerelease.

## Demo mode

NOOP+ opens in **demo mode** by default: 120 days of synthetic data, nothing paired, every screen
filled. It runs on its own store (`OpenWhoopDemo/`), never connects a strap and never reads from or
writes to Apple Health. Switch it off in Settings → NOOP+ Demo mode; after a restart NOOP+ uses its
real store, which demo mode never touched.

Code: `Strand/System/NoopPlusDemo.swift` (the switch, read once per launch) plus small gates in
`StorePaths`, `AppleDemoSeeder`, `AppModel`, `StrandiOSApp`, `BLEManager`, `HealthKitBridge` and the
Settings card `Strand/Screens/NoopPlusDemoCard.swift`. All of it is compiled only with the `NOOPPLUS`
condition, which only the NOOP+ workflow sets, so upstream builds are unchanged.

## Installing

Download the `.ipa` from the `noop-plus-latest` release and install it with Sideloadly (on VM 108),
with "Automatic refresh" enabled. Do not change the bundle id in Sideloadly.

## Things to know

- **One strap, one app.** The WHOOP strap talks to one app at a time. Use NOOP+ or NOOP for syncing,
  not both at once.
- **Apple Health.** If both apps write to Apple Health, metrics appear twice. Allow writing for only
  one of them (iOS Settings → Health → Data Access & Devices).
- **Data.** NOOP+ starts empty. Data moves over with NOOP's backup and restore (Backup & Sync).
