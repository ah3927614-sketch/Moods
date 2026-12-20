import 'package:flutter/material.dart';
import '../models/mood_model.dart';

class MoodOrb extends StatefulWidget {
  final MoodInfo mood;
  final double size;

  const MoodOrb({
    super.key,
    required this.mood,
    this.size = 116,
  });

  @override
  State<MoodOrb> createState() => _MoodOrbState();
}

class _MoodOrbState extends State<MoodOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = 0.96 + (_controller.value * 0.08);
        final glowBlur = 22.0 + (_controller.value * 14.0);
        return Transform.scale(
          scale: scale,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: widget.mood.glowColor.withOpacity(0.45),
                  blurRadius: glowBlur,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: ClipOval(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                child: Image.asset(
                  widget.mood.orbImage,
                  key: ValueKey(widget.mood.orbImage),
                  width: widget.size,
                  height: widget.size,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
