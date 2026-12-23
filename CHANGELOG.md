# Changelog

This changelog tracks notable CenterTheWidgets changes.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [2.3.0] - 2026-12-23

### Added

- Added `childDecoration` for rounded corners, a border, or a shadow around the app.
- Added `onEdgesImageError`, called when the background image cannot be loaded.
- Two fingers on a trackpad scroll the app from the side area on macOS, Windows, Linux, and iPadOS, as the mouse wheel does.

### Changed

- Around a whole app, `Overlay.of(context, rootOverlay: true)` now finds an overlay that covers the whole window. Something your app puts there, such as a toast, spans the window instead of the centered app.
- Text selection menus open in that overlay. If your own `contextMenuBuilder` opens a route or dialog, use `editableTextState.context` for it, because the `context` of the menu no longer has a navigator above it.
- The mouse wheel scrolls from the side area, but no longer zooms an `InteractiveViewer` from there.
- The README sets `resizeMediaQuery: true` for whole apps. Without it, Flutter's date and time pickers use their landscape layout and get squeezed.

### Fixed

- Text selection and right-click menus appeared beside the text or were cut off.
- The mouse wheel did nothing next to an app bar or a navigation bar, and above or below an app with a maximum height.
- Animations in the app no longer repaint the area around it.

## [2.2.0] - 2026-12-23

### Added

- Added `clipBehavior`. The child is now cut off at its edges by default. Use `Clip.none` when the child has a shadow that should fall on the area around it.

### Changed

- Rewrote the README around setup and options.
- The example is now a small inbox app with a switch to compare both layouts, with new screenshots.

### Fixed

- Page transitions no longer slide over the area around the child.

## [2.1.0] - 2026-12-23

### Added

- Added `scrollFromEdges`. The mouse wheel now scrolls the child from the side areas too, as on a website. It is on by default; set it to false for the old behavior.
- Added `resizeMediaQuery`. When it is on, the child sees the centered size as the screen size, so layouts that read `MediaQuery.sizeOf(context)` fit. Notch, keyboard, and fold areas are counted from the edges of the child. It is off by default.

### Changed

- The package no longer imports `package:flutter/material.dart`, which current Flutter deprecates. It works with `material_ui`, `cupertino_ui`, and the older libraries.

### Fixed

- Changing `enabled` no longer throws away the state of the child, such as its scroll position and open routes. You can now switch it with the window size.
- Fixed a crash inside widgets that ask for intrinsic sizes, such as `IntrinsicHeight`.
- Fixed `maxHeightToResize` being ignored when neither the parent nor a `MediaQuery` limits the height.
- Fixed the README and API docs for app-wide use. Wrapping `home` centers one screen; wrap in `MaterialApp.builder` to keep pushed routes, dialogs, and sheets centered.

## [2.0.1] - 2026-10-15

### Changed

- Raised the Dart SDK lower bound to 3.4 to match the existing Flutter 3.22 minimum. No API changes.
- Example app uses `MediaQuery.sizeOf` and drops the unused `cupertino_icons` dependency.
- CI runs only when package files change, cancels superseded runs, caches the Flutter SDK, and uses `actions/checkout@v7`.
- Dependabot now opens one grouped pull request per ecosystem each month.

## [2.0.0] - 2026-05-12

### Added

- Added optional height limiting with `maxHeightToResize`.
- Added child alignment control with `alignment`.
- Added background image fit and alignment controls with `edgesImageFit` and `edgesImageAlignment`.
- Added widget tests for enabled, disabled, wide-screen, narrow-screen, height, and background behavior.
- Added GitHub Actions CI and Dependabot coverage.
- Added pub.dev metadata for repository, issue tracker, funding, topics, screenshots, and platform support.

### Changed

- Modernized the package for Dart 3 and current Flutter stable releases.
- Reworked the layout implementation around `LayoutBuilder`, `DecoratedBox`, `Align`, and `SizedBox` so the widget works from bounded Flutter constraints instead of repeatedly reading `MediaQuery`.
- Updated README, example docs, API docs, and package description to match the current maintainer style.
- Updated Flutter lints to the current major version.

### Fixed

- Removed the old SDK upper-bound publish hint by declaring a current Dart SDK constraint.

## [1.0.0+3] - 2022-02-03

- Updated package metadata.

## [1.0.0+2] - 2022-02-03

- Updated README.

## [1.0.0+1] - 2022-02-02

- Updated package description.

## [1.0.0] - 2022-02-02

- Initial release.
