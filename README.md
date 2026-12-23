# CenterTheWidgets

[![pub package](https://img.shields.io/pub/v/center_the_widgets.svg)](https://pub.dev/packages/center_the_widgets)
[![CI](https://github.com/gabrimatic/center_the_widgets/actions/workflows/ci.yml/badge.svg)](https://github.com/gabrimatic/center_the_widgets/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/gabrimatic/center_the_widgets/blob/master/LICENSE)

**Keeps a Flutter app that was designed for phones centered and readable on the web, desktops, and tablets.**

You wrap the app once and set a maximum width. Routes and dialogs stay with it.

<p align="center">
  <img src="https://github.com/gabrimatic/center_the_widgets/raw/master/assets/hero.png" width="860" alt="The same inbox app in a wide window: stretched without CenterTheWidgets, and centered with it">
</p>

[Quick start](#quick-start) · [When it is active](#when-it-is-active) · [Look](#look) · [Scrolling](#scrolling) · [Options](#options) · [Good to know](#good-to-know)

## Quick start

Requirements: **Flutter >= 3.22** and **Dart >= 3.4**. It works with `material_ui`, `cupertino_ui`, and the older `package:flutter/material.dart`.

```sh
flutter pub add center_the_widgets
```

Wrap the app in `MaterialApp.builder`:

```dart
import 'package:center_the_widgets/center_the_widgets.dart';

MaterialApp(
  builder: (context, child) => CenterTheWidgets(
    maxWidthToResize: 430,
    resizeMediaQuery: true,
    child: child!,
  ),
  home: const HomeScreen(),
);
```

`resizeMediaQuery` tells the app inside that the screen is 430 wide. Your breakpoints, and Flutter's own date and time pickers, then use their phone layout.

To center one screen only, wrap that screen instead. Routes you push from it use the full width.

<p align="center">
  <img src="https://github.com/gabrimatic/center_the_widgets/raw/master/assets/demo.gif" width="760" alt="Switching an app from stretched to centered, scrolling it from the side area, opening a message, and switching to a rounded card">
</p>

## When it is active

By default, the widget centers on the web and does nothing on other platforms. Set `enabled: true` for desktops and tablets too. Phones are safe: a window narrower than the maximum keeps its full width.

You can also decide by window size:

```dart
CenterTheWidgets(
  enabled: MediaQuery.sizeOf(context).width > 900,
  child: child!,
);
```

You can change `enabled` at any time. The app inside keeps its state, such as open routes and scroll positions.

## Look

Give the area around the app a color or an image, and the app itself rounded corners and a shadow:

```dart
CenterTheWidgets(
  maxWidthToResize: 430,
  maxHeightToResize: 800,
  color: Theme.of(context).colorScheme.surfaceContainerHighest,
  childDecoration: BoxDecoration(
    borderRadius: BorderRadius.circular(28),
    boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 40)],
  ),
  child: child!,
);
```

<p align="center">
  <img src="https://github.com/gabrimatic/center_the_widgets/raw/master/assets/card.png" width="760" alt="The app as a rounded card with a shadow, in light and dark mode">
</p>

A color from your theme, as above, follows light and dark mode. The default is a light grey.

For an image, set `edgesImage`. The color stays behind it, and `onEdgesImageError` tells you when it cannot be loaded.

## Scrolling

The mouse wheel and a trackpad scroll the app from the area around it too, as on a website. Turn it off with `scrollFromEdges: false`.

## Options

| Option | Default | What it does |
| --- | --- | --- |
| `maxWidthToResize` | `600` | Maximum width of the app. |
| `maxHeightToResize` | none | Maximum height of the app. |
| `alignment` | `Alignment.center` | Position of the app. |
| `enabled` | `kIsWeb` | Turns the centering on or off. |
| `resizeMediaQuery` | `false` | Tells the app that the screen is as large as the app itself. |
| `scrollFromEdges` | `true` | Scrolls the app from the area around it. |
| `color` | `Color(0xfff8f8f8)` | Color of the area around the app. |
| `edgesImage` | none | Image on top of that color. |
| `edgesImageFit`, `edgesImageAlignment` | cover, center | Fit and position of the image. |
| `onEdgesImageError` | none | Called when the image cannot be loaded. |
| `childDecoration` | none | Rounded corners, border, or shadow of the app. |
| `clipBehavior` | `Clip.hardEdge` | Cuts the app off at its edges, so page transitions stay inside. |

## Good to know

- With `resizeMediaQuery`, the value label of a Material `Slider` or `RangeSlider` appears at the wrong place, because Flutter positions it by window coordinates. Set `showValueIndicator: ShowValueIndicator.never` on these sliders.
- `resizeMediaQuery` does not work inside widgets that ask for intrinsic sizes, such as `IntrinsicHeight`.
- Around a whole app, text selection menus open above the app, so they can sit next to the text. In your own `contextMenuBuilder`, open routes with `editableTextState.context` instead of the `context` of the menu. Put a `Theme` that should reach these menus around `CenterTheWidgets`.
- When you wrap a part of a page, put a `Material` or `Scaffold` inside. Otherwise the tap effects of buttons and list tiles hide behind `color`.

## Links

[Example](https://github.com/gabrimatic/center_the_widgets/tree/master/example) · [API reference](https://pub.dev/documentation/center_the_widgets/latest/) · [Changelog](https://pub.dev/packages/center_the_widgets/changelog) · [Issues](https://github.com/gabrimatic/center_the_widgets/issues)

Created by [Soroush Yousefpour](https://gabrimatic.info)

<a href="https://www.buymeacoffee.com/gabrimatic"><img src="https://cdn.buymeacoffee.com/buttons/default-orange.png" alt="Buy me a coffee" width="170" height="39"></a>
