import 'dart:math' as math;
import 'dart:ui' show DisplayFeature;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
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

  /// How [edgesImage] should be fitted into the available background.
  final BoxFit edgesImageFit;

  /// How [edgesImage] should be aligned inside the available background.
  final AlignmentGeometry edgesImageAlignment;

  /// Where the constrained child should sit inside the available background.
  final AlignmentGeometry alignment;

  /// Whether [child] sees its own size as the [MediaQuery] size.
  ///
  /// Off by default, so [child] keeps reading the size of the whole screen.
  /// Turn it on when the layout inside uses `MediaQuery.sizeOf(context)` for
  /// widths or breakpoints and should behave as on a screen of the centered
  /// size. When this widget fills the screen, the notch, keyboard and fold
  /// areas are counted from the edges of [child] too.
  ///
  /// This needs the final size while building, so it does not work inside
  /// widgets that ask for intrinsic sizes, such as [IntrinsicHeight].
  final bool resizeMediaQuery;

  /// Whether the mouse wheel scrolls [child] from the area around it too.
  ///
  /// On by default, as on a website, where the page scrolls wherever the
  /// pointer is. The wheel acts as if the pointer were over the middle of
  /// [child] at the same height.
  final bool scrollFromEdges;

  /// How [child] is cut off at its edges.
  ///
  /// By default nothing of [child] shows outside of its box, so page
  /// transitions stay inside too. Use [Clip.none] when [child] has a shadow
  /// that should fall on the area around it.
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
    this.edgesImageFit = BoxFit.cover,
    this.edgesImageAlignment = Alignment.center,
    this.alignment = Alignment.center,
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

    if (widget.resizeMediaQuery) {
      final mediaQuery = MediaQuery.maybeOf(context);
      if (mediaQuery != null) {
        return LayoutBuilder(
          builder: (context, constraints) => _buildSurface(
            mediaQuery.size,
            MediaQuery(
              data: _resize(mediaQuery, constraints),
              child: child,
            ),
          ),
        );
      }
    }

    return _buildSurface(MediaQuery.maybeSizeOf(context), child);
  }

  Widget _buildSurface(Size? screen, Widget child) {
    final maxHeight = widget.maxHeightToResize;

    return Listener(
      onPointerSignal: widget.scrollFromEdges ? _scrollChild : null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: widget.color,
          image: widget.edgesImage == null
              ? null
              : DecorationImage(
                  fit: widget.edgesImageFit,
                  alignment: widget.edgesImageAlignment,
                  image: widget.edgesImage!,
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
              child: ClipRect(
                clipBehavior: widget.clipBehavior,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The media query of a screen as large as the child.
  MediaQueryData _resize(MediaQueryData data, BoxConstraints constraints) {
    final available = Size(
      constraints.hasBoundedWidth ? constraints.maxWidth : data.size.width,
      constraints.hasBoundedHeight ? constraints.maxHeight : data.size.height,
    );
    final size = Size(
      math.min(available.width, widget.maxWidthToResize),
      math.min(
        available.height,
        widget.maxHeightToResize ?? double.infinity,
      ),
    );

    // Insets are measured from the screen edges, so they can only be moved
    // when it is known where on the screen the child is.
    if (available != data.size) return data.copyWith(size: size);

    final offset = widget.alignment
        .resolve(Directionality.maybeOf(context) ?? TextDirection.ltr)
        .alongOffset(available - size as Offset);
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

  /// Sends a mouse wheel event from the edges to the child.
  void _scrollChild(PointerSignalEvent event) {
    final child = _childKey.currentContext?.findRenderObject();
    if (child is! RenderBox || !child.hasSize) return;

    // Over the child, the event already reaches it.
    final position = child.globalToLocal(event.position);
    if (child.size.contains(position)) return;

    final inside = Offset(
      child.size.width / 2,
      math.min(math.max(position.dy, 0), child.size.height - 1),
    );
    if (!child.size.contains(inside)) return;

    final moved = event.copyWith(position: child.localToGlobal(inside));
    final binding = GestureBinding.instance;
    final result = HitTestResult();
    binding.hitTestInView(result, moved.position, moved.viewId);
    binding.dispatchEvent(moved, result);

    // The event is used up. Without this, a scroll view around this widget
    // would scroll for it a second time.
    binding.pointerSignalResolver.register(event, (_) {});
  }
}
