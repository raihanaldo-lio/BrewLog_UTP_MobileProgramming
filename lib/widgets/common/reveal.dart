import 'dart:async';

import 'package:flutter/material.dart';

/// Subtle fade + slide (+ optional scale) entrance animation.
/// Honors the OS "reduce motion" setting.
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 600),
    this.offset = 0.04,
    this.startScale = 1.0,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  /// Vertical slide distance as a fraction of the child's height.
  final double offset;

  /// Use e.g. 0.94 for an image-style "reveal" zoom.
  final double startScale;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;

    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, widget.offset),
          end: Offset.zero,
        ).animate(_curve),
        child: ScaleTransition(
          scale: Tween<double>(
            begin: widget.startScale,
            end: 1,
          ).animate(_curve),
          child: widget.child,
        ),
      ),
    );
  }
}
