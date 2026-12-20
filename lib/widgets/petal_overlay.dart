import 'dart:math';
import 'package:flutter/material.dart';

class PetalOverlay extends StatefulWidget {
  final bool enabled;
  const PetalOverlay({super.key, this.enabled = true});

  @override
  State<PetalOverlay> createState() => _PetalOverlayState();
}

class _PetalOverlayState extends State<PetalOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final List<_Petal> _petals = [];
  final Random _rng = Random(42);

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 10; i++) {
      _petals.add(_Petal(
        x: _rng.nextDouble(),
        yOffset: _rng.nextDouble(),
        speed: 0.4 + _rng.nextDouble() * 0.6,
        size: 14 + _rng.nextDouble() * 14,
        sway: 0.02 + _rng.nextDouble() * 0.04,
        phase: _rng.nextDouble() * pi * 2,
      ));
    }
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return const SizedBox.shrink();

    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -10,
            left: -16,
            child: Opacity(
              opacity: 0.35,
              child: Image.asset(
                'assets/overlays/sakura_branch.png',
                width: 170,
                fit: BoxFit.contain,
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final size = MediaQuery.of(context).size;
              return Stack(
                children: _petals.map((p) {
                  final progress = (_controller.value * p.speed + p.yOffset) % 1.0;
                  final top = progress * (size.height + 60) - 30;
                  final left = (p.x + sin(progress * pi * 2 + p.phase) * p.sway) *
                      size.width;
                  return Positioned(
                    top: top,
                    left: left,
                    child: Transform.rotate(
                      angle: progress * pi * 2 + p.phase,
                      child: Opacity(
                        opacity: 0.35,
                        child: Image.asset(
                          'assets/overlays/sprite_petal.png',
                          width: p.size,
                          height: p.size,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Petal {
  final double x;
  final double yOffset;
  final double speed;
  final double size;
  final double sway;
  final double phase;

  _Petal({
    required this.x,
    required this.yOffset,
    required this.speed,
    required this.size,
    required this.sway,
    required this.phase,
  });
}
