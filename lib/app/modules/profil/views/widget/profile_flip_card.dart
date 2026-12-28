import 'dart:math' as math;
import 'dart:math';

import 'package:flutter/material.dart';

class ProfileFlipCard extends StatefulWidget {
  final Widget front;
  final Widget back;

  const ProfileFlipCard({super.key, required this.front, required this.back});

  @override
  State<ProfileFlipCard> createState() => _ProfileFlipCardState();
}

class _ProfileFlipCardState extends State<ProfileFlipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  bool get isBack => _controller.value >= 0.5;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  void _flipCard() {
    if (_controller.isAnimating) return;

    if (_controller.value < 0.5) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final angle = _animation.value * math.pi;
        final showBack = angle >= math.pi / 2;

        return Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final angle = _controller.value * pi;
                    final showBack = angle >= pi / 2;

                    return Transform(
                      alignment: Alignment.center,
                      transform:
                          Matrix4.identity()
                            ..setEntry(3, 2, 0.001)
                            ..rotateY(angle),
                      child:
                          showBack
                              ? Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.rotationY(pi),
                                child: widget.back,
                              )
                              : widget.front,
                    );
                  },
                ),
              ),
            ),

            Positioned(
              top: 8,
              right: 8,
              child: Material(
                color: Colors.black.withValues(alpha: 0.12),
                shape: const CircleBorder(),
                child: IconButton(
                  onPressed: _flipCard,
                  icon: const Icon(Icons.flip, color: Colors.white),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
