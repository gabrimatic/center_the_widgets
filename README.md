# CenterTheWidgets

[![pub package](https://img.shields.io/pub/v/center_the_widgets.svg)](https://pub.dev/packages/center_the_widgets)
[![Pub Points](https://img.shields.io/pub/points/center_the_widgets)](https://pub.dev/packages/center_the_widgets/score)
[![License: MIT](https://img.shields.io/badge/license-MIT-lightgrey.svg)](LICENSE)
[![Platform: Android | iOS | Linux | macOS | Web | Windows](https://img.shields.io/badge/platform-Android%20%7C%20iOS%20%7C%20Linux%20%7C%20macOS%20%7C%20Web%20%7C%20Windows-lightgrey.svg)]()

CenterTheWidgets keeps mobile-first Flutter layouts centered and readable on web,
desktop, tablets, foldables, and other large screens.

Use it when an app was designed around a phone-sized surface, but still needs to
run cleanly on wider viewports. Wrap a screen, route, or app root, choose the
maximum width you trust, and let the rest of the screen become a controlled
background instead of stretched UI.

## At a Glance

| Need | What CenterTheWidgets does |
|------|----------------------------|
| Mobile layout on wide screens | Keeps the child at a maximum width and centers it in the available space. |
| Web and desktop release without a full responsive rewrite | Preserves the phone-sized surface while you plan deeper responsive work. |
| Branded or calmer side area | Fills the edges with a color or image. |
| App-wide behavior | Wrap the navigator once so dialogs, sheets, and pushed routes stay in the same centered surface. |
| Fine control | Tune width, optional height, child alignment, image fit, and image alignment. |

## Install

```yaml
dependencies:
  center_the_widgets: ^2.1.0
```

```dart
import 'package:center_the_widgets/center_the_widgets.dart';
```

## Quick Start

Wrap the part of the UI that should keep its mobile-sized surface:

```dart
return CenterTheWidgets(
  maxWidthToResize: 430,
  color: const Color(0xfff8f8f8),
  child: Scaffold(
    appBar: AppBar(title: const Text('Mobile-first screen')),
    body: const Center(child: Text('Readable on large screens')),
  ),
);
```

For app-wide behavior, wrap the navigator in `builder`. Pushed routes, dialogs,
and sheets then stay inside the centered surface too:

```dart
void main() {
  runApp(
    MaterialApp(
      builder: (context, child) => CenterTheWidgets(
        maxWidthToResize: 430,
        child: child!,
      ),
      home: const HomeScreen(),
    ),
  );
}
```

Wrapping only `home` centers that one screen. Routes you push from it use the
full width.

By default, `enabled` follows Flutter's `kIsWeb`. Set `enabled: true` when you
want the same centered surface on desktop, tablet, or mobile. You can change it
while the app runs, and the child keeps its state:

```dart
CenterTheWidgets(
  enabled: MediaQuery.sizeOf(context).width > 900,
  child: child!,
);
```

## Before And After

Without CenterTheWidgets:

<p align="center">
  <img src="https://github.com/gabrimatic/center_the_widgets/raw/master/example/without_center_the_widgets.png" width="760" alt="A mobile-first Flutter layout stretched across a wide screen">
</p>

With CenterTheWidgets:

<p align="center">
  <img src="https://github.com/gabrimatic/center_the_widgets/raw/master/example/with_center_the_widgets.png" width="760" alt="A mobile-first Flutter layout centered on a wide screen">
</p>

## Backgrounds

Use a color for a quiet edge area:

```dart
CenterTheWidgets(
  color: const Color(0xff101820),
  child: const HomeScreen(),
);
```

Use an image when the surrounding space should carry visual identity:

```dart
CenterTheWidgets(
  edgesImage: const AssetImage('assets/background.jpg'),
  edgesImageFit: BoxFit.cover,
  edgesImageAlignment: Alignment.center,
  child: const HomeScreen(),
);
```

The color is still painted behind the image, so transparent images and loading
states have a stable fallback.

## Size And Alignment

```dart
CenterTheWidgets(
  maxWidthToResize: 430,
  maxHeightToResize: 932,
  alignment: Alignment.topCenter,
  child: const CheckoutFlow(),
);
```

| Option | Default | Notes |
|--------|---------|-------|
| `maxWidthToResize` | `600` | Maximum width assigned to the child while enabled. |
| `maxHeightToResize` | `null` | Optional maximum height. Leave null for full available height. |
| `enabled` | `kIsWeb` | Set true to opt in outside web. |
| `color` | `Color(0xfff8f8f8)` | Background color around the child. |
| `edgesImage` | `null` | Optional background image around the child. |
| `edgesImageFit` | `BoxFit.cover` | Fit used by `edgesImage`. |
| `edgesImageAlignment` | `Alignment.center` | Image alignment used by `edgesImage`. |
| `alignment` | `Alignment.center` | Child position inside the available space. |
| `resizeMediaQuery` | `false` | Report the centered size to the child as the screen size. |
| `scrollFromEdges` | `true` | Let the mouse wheel scroll the child from the area around it. |

Set `resizeMediaQuery: true` when the layout inside reads
`MediaQuery.sizeOf(context)`. The child then sees a 430 wide screen instead of
the full window, so its breakpoints and widths match the space it really has.
Notch and keyboard areas are counted from the edges of the child as well.

## Example

```bash
cd example
flutter run -d chrome
```

The example intentionally uses an oversized child so the package behavior is
easy to see.

## Compatibility

CenterTheWidgets 2.x targets Dart 3 and current Flutter stable releases. It uses
only Flutter's core widgets, so it works the same with `material_ui`,
`cupertino_ui`, and the older `package:flutter/material.dart`. Use the
1.x line only if you still need the old Dart 2 constraint.

## License

MIT. See [LICENSE](LICENSE).
