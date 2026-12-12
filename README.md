<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/ndabney562/ndabney562/main/assets/banners/hive-design-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/ndabney562/ndabney562/main/assets/banners/hive-design-light.svg">
  <img alt="HiveDesign" src="https://raw.githubusercontent.com/ndabney562/ndabney562/main/assets/banners/hive-design-dark.svg" width="100%">
</picture>

<br/>

<p><a href="#what-this-is">What This Is</a> · <a href="#how-it-works">How It Works</a> · <a href="#for-developers">For Developers</a> · <a href="https://github.com/ndabney562">← Noah Dabney</a></p>

</div>

## What This Is

**HiveDesign** is the shared visual design kit used by all of Noah's iPhone and Mac apps in the Hive family.

- **One consistent look:** Shares the exact same colors, light/dark modes, icons, and readable text styles across every app.
- **Ready-made screens & menus:** Provides buttons, cards, and navigation menus so new apps look polished from day one.
- **Built for accessibility:** Supports VoiceOver and large iPhone text sizes out of the box.

## How It Works

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/ndabney562/ndabney562/main/assets/diagrams/hive-design-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/ndabney562/ndabney562/main/assets/diagrams/hive-design-light.svg">
  <img alt="How HiveDesign works" src="https://raw.githubusercontent.com/ndabney562/ndabney562/main/assets/diagrams/hive-design-dark.svg" width="100%">
</picture>


<a id="for-developers"></a>
<details>
<summary><b>For Developers — Technical Architecture, Setup &amp; Tests</b></summary>

<br/>

## Overview

- **Colours:** `ThemeTokens` (light and dark) copied from HiveMind's dashboard CSS (`integrations/ui/app.css`), which stays the one source. HiveMind's `ThemeTokensTests` fail when its copy drifts; this package's test does the same when a HiveMind clone sits next to it.
- **Text (1.3.0, design review 2026-11-07):** nine roles in `HMTextRole` (`page`, `heading`, `emphasis`, `body`, `support`, `label`, `caption`, `brand`, `metric`); style text with `.hmText(.body)` (a token: `color: .warn`; a run-time colour: `tint:`). Set the colour there, not in a `.foregroundStyle` after it, which the role colour overrides. `HMFont` stays for older code.
- **SwiftUI (iOS):** `Color.hm(_:)`, `LinearGradient.hmAction` (main action, bright in both modes, `onGrad` text) / `.hmAccent`, `SecondaryButtonStyle`, `HMChip`, `HMStatus`, `HMSlideToConfirm` (slide to run; a button under VoiceOver and the largest text), `HMFont`, `HMCard(highlight:)`, `HMScroll` (1.9.0: every vertical page; its content is always exactly the screen's width, so a page never drifts sideways), `HMSection`, `HMCardTitle`, `HMRow`, `PrimaryButtonStyle`, `GhostButtonStyle`, `RoundButtonStyle`, `HMIcon` (the line icons, `IconNames.all`), `Hexagon`, and the menu system: `HiveMenuShell`, `HiveMenuRow`, `HiveSideMenu` (mark, name, rows, footer), `HiveMenuFooter` (the 5 pt progress bar), `HiveMenuButton` (the round menu button) and `HiveAppMark` (the app's mark, or the hexagon until it has one).
- **Shared logic:** HTTP, GitHub, and TestFlight utilities live in [hive-kit](https://github.com/ndabney562/hive-kit).

## Architecture

## Use it

In Xcode: **File › Add Package Dependencies… › `https://github.com/ndabney562/hive-design` › Up to Next Major from `1.0.0`**, then `import HiveDesign`.

For the "How to use" guide (1.7.0, data from `hive-kit` 1.8.0): put `Guide.json` in the app target and the menu shows "How to use" as its top row by itself (`HiveSideMenu(guide:)` defaults to `Guide.main`). Add `.hiveGuideOnLaunch()` to the root view for a one-time "What's new" after an update; apps for other people pass `options: .init(welcome: true)` for a 3-card welcome on first launch. UI tests use `guideRow`, the sheet's search field, `guideCard-<id>`, `guideDone`, and `whatsNewDone`; launch with `-hive.guide.lastBuild 20261101.0000` to see What's new.

## Change the look

1. Change the colour in HiveMind's `integrations/ui/app.css` first, then copy it into `Sources/HiveDesign/ThemeTokens.swift`.
2. Run `swift test` (macOS) and `xcodebuild -scheme HiveDesign -destination 'generic/platform=iOS Simulator' build`.
3. Tag a new version (`git tag 1.0.1 && git push --tags`) and update the consuming apps' package version.

</details>

## Connected Projects

- **HiveKit** — Shared sync and sign-in engine behind Hive apps · [About](https://github.com/ndabney562/hive-kit)
- **HiveTempo Studio** — iPhone studio for social publishing and AI coaching · [**Try it**](https://ndabney562.github.io/hivetempo-site/) · [About](https://github.com/ndabney562/hivetempo-site)
- **HiveMind (Phone App)** — Ask Apple, Claude & ChatGPT from one iPhone screen · [**Try it**](https://ndabney562.github.io/hivemind-app/) · [About](https://github.com/ndabney562/hivemind-app)

<br/>

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/ndabney562/ndabney562/main/assets/dividers/rule-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/ndabney562/ndabney562/main/assets/dividers/rule-light.svg">
  <img alt="" src="https://raw.githubusercontent.com/ndabney562/ndabney562/main/assets/dividers/rule-dark.svg" width="100%">
</picture>

<sub><a href="https://github.com/ndabney562">Noah Dabney (@ndabney562)</a> · Brooklyn, NY</sub>

</div>
