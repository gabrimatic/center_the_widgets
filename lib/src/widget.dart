import 'dart:math' as math;
import 'dart:ui' show DisplayFeature;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Centers a child widget inside the available screen and limits its size.
///
/// This is useful for Flutter apps that were designed for phones first but
/// also run on web, desktop, tablets, foldables, or other wide displays.
class CenterTheWidgets extends StatefulWidget {
  /// The widget that should keep a mobile-friendly size.
  ///
  /// For app-wide behavior, including pushed routes and dialogs, wrap the
  /// navigator:
  ///
  /// ```dart
  /// MaterialApp(
  ///   builder: (context, child) => CenterTheWidgets(child: child!),
  ///   home: const YourHomeWidget(),
  /// );
  /// ```
  final Widget child;

  /// The maximum width assigned to [child] while [enabled] is true.
  ///
  /// Screens narrower than this value keep their own width. Wider screens show
  /// [child] at this width and use [alignment] to position it.
  final double maxWidthToResize;

  /// Optional maximum height assigned to [child] while [enabled] is true.
  ///
  /// Leave this null to let the child use the full available height.
  final double? maxHeightToResize;

  /// Whether the centering behavior is active.
  ///
  /// By default this follows [kIsWeb], so existing mobile apps keep their
  /// native layout unless you opt in with `enabled: true`. It can change at any
  /// time, for example with the window size, and [child] keeps its state.
  final bool enabled;

  /// The background color shown around the centered child.
  final Color color;

  /// The background image shown around the centered child.
  final ImageProvider? edgesImage;

  /// Called when [edgesImage] cannot be loaded.
  ///
  /// [color] stays visible then. Without a listener, Flutter reports the error
  /// like any other uncaught one.
  final ImageErrorListener? onEdgesImageError;

  /// How [edgesImage] should be fitted into the available background.
  final BoxFit edgesImageFit;

  /// How [edgesImage] should be aligned inside the available background.
  final AlignmentGeometry edgesImageAlignment;

  /// Where the constrained child should sit inside the available background.
  final AlignmentGeometry alignment;

  /// The look of the centered surface itself, such as rounded corners, a border
  /// or a shadow.
  ///
  /// It is painted behind [child]. The shadow falls on the area around, and
  /// [child] is cut off along the rounded corners.
  final Decoration? childDecoration;

  /// Whether [child] sees its own size as the [MediaQuery] size.
  ///
  /// Turn this on when you wrap a whole app. Layouts that use
  /// `MediaQuery.sizeOf(context)`, and Flutter's own date and time pickers,
  /// then behave as on a screen of the centered size. When this widget fills
  /// the screen, the notch, keyboard and fold areas are counted from the edges
  /// of [child] too. It is off by default, so [child] reads the size of the
  /// whole screen.
  ///
  /// It expects [child] to fill the available height, as a screen does. It
  /// needs the final size while building, so it does not work inside widgets
  /// that ask for intrinsic sizes, such as [IntrinsicHeight]. The value label
  /// of a Material `Slider` or `RangeSlider` is placed by window coordinates and
  /// appears at the wrong spot in this mode.
  final bool resizeMediaQuery;

  /// Whether the mouse wheel scrolls [child] from the area around it too.
  ///
  /// On by default, as on a website, where the page scrolls wherever the
  /// pointer is. It also works for two fingers on a trackpad. The scroll goes
  /// to what is scrollable at the same height, or else at the middle of
  /// [child].
  final bool scrollFromEdges;

  /// How [child] is cut off at its edges.
  ///
  /// By default nothing of [child] shows outside of its box, so page
  /// transitions stay inside too. For a shadow around [child], use
  /// [childDecoration].
  final Clip clipBehavior;

  /// Creates a centered, optionally size-limited surface for [child].
  const CenterTheWidgets({
    super.key,
    required this.child,
    this.color = const Color(0xfff8f8f8),
    this.maxWidthToResize = 600,
    this.maxHeightToResize,
    this.enabled = kIsWeb,
    this.edgesImage,
    this.onEdgesImageError,
    this.edgesImageFit = BoxFit.cover,
    this.edgesImageAlignment = Alignment.center,
    this.alignment = Alignment.center,
    this.childDecoration,
    this.resizeMediaQuery = false,
    this.scrollFromEdges = true,
    this.clipBehavior = Clip.hardEdge,
  })  : assert(maxWidthToResize > 0),
        assert(maxHeightToResize == null || maxHeightToResize > 0);

