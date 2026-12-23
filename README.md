# CenterTheWidgets

[![pub package](https://img.shields.io/pub/v/center_the_widgets.svg)](https://pub.dev/packages/center_the_widgets)
[![CI](https://github.com/gabrimatic/center_the_widgets/actions/workflows/ci.yml/badge.svg)](https://github.com/gabrimatic/center_the_widgets/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/gabrimatic/center_the_widgets/blob/master/LICENSE)

Keeps a Flutter app that was designed for phones centered and readable on the web, desktops, and tablets. You wrap the app once and set a maximum width.

Without CenterTheWidgets, the layout stretches:

<p align="center">
  <img src="https://github.com/gabrimatic/center_the_widgets/raw/master/example/without_center_the_widgets.png" width="760" alt="A phone layout stretched across a wide window">
</p>

With CenterTheWidgets, it stays in the middle:

<p align="center">
  <img src="https://github.com/gabrimatic/center_the_widgets/raw/master/example/with_center_the_widgets.png" width="760" alt="The same layout centered in a wide window">
</p>

## Quick start

Requirements: **Flutter >= 3.22** and **Dart >= 3.4**.

```sh
flutter pub add center_the_widgets
```

Wrap the app in `MaterialApp.builder`, so pushed routes, dialogs, and sheets stay centered too:

```dart
import 'package:center_the_widgets/center_the_widgets.dart';

MaterialApp(
  builder: (context, child) => CenterTheWidgets(
    maxWidthToResize: 430,
    child: child!,
  ),
  home: const HomeScreen(),
);
```

To center one screen only, wrap that screen instead. Routes you push from it use the full width.

## When it is active

By default, the widget centers on the web and does nothing on other platforms. Set `enabled` to decide yourself, for example by window size:

```dart
CenterTheWidgets(
  enabled: MediaQuery.sizeOf(context).width > 900,
  child: child!,
);
```

You can change `enabled` at any time. The app inside keeps its state, such as open routes and scroll positions.

## Options

| Option | Default | What it does |
| --- | --- | --- |
| `maxWidthToResize` | `600` | Maximum width of the child. Narrower windows keep their own width. |
| `maxHeightToResize` | none | Maximum height of the child. |
| `alignment` | `Alignment.center` | Position of the child. |
| `enabled` | `kIsWeb` | Turns the centering on or off. |
| `color` | `Color(0xfff8f8f8)` | Color of the area around the child. |
| `edgesImage` | none | Image on top of that color. |
| `edgesImageFit` | `BoxFit.cover` | Fit of the image. |
| `edgesImageAlignment` | `Alignment.center` | Position of the image. |
| `scrollFromEdges` | `true` | Lets the mouse wheel scroll the child from the area around it. |
| `clipBehavior` | `Clip.hardEdge` | Cuts the child off at its edges, so page transitions stay inside. Use `Clip.none` for a child with a shadow. |
| `resizeMediaQuery` | `false` | Tells the child that the screen is as large as the child. |

## Layouts that read the screen size

Inside the child, `MediaQuery.sizeOf(context)` still returns the size of the whole window. If your layout uses it for widths or breakpoints, set `resizeMediaQuery`:

```dart
CenterTheWidgets(
  maxWidthToResize: 430,
  resizeMediaQuery: true,
  child: child!,
);
```

The child then sees a screen that is 430 wide. Notch and keyboard areas are counted from its own edges.

## Links

[Example](https://github.com/gabrimatic/center_the_widgets/tree/master/example) · [API reference](https://pub.dev/documentation/center_the_widgets/latest/) · [Changelog](https://pub.dev/packages/center_the_widgets/changelog) · [Issues](https://github.com/gabrimatic/center_the_widgets/issues)
