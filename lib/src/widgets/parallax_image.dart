import 'package:flutter/material.dart';

/// ParallaxBackground
/// A lightweight, reusable parallax overlay that shifts vertically based on
/// the provided ScrollController's offset. It uses AnimatedBuilder so only
/// the background subtree repaints during scroll.
class ParallaxBackground extends StatelessWidget {
  final ScrollController? controller;
  final double depth; // multiplier for parallax movement
  final Widget? child;

  const ParallaxBackground({Key? key, this.controller, this.depth = 0.25, this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
	// If no controller is provided, render a static background
	if (controller == null) {
	  return child ?? const SizedBox.shrink();
	}

	return AnimatedBuilder(
	  animation: controller!,
	  builder: (context, _) {
		final offset = controller!.hasClients ? controller!.offset : 0.0;
		return Transform.translate(
		  offset: Offset(0, -offset * depth),
		  child: child ?? Container(),
		);
	  },
	);
  }
}