  @override
  State<CenterTheWidgets> createState() => _CenterTheWidgetsState();
}

class _CenterTheWidgetsState extends State<CenterTheWidgets> {
  // The child sits at a different depth when the widget is disabled. The key
  // moves it there together with its state.
  final _childKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final child = KeyedSubtree(key: _childKey, child: widget.child);
    if (!widget.enabled) return child;

    final surface = _buildSurface(context, child);

    // Inside a page, menus already have an overlay that covers the window.
    if (Overlay.maybeOf(context) != null) return surface;

    // Around a whole app, the outermost overlay would be the one of the
    // navigator inside the child. Text selection menus and the magnifier go
    // there and are placed by window coordinates, so they would end up beside
    // the text or cut off.
    final overlay = Overlay.wrap(clipBehavior: Clip.none, child: surface);
    return Directionality.maybeOf(context) == null
        ? Directionality(textDirection: TextDirection.ltr, child: overlay)
        : overlay;
  }

  Widget _buildSurface(BuildContext context, Widget child) {
    if (widget.resizeMediaQuery) {
      final mediaQuery = MediaQuery.maybeOf(context);
      if (mediaQuery != null) {
        return LayoutBuilder(
          builder: (_, constraints) => _buildEdges(
            mediaQuery.size,
            MediaQuery(
              data: _resize(mediaQuery, constraints),
              child: child,
            ),
          ),
        );
      }
    }

    return _buildEdges(MediaQuery.maybeSizeOf(context), child);
  }

  Widget _buildEdges(Size? screen, Widget child) {
    final maxHeight = widget.maxHeightToResize;
    final scroll = widget.scrollFromEdges;

    return Listener(
      onPointerSignal: scroll ? _forwardSignal : null,
      onPointerPanZoomStart: scroll ? _forwardPanZoom : null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: widget.color,
          image: widget.edgesImage == null
              ? null
              : DecorationImage(
                  fit: widget.edgesImageFit,
                  alignment: widget.edgesImageAlignment,
                  image: widget.edgesImage!,
                  onError: widget.onEdgesImageError,
                ),
        ),
        child: Align(
          alignment: widget.alignment,
          // Only acts without a parent limit, for example in a scroll view.
          child: LimitedBox(
            maxWidth: screen?.width ?? double.infinity,
            maxHeight: maxHeight == null
                ? double.infinity
                : screen?.height ?? double.infinity,
            // Takes the smaller of the available and the wanted size.
            child: ConstrainedBox(
              constraints: BoxConstraints.tightFor(
                width: widget.maxWidthToResize,
                height: maxHeight,
              ),
              child: _buildClip(child),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildClip(Widget child) {
    // Keeps animations inside the child from repainting the area around it.
    final content = RepaintBoundary(child: child);
    final decoration = widget.childDecoration;

    if (decoration == null) {
      return ClipRect(clipBehavior: widget.clipBehavior, child: content);
    }

    final (background, border) = _separateBorder(decoration);
    return Container(
      padding: decoration.padding,
      decoration: background,
      foregroundDecoration: border,
      clipBehavior: widget.clipBehavior,
      child: content,
    );
  }

  /// Splits the border off [decoration], to paint it in front of the child.
  ///
  /// The corners of the child would cover a rounded border behind it.
  static (Decoration, Decoration?) _separateBorder(Decoration decoration) {
    if (decoration is BoxDecoration && decoration.border != null) {
      return (
        BoxDecoration(
          color: decoration.color,
          image: decoration.image,
          borderRadius: decoration.borderRadius,
          boxShadow: decoration.boxShadow,
          gradient: decoration.gradient,
          backgroundBlendMode: decoration.backgroundBlendMode,
          shape: decoration.shape,
        ),
        BoxDecoration(
          border: decoration.border,
          borderRadius: decoration.borderRadius,
          shape: decoration.shape,
        ),
      );
    }
    if (decoration is ShapeDecoration) {
      final shape = decoration.shape;
      if (shape is OutlinedBorder && shape.side != BorderSide.none) {
        return (
          ShapeDecoration(
            color: decoration.color,
            image: decoration.image,
            gradient: decoration.gradient,
            shadows: decoration.shadows,
            shape: shape.copyWith(side: BorderSide.none),
          ),
          ShapeDecoration(shape: shape),
        );
      }
    }
    return (decoration, null);
  }

  /// The media query of a screen as large as the child.
  MediaQueryData _resize(MediaQueryData data, BoxConstraints constraints) {
    final available = Size(
      constraints.hasBoundedWidth ? constraints.maxWidth : data.size.width,
      constraints.hasBoundedHeight ? constraints.maxHeight : data.size.height,
    );
    final outer = Size(
      math.min(available.width, widget.maxWidthToResize),
      math.min(
        available.height,
        widget.maxHeightToResize ?? double.infinity,
      ),
    );

    // A border takes its space from the child.
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final border =
        (widget.childDecoration?.padding ?? EdgeInsets.zero).resolve(direction);
    final size = Size(
      math.max(0, outer.width - border.horizontal),
      math.max(0, outer.height - border.vertical),
    );

    // Insets are measured from the screen edges, so they can only be moved
    // when it is known where on the screen the child is.
    if (available != data.size) return data.copyWith(size: size);

    final offset = widget.alignment
            .resolve(direction)
            .alongOffset(available - outer as Offset) +
        border.topLeft;
    final wanted = offset & size;
    final visible = wanted.intersect(Offset.zero & data.size);

    // An alignment beyond the edges moves a part of the child off the screen.
    if ((visible.width - wanted.width).abs() > 0.01 ||
        (visible.height - wanted.height).abs() > 0.01) {
      return data.copyWith(size: size);
    }

    final resized = data.removeDisplayFeatures(visible);
    return resized.copyWith(
      size: size,
      displayFeatures: [
        for (final feature in resized.displayFeatures)
          DisplayFeature(
            bounds: feature.bounds.shift(-offset),
            type: feature.type,
            state: feature.state,
          ),
      ],
    );
  }

  /// Sends the mouse wheel from the edges to the child.
  void _forwardSignal(PointerSignalEvent event) {
    final target = _scrollTarget(event);
    if (target == null) return;

    final moved = event.copyWith(position: target.position);
    final binding = GestureBinding.instance;
    binding.dispatchEvent(moved, target.hits);

    // The event is used up. Without this, a scroll view around this widget
    // would scroll for it a second time.
    binding.pointerSignalResolver.register(event, (_) {});
  }

  /// Lets the child take part in a two-finger scroll that starts on the edges.
  void _forwardPanZoom(PointerPanZoomStartEvent event) {
    final target = _scrollTarget(event);
    if (target == null) return;

    // Written out, because copyWith drops the pointer.
    final moved = PointerPanZoomStartEvent(
      viewId: event.viewId,
      timeStamp: event.timeStamp,
      device: event.device,
      pointer: event.pointer,
      position: target.position,
      embedderId: event.embedderId,
      synthesized: event.synthesized,
    );

    // Only the child gets the moved event. Everything from here up already gets
    // the original one, which also closes the gesture arena and brings the
    // movement that follows.
    final self = context.findRenderObject();
    for (final hit in target.hits.path) {
      if (identical(hit.target, self)) break;
      hit.target.handleEvent(moved.transformed(hit.transform), hit);
    }
  }

  /// Finds something scrollable in the child for an [event] on the edges.
  ///
  /// Returns null when the event is over the child, which gets it anyway.
  ({Offset position, HitTestResult hits})? _scrollTarget(PointerEvent event) {
    final self = context.findRenderObject();
    final child = _childKey.currentContext?.findRenderObject();
    if (child is! RenderBox || !child.hasSize || child.size.isEmpty) {
      return null;
    }

    final position = child.globalToLocal(event.position);
    if (child.size.contains(position)) return null;

    final middle = child.size.center(Offset.zero);
    for (final y in {
      // Beside a bar at the top or bottom nothing scrolls, so the middle of the
      // child comes second.
      if (position.dy >= 0 && position.dy < child.size.height) position.dy,
      middle.dy,
    }) {
      final inside = child.localToGlobal(Offset(middle.dx, y));
      final hits = HitTestResult();
      GestureBinding.instance.hitTestInView(hits, inside, event.viewId);

      for (final hit in hits.path) {
        if (identical(hit.target, self)) break;
        final target = hit.target;
        if (target is RenderAbstractViewport ||
            target is RenderEditable && target.maxScrollExtent > 0) {
          return (position: inside, hits: hits);
        }
      }
    }
    return null;
  }
}
