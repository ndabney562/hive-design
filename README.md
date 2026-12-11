<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/ndabney562/ndabney562/main/assets/banners/hive-design-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/ndabney562/ndabney562/main/assets/banners/hive-design-light.svg">
  <img alt="HiveDesign" src="https://raw.githubusercontent.com/ndabney562/ndabney562/main/assets/banners/hive-design-dark.svg" width="100%">
</picture>

<br/>

<p><code>Swift 6.0 · SwiftUI · iOS & macOS</code> · <a href="#connected-projects">Connected Projects</a> · <a href="https://github.com/ndabney562">← Noah Dabney</a></p>

</div>

<br/>

<br/>

## Overview

- **Colours:** `ThemeTokens` (light and dark) copied from HiveMind's dashboard CSS (`integrations/ui/app.css`), which stays the one source. HiveMind's `ThemeTokensTests` fail when its copy drifts; this package's test does the same when a HiveMind clone sits next to it.
- **Text (1.3.0, design review 2026-11-07):** nine roles in `HMTextRole` (`page`, `heading`, `emphasis`, `body`, `support`, `label`, `caption`, `brand`, `metric`); style text with `.hmText(.body)` (a token: `color: .warn`; a run-time colour: `tint:`). Set the colour there, not in a `.foregroundStyle` after it, which the role colour overrides. `HMFont` stays for older code.
- **SwiftUI (iOS):** `Color.hm(_:)`, `LinearGradient.hmAction` (main action, bright in both modes, `onGrad` text) / `.hmAccent`, `SecondaryButtonStyle`, `HMChip`, `HMStatus`, `HMSlideToConfirm` (slide to run; a button under VoiceOver and the largest text), `HMFont`, `HMCard(highlight:)`, `HMScroll` (1.9.0: every vertical page; its content is always exactly the screen's width, so a page never drifts sideways), `HMSection`, `HMCardTitle`, `HMRow`, `PrimaryButtonStyle`, `GhostButtonStyle`, `RoundButtonStyle`, `HMIcon` (the line icons, `IconNames.all`), `Hexagon`, and the menu system: `HiveMenuShell`, `HiveMenuRow`, `HiveSideMenu` (mark, name, rows, footer), `HiveMenuFooter` (the 5 pt progress bar), `HiveMenuButton` (the round menu button) and `HiveAppMark` (the app's mark, or the hexagon until it has one).
- **Shared logic:** HTTP, GitHub, and TestFlight utilities live in [hive-kit](https://github.com/ndabney562/hive-kit).

## Architecture

```mermaid
flowchart LR
  Tokens["ThemeTokens (Light & Dark)"] --> Views["HM Views & Menu Shell"]
  Icons["Icons.xcassets (SVG Line Icons)"] --> Views
  Kit["HiveKit & HivePass"] --> Guide["Guide & Paywall Views"]
  Views --> Apps["Hive Apps (HiveMind, HiveScore, HiveTempo, HiveRounds)"]
  Guide --> Apps
```

## Use it

In Xcode: **File › Add Package Dependencies… › `https://github.com/ndabney562/hive-design` › Up to Next Major from `1.0.0`**, then `import HiveDesign`.

For the "How to use" guide (1.7.0, data from `hive-kit` 1.8.0): put `Guide.json` in the app target and the menu shows "How to use" as its top row by itself (`HiveSideMenu(guide:)` defaults to `Guide.main`). Add `.hiveGuideOnLaunch()` to the root view for a one-time "What's new" after an update; apps for other people pass `options: .init(welcome: true)` for a 3-card welcome on first launch. UI tests use `guideRow`, the sheet's search field, `guideCard-<id>`, `guideDone`, and `whatsNewDone`; launch with `-hive.guide.lastBuild 20261101.0000` to see What's new.

## Change the look

1. Change the colour in HiveMind's `integrations/ui/app.css` first, then copy it into `Sources/HiveDesign/ThemeTokens.swift`.
2. Run `swift test` (macOS) and `xcodebuild -scheme HiveDesign -destination 'generic/platform=iOS Simulator' build`.
3. Tag a new version (`git tag 1.0.1 && git push --tags`) and update the consuming apps' package version.

<br/>

## Connected Projects

<table width="100%">
  <tr>
    <td width="50%" valign="top"><b>HiveKit</b><br/><sub>Shared Foundation logic, feed sync & Keychain auth</sub><br/><a href="https://github.com/ndabney562/hive-kit">Repository</a></td>
    <td width="50%" valign="top"><b>HiveMind AI (HiveTempo)</b><br/><sub>Landing page & docs for HiveMind AI (HiveTempo)</sub><br/><a href="https://ndabney562.github.io/hivetempo-site/"><b>Live</b></a> · <a href="https://github.com/ndabney562/hivetempo-site">Repository</a></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><b>HiveMind (Phone App)</b><br/><sub>Phone-first PWA & Shortcuts AI router</sub><br/><a href="https://ndabney562.github.io/hivemind-app/"><b>Live</b></a> · <a href="https://github.com/ndabney562/hivemind-app">Repository</a></td>
    <td width="50%" valign="top"><b>HiveMind Studio</b><br/><sub>Public home for HiveMind Studio publishing</sub><br/><a href="https://ndabney562.github.io/hivemind-studio/"><b>Live</b></a> · <a href="https://github.com/ndabney562/hivemind-studio">Repository</a></td>
  </tr>
</table>

<br/>

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/ndabney562/ndabney562/main/assets/dividers/rule-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/ndabney562/ndabney562/main/assets/dividers/rule-light.svg">
  <img alt="" src="https://raw.githubusercontent.com/ndabney562/ndabney562/main/assets/dividers/rule-dark.svg" width="100%">
</picture>

<sub>Part of <a href="https://github.com/ndabney562">Noah Dabney (@ndabney562)</a> · Editorial Engineering Studio</sub>

</div>
