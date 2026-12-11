import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const HemisferioApp());
}

class HemisferioApp extends StatelessWidget {
  const HemisferioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hemisfério',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const DesignReferencePage(),
    );
  }
}

class DesignReferencePage extends StatefulWidget {
  const DesignReferencePage({super.key});

  @override
  State<DesignReferencePage> createState() => _DesignReferencePageState();
}

class _DesignReferencePageState extends State<DesignReferencePage>
    with SingleTickerProviderStateMixin {
  static const _designWidth = 393.0;
  static const _designHeight = 852.0;
  static const _purple = Color(0xFF3B3CE6);
  static const _gray = Color(0xFF7B7474);
  static const _lightGray = Color(0xFFD9D9D9);

  // Maximum drag displacement in logical pixels
  static const _maxDragDistance = 100.0;

  // Spring simulation parameters for natural, damped return
  static const _springStiffness = 180.0;
  static const _springDamping = 18.0;
  static const _springMass = 1.0;

  late final AnimationController _springController;

  // Current drag offset from center
  Offset _dragOffset = Offset.zero;

  // Whether a spring animation is currently running
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _springController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1), // Fallback duration
    );
    _springController.addListener(_onSpringTick);
    _springController.addStatusListener(_onSpringStatusChange);
  }

  @override
  void dispose() {
    _springController.removeListener(_onSpringTick);
    _springController.removeStatusListener(_onSpringStatusChange);
    _springController.dispose();
    super.dispose();
  }

  void _onSpringTick() {
    // The animation value goes from 1.0 (start) to 0.0 (end)
    // We interpolate the drag offset back to zero
    if (mounted) {
      setState(() {
        _dragOffset = _dragOffset * _springController.value;
      });
    }
  }

  void _onSpringStatusChange(AnimationStatus status) {
    if (status == AnimationStatus.completed || status == AnimationStatus.dismissed) {
      if (mounted) {
        setState(() {
          _dragOffset = Offset.zero;
          _isAnimating = false;
        });
      }
    }
  }

  void _onPanStart(DragStartDetails details) {
    // Stop any ongoing spring animation when user starts dragging
    if (_isAnimating) {
      _springController.stop();
      _isAnimating = false;
    }
  }

  void _onPanUpdate(DragUpdateDetails details, double scale) {
    if (_isAnimating) return;

    // Convert the delta to logical pixels (unscaled)
    final delta = details.delta / scale;

    setState(() {
      _dragOffset += delta;

      // Clamp to maximum drag distance (circular boundary)
      final distance = _dragOffset.distance;
      if (distance > _maxDragDistance) {
        _dragOffset = _dragOffset * (_maxDragDistance / distance);
      }
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_isAnimating) return;

    // Start spring animation back to center
    _startSpringReturn(details.velocity.pixelsPerSecond);
  }

  void _startSpringReturn(Offset velocity) {
    // Convert velocity to logical pixels per second for the simulation
    // The spring simulation expects a single scalar, so we use the magnitude
    final velocityMagnitude = velocity.distance;

    // Create spring simulation
    // The simulation runs from 1.0 (current offset) to 0.0 (center)
    final simulation = SpringSimulation(
      SpringDescription(
        mass: _springMass,
        stiffness: _springStiffness,
        damping: _springDamping,
      ),
      1.0, // start
      0.0, // end
      -velocityMagnitude / _maxDragDistance, // initial velocity (negative = returning)
    );

    _isAnimating = true;
    _springController.animateWith(simulation);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final scaleX = constraints.maxWidth / _designWidth;
          final scaleY = constraints.maxHeight / _designHeight;
          final scale = math.min(scaleX, scaleY);

          return Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: Colors.white),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 58 * scaleY,
                child: const ColoredBox(color: _gray),
              ),
              Positioned(
                top: 22 * scaleY,
                right: 55 * scaleX,
                width: 66 * scaleX,
                height: 16.5 * scaleY,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _lightGray,
                    borderRadius: BorderRadius.circular(20 * scale),
                  ),
                ),
              ),
              Positioned(
                top: 13 * scaleY,
                right: 15 * scaleX,
                width: 33 * scale,
                height: 33 * scale,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _lightGray,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        offset: Offset(0, 4 * scaleY),
                        blurRadius: 4 * scale,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.person_outline,
                    color: Colors.black,
                    size: 22 * scale,
                  ),
                ),
              ),
              // Main elastic button (+) - centered with transform for drag offset
              Center(
                child: Transform.translate(
                  offset: _dragOffset,
                  child: GestureDetector(
                    onPanStart: _onPanStart,
                    onPanUpdate: (details) => _onPanUpdate(details, scale),
                    onPanEnd: _onPanEnd,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: _purple,
                        borderRadius: BorderRadius.all(
                          Radius.elliptical(64.5 * scale, 63 * scale),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            offset: Offset(0, 7 * scaleY),
                            blurRadius: 4 * scale,
                          ),
                        ],
                      ),
                      child: SizedBox(
                        width: 129 * scale,
                        height: 126 * scale,
                        child: Center(
                          child: Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 65 * scale,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
